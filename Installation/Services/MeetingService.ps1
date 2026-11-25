Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Meetings created on organizer calendars carry this category so they can be found again and removed.
$script:ImportedEventCategory = "WorkIQStarterPack"

function Get-DocxParagraphs {
    # The text of each paragraph in a .docx's word/document.xml.
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $reader = New-Object System.IO.StreamReader($zip.GetEntry("word/document.xml").Open())
        try { $xml = [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
    }
    finally {
        $zip.Dispose()
    }

    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace("w", "http://schemas.openxmlformats.org/wordprocessingml/2006/main")
    foreach ($paragraph in $xml.SelectNodes("//w:p", $ns)) {
        (@($paragraph.SelectNodes(".//w:t", $ns) | ForEach-Object { $_.InnerText }) -join "")
    }
}

function Read-MeetingTranscript {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $attendees = @()
    $cues = @()

    foreach ($line in (Get-DocxParagraphs -Path $Path)) {
        if ($line -match '^Attendees:\s*(.+)$') {
            # "Name (Job Title), Name (Job Title)" -> names only
            $attendees = @([regex]::Matches($Matches[1], '(?:^|,\s*)([^,()]+?)\s*\([^)]*\)') | ForEach-Object { $_.Groups[1].Value.Trim() })
        }
        elseif ($line -match '^\[(\d{2}):(\d{2}):(\d{2})\]\s*([^:]+?):\s*(.*)$') {
            $cues += [PSCustomObject]@{
                Seconds = [int]$Matches[1] * 3600 + [int]$Matches[2] * 60 + [int]$Matches[3]
                Speaker = $Matches[4].Trim()
                Text    = $Matches[5].Trim()
            }
        }
    }

    [PSCustomObject]@{ Attendees = $attendees; Cues = $cues }
}

function Add-TeamMeetings {
    <#
    Provisions each of the site's backdated meetings and returns the content that goes with them:
    - Uploads the transcript Word document (.docx) next to the site's documents (Graph has no API to write a
      real Teams transcript, so a link to the document is how the transcript is attached).
    - With -UsePersonalCalendars, creates the meeting on the organizer's own calendar as a Teams meeting
      (POST /users/{organizer}/events, application Calendars.ReadWrite) inviting the attendees and the team, so
      it shows on the organizer's, the attendees' and the team's calendars. Otherwise (and for teams that
      already have the meeting from an earlier version) it goes on the team's group calendar
      (POST /groups/{id}/events, delegated Group.ReadWrite.All).
    - With -UsePersonalCalendars, a meeting with a Chat gets a companion group chat ("Meeting chat: <title>").
      Graph can't import messages into a real meeting chat, so the companion chat carries the backdated
      before/during/after discussion and the transcript link.
    Returns @{ ChannelPosts = one channel message per meeting linking the transcript; CompanionChats = group
    chats for Add-TeamsChatMessages -ExtraChats }. The posts are imported by Add-TeamsChatMessages
    (-ExtraMessages) in the chats' migration session.
    #>
    param(
        [Parameter(Mandatory = $true)]
        $Site,
        [Parameter(Mandatory = $true)]
        $Config,
        # Provisioned users (real users when the demo users were not provisioned).
        [Parameter(Mandatory = $true)]
        $Settings,
        # The demo personas the transcript documents are written with.
        [Parameter(Mandatory = $true)]
        $DemoUsers,
        # Certificate (application) token headers - needed for -UsePersonalCalendars.
        [hashtable]$MigrationHeaders,
        [bool]$UsePersonalCalendars = $false
    )

    $result = [PSCustomObject]@{ ChannelPosts = @(); CompanionChats = @() }
    if (-not $Site.Content -or -not $Site.Content.Meetings -or @($Site.Content.Meetings).Count -eq 0) {
        return $result
    }
    if ($UsePersonalCalendars -and -not $MigrationHeaders) {
        throw "Add-TeamMeetings -UsePersonalCalendars needs -MigrationHeaders."
    }

    $messages = @()
    $companionChats = @()

    try {
        $team = Get-TeamByMailNickName -MailNickName $Site.URL
        if (-not $team) {
            throw "No Teams team found for site '$($Site.URL)'. Run Add-TeamSite first."
        }
        $groupId = $team.GroupId

        $channelFolder = if ($Site.Channels -and $Site.Channels[0].Title) { $Site.Channels[0].Title } else { "General" }
        $targetFolder = "$channelFolder/Meeting Transcripts"
        $siteUrl = "https://$($Config.Settings.TenantPrefix).sharepoint.com/sites/$($Site.URL)"
        $siteConnection = Connect-PnPOnline -Url $siteUrl -ClientId $Config.Settings.ClientId -Interactive -ReturnConnection

        # Demo persona name -> provisioned user (matched by position in the users list).
        $nameMap = @{}
        $emailByName = @{}
        for ($i = 0; $i -lt $DemoUsers.Count; $i++) {
            $demoName = "$($DemoUsers[$i].FirstName) $($DemoUsers[$i].LastName)"
            $nameMap[$demoName] = "$($Settings.Users[$i].FirstName) $($Settings.Users[$i].LastName)"
            $emailByName[$demoName] = $Settings.Users[$i].Email
        }

        # Name swaps for the transcripts: full names, plus first names that are unique among the demo personas.
        $nameSwaps = @{}
        for ($i = 0; $i -lt $DemoUsers.Count; $i++) {
            $demoName = "$($DemoUsers[$i].FirstName) $($DemoUsers[$i].LastName)"
            if ($nameMap[$demoName] -ne $demoName) { $nameSwaps[$demoName] = $nameMap[$demoName] }
            $sharedFirstName = @($DemoUsers | Where-Object { $_.FirstName -eq $DemoUsers[$i].FirstName }).Count -gt 1
            if (-not $sharedFirstName -and $Settings.Users[$i].FirstName -ne $DemoUsers[$i].FirstName) {
                $nameSwaps[$DemoUsers[$i].FirstName] = $Settings.Users[$i].FirstName
            }
        }

        $namePattern = if ($nameSwaps.Count -gt 0) { '\b(?:' + ((($nameSwaps.Keys | Sort-Object -Property Length -Descending) | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')\b' } else { $null }

        foreach ($meeting in $Site.Content.Meetings) {
            try {
                $transcriptPath = [System.IO.Path]::GetFullPath((Join-Path -Path $PSScriptRoot -ChildPath "../../$($meeting.TranscriptPath)"))
                $transcript = Read-MeetingTranscript -Path $transcriptPath
                if ($transcript.Cues.Count -eq 0) {
                    throw "No timestamped lines found in '$($meeting.TranscriptPath)'."
                }

                # Offsets are negative, so the meeting lands in the past. Times are UTC.
                $start = (Get-Date).Date.AddDays($meeting.StartOffset).Add([TimeSpan]::Parse($meeting.StartTime))
                $end = $start.AddMinutes($meeting.DurationMinutes)
                $dateText = $start.ToString("dddd, MMMM d, yyyy")

                # 1. Transcript .docx in the channel's Meeting Transcripts folder.
                $fileEntry = [PSCustomObject]@{
                    Title          = $meeting.Title
                    CreatedOffset  = $meeting.StartOffset
                    CreatedBy      = $meeting.Organizer
                    ModifiedOffset = $meeting.StartOffset
                    ModifiedBy     = $meeting.Organizer
                }
                # Swap the demo persona names (full, then first-name-only mentions) for the provisioned users' names
                # (a no-op when the demo users were installed). One regex pass, so a replacement is never re-replaced.
                $tempFolder = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ([guid]::NewGuid().ToString())
                $null = New-Item -Path $tempFolder -ItemType Directory
                $tempFile = Join-Path -Path $tempFolder -ChildPath ([System.IO.Path]::GetFileName($transcriptPath))
                try {
                    Copy-Item -Path $transcriptPath -Destination $tempFile
                    if ($nameSwaps.Count -gt 0) {
                        $zip = [System.IO.Compression.ZipFile]::Open($tempFile, [System.IO.Compression.ZipArchiveMode]::Update)
                        try {
                            $entry = $zip.GetEntry("word/document.xml")
                            $reader = New-Object System.IO.StreamReader($entry.Open())
                            try { $documentXml = $reader.ReadToEnd() } finally { $reader.Dispose() }
                            $entry.Delete()
                            $documentXml = [regex]::Replace($documentXml, $namePattern, { param($m) $nameSwaps[$m.Value] }.GetNewClosure())
                            $newEntry = $zip.CreateEntry("word/document.xml")
                            $writer = New-Object System.IO.StreamWriter($newEntry.Open(), (New-Object System.Text.UTF8Encoding($false)))
                            try { $writer.Write($documentXml) } finally { $writer.Dispose() }
                        }
                        finally {
                            $zip.Dispose()
                        }
                    }
                    $uploaded = Import-SiteDocument -SiteUrl $siteUrl -File $fileEntry -Connection $siteConnection -TargetFolder $targetFolder -LocalPath $tempFile
                }
                finally {
                    Remove-Item -Path $tempFolder -Recurse -Force -ErrorAction SilentlyContinue
                }
                $fileUrl = "https://$($Config.Settings.TenantPrefix).sharepoint.com$($uploaded.ServerRelativeUrl)"
                # A Teams file deep link opens the document inside Teams; a raw .docx URL downloads in the browser.
                $tenantId = try { Get-PnPTenantId -Connection $siteConnection } catch { $null }
                if ($uploaded.UniqueId -and $tenantId) {
                    $transcriptUrl = "https://teams.microsoft.com/l/file/$($uploaded.UniqueId)" +
                    "?tenantId=$tenantId&fileType=docx&objectUrl=$([uri]::EscapeDataString($fileUrl))" +
                    "&baseUrl=$([uri]::EscapeDataString($siteUrl))&serviceName=teams&groupId=$groupId"
                }
                else {
                    Write-InstallLogAction -Message "Could not build a Teams deep link for '$($meeting.Title)' - falling back to the SharePoint URL." -Level Warning
                    $transcriptUrl = $fileUrl -replace ' ', '%20'
                }

                # 2. The meeting itself.
                $attendeeUsers = if (@($meeting.Attendees | Where-Object { $_ }).Count -gt 0) {
                    @(foreach ($email in $meeting.Attendees) { $Settings.Users | Where-Object { $_.Email -eq $email } | Select-Object -First 1 })
                }
                else {
                    @(foreach ($name in $transcript.Attendees) {
                            if ($emailByName.ContainsKey($name)) { $Settings.Users | Where-Object { $_.Email -eq $emailByName[$name] } | Select-Object -First 1 }
                        })
                }
                $attendeeUsers = @($attendeeUsers | Where-Object { $_ -and $_.Email -ne $meeting.Organizer })
                $attendees = @(foreach ($user in $attendeeUsers) {
                        @{ emailAddress = @{ address = $user.Email; name = "$($user.FirstName) $($user.LastName)" }; type = "required" }
                    })
                $attendeeNames = @($transcript.Attendees | ForEach-Object { if ($nameMap.ContainsKey($_)) { $nameMap[$_] } else { $_ } })
                $encode = { param($text) [System.Net.WebUtility]::HtmlEncode($text) }
                $transcriptLink = "<a href=`"$transcriptUrl`">$(& $encode $meeting.Title) - transcript</a>"

                $organizerUser = $Settings.Users | Where-Object { $_.Email -eq $meeting.Organizer } | Select-Object -First 1
                if (-not $organizerUser) {
                    throw "The organizer '$($meeting.Organizer)' is not in the provisioned users list."
                }
                $organizerName = "$($organizerUser.FirstName) $($organizerUser.LastName)"

                $escapedSubject = $meeting.Title.Replace("'", "''")
                $existing = (Invoke-GraphRestMethod -Uri "$graphBaseUrl/groups/$groupId/events?`$filter=subject eq '$escapedSubject'&`$select=id,subject" -Headers $headers -Method Get).value | Select-Object -First 1

                # 2a. The companion chat (created first so the invitation can link to it).
                $companionChat = $null
                if ($UsePersonalCalendars -and $meeting.Chat) {
                    $people = @(@($organizerUser) + $attendeeUsers)
                    $peopleNames = @($people | ForEach-Object { "$($_.FirstName) $($_.LastName)" } | Select-Object -Unique)
                    if ($peopleNames.Count -lt 3) {
                        Write-InstallLogAction -Message "Meeting '$($meeting.Title)' has fewer than 3 people - no companion group chat." -Level Warning
                    }
                    else {
                        try {
                            $identityCache = @{}
                            $identities = @($peopleNames | ForEach-Object { Resolve-TeamsChatSender -SenderName $_ -Settings $Settings -SenderCache $identityCache })
                            $chatTitle = "Meeting chat: $($meeting.Title)"
                            $companionChat = Get-OrCreateWorkIQChat -Type Group -Members $identities -Scope $Site.URL -Title $chatTitle -MigrationHeaders $MigrationHeaders
                            $companionChats += [PSCustomObject]@{
                                Title         = $chatTitle
                                Type          = "Group"
                                Members       = $peopleNames
                                Messages      = @($meeting.Chat.Messages)
                                ExtraMessages = @([PSCustomObject]@{
                                        Timestamp = $end.AddMinutes(3)
                                        Sender    = $organizerName
                                        Html      = "<p>Transcript from today's meeting: $transcriptLink</p>"
                                        ChatTitle = $chatTitle
                                        Members   = $peopleNames
                                    })
                            }
                        }
                        catch {
                            Write-InstallLogAction -Message "Could not create the companion chat for '$($meeting.Title)': $($_.Exception.Message) $($_.ErrorDetails.Message)" -Level Error
                        }
                    }
                }

                $agendaHtml = ""
                if ($meeting.Agenda) {
                    $agendaPath = [System.IO.Path]::GetFullPath((Join-Path -Path $PSScriptRoot -ChildPath "../../$($meeting.Agenda)"))
                    $agendaText = Get-Content -LiteralPath $agendaPath -Raw
                    if ($nameSwaps.Count -gt 0) {
                        $agendaText = [regex]::Replace($agendaText, $namePattern, { param($m) $nameSwaps[$m.Value] }.GetNewClosure())
                    }
                    $agendaHtml = ConvertTo-MeetingAgendaHtml -Markdown $agendaText
                }
                $chatHtml = if ($companionChat -and $companionChat.WebUrl) { "<p>Meeting chat: <a href=`"$($companionChat.WebUrl)`">$(& $encode "Meeting chat: $($meeting.Title)")</a></p>" } else { "" }
                $eventContent = "$agendaHtml<p>Attendees: $(& $encode ($attendeeNames -join ', '))</p><p>Transcript: $transcriptLink</p>$chatHtml"

                if ($UsePersonalCalendars) {
                    # Invite the team too, so the meeting also shows on the team calendar - unless an earlier version
                    # of the installer already put it there.
                    $teamAttendee = $null
                    if (-not $existing) {
                        $groupMail = (Invoke-GraphRestMethod -Uri "$graphBaseUrl/groups/$($groupId)?`$select=mail,displayName" -Headers $headers -Method Get)
                        if ($groupMail.mail) { $teamAttendee = @{ emailAddress = @{ address = $groupMail.mail; name = $groupMail.displayName }; type = "optional" } }
                    }
                    $calendarEvent = Get-OrCreateOrganizerMeeting -Key "$($Site.URL)|$($meeting.Title)" -Organizer $meeting.Organizer `
                        -Subject $meeting.Title -BodyHtml $eventContent -Start $start -End $end `
                        -Attendees (@($attendees) + @($teamAttendee | Where-Object { $_ })) -MigrationHeaders $MigrationHeaders
                }
                elseif ($existing) {
                    Write-InstallLogAction -Message "Meeting '$($meeting.Title)' already exists on the '$($Site.URL)' calendar - skipping creation."
                    $calendarEvent = Invoke-GraphRestMethod -Uri "$graphBaseUrl/groups/$groupId/events/$($existing.id)?`$select=id,onlineMeeting,onlineMeetingUrl" -Headers $headers -Method Get
                }
                else {
                    $eventBody = @{
                        subject                = $meeting.Title
                        body                   = @{
                            contentType = "html"
                            content     = $eventContent
                        }
                        start                  = @{ dateTime = $start.ToString("yyyy-MM-ddTHH:mm:ss"); timeZone = "UTC" }
                        end                    = @{ dateTime = $end.ToString("yyyy-MM-ddTHH:mm:ss"); timeZone = "UTC" }
                        attendees              = $attendees
                        isOnlineMeeting        = $true
                        onlineMeetingProvider  = "teamsForBusiness"
                    } | ConvertTo-Json -Depth 8

                    $calendarEvent = Invoke-GraphRestMethod -Uri "$graphBaseUrl/groups/$groupId/events" -Headers $headers -Method Post -ContentType "application/json" -Body $eventBody
                    if (-not $calendarEvent.id) {
                        throw "Graph returned no event id when creating the meeting."
                    }
                    Write-InstallLogAction -Message "Created meeting '$($meeting.Title)' ($dateText) on the '$($Site.URL)' calendar."
                }

                $joinUrl = if ($calendarEvent.onlineMeeting -and $calendarEvent.onlineMeeting.joinUrl) { $calendarEvent.onlineMeeting.joinUrl } else { $calendarEvent.onlineMeetingUrl }
                if (-not $joinUrl) {
                    Write-InstallLogAction -Message "No Teams join link was returned for '$($meeting.Title)' - group calendar events may not support online meetings." -Level Warning
                }

                # 3. The channel message that links the transcript, sent as the organizer just after the meeting ends.
                $joinHtml = if ($joinUrl) { "<p><a href=`"$joinUrl`">Join link</a></p>" } else { "" }
                $html = "<p><b>Meeting: $(& $encode $meeting.Title)</b> - $dateText, $($start.ToString('h:mm tt')) UTC</p>" +
                "<p>Attendees: $(& $encode ($attendeeNames -join ', '))</p>$joinHtml<p>Transcript: $transcriptLink</p>"

                $messages += [PSCustomObject]@{
                    Timestamp = $end.AddMinutes(2)
                    Sender    = $organizerName
                    Message   = "Meeting: $($meeting.Title)"
                    Html      = $html
                    ChatTitle = "Meeting: $($meeting.Title)"
                    Members   = @()
                }
            }
            catch {
                Write-InstallLogAction -Message "Failed to provision meeting '$($meeting.Title)' for site '$($Site.URL)': $($_.Exception.Message) $($_.ErrorDetails.Message)" -Level Error
            }
        }
    }
    catch {
        Write-InstallLogAction -Message "Failed to provision meetings for site '$($Site.URL)': $($_.Exception.Message)" -Level Error
    }

    $result.ChannelPosts = @($messages)
    $result.CompanionChats = @($companionChats)
    return $result
}

function ConvertTo-MeetingAgendaHtml {
    # Minimal Markdown (headings, **bold**, numbered/bulleted lines, paragraphs) -> HTML for an invitation body.
    param([Parameter(Mandatory = $true)][string]$Markdown)

    $html = foreach ($line in ($Markdown -split '\r?\n')) {
        $text = $line.Trim()
        if (-not $text -or $text -eq '---') { continue }
        $encoded = [System.Net.WebUtility]::HtmlEncode(($text -replace '^#+\s*', '' -replace '^(\d+\.|[-*])\s+', ''))
        $encoded = $encoded -replace '\*\*(.+?)\*\*', '<b>$1</b>'
        if ($text -match '^#+\s') { "<p><b>$encoded</b></p>" }
        elseif ($text -match '^(\d+\.|[-*])\s') { "<p>&bull; $encoded</p>" }
        else { "<p>$encoded</p>" }
    }
    return ($html -join '')
}

function Get-OrCreateOrganizerMeeting {
    <#
    Creates a backdated Teams meeting on the organizer's calendar with the app token (Calendars.ReadWrite).
    The event id is recorded in the personal content state so re-runs reuse it and cleanup can delete it.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)][string]$Organizer,
        [Parameter(Mandatory = $true)][string]$Subject,
        [Parameter(Mandatory = $true)][string]$BodyHtml,
        [Parameter(Mandatory = $true)][datetime]$Start,
        [Parameter(Mandatory = $true)][datetime]$End,
        $Attendees = @(),
        [Parameter(Mandatory = $true)][hashtable]$MigrationHeaders
    )

    $select = "`$select=id,subject,categories,onlineMeeting,onlineMeetingUrl"
    $entry = Get-PersonalContentStateEntry -Section Events -Key $Key
    if ($entry -and $entry.EventId -and $entry.Organizer -eq $Organizer) {
        try {
            $found = Invoke-GraphRestMethod -Uri "$graphBaseUrl/users/$Organizer/events/$($entry.EventId)?$select" -Headers $MigrationHeaders -Method Get
            Write-InstallLogAction -Message "Meeting '$Subject' already exists on $Organizer's calendar - skipping creation."
            return $found
        }
        catch {
            if ([int]$_.Exception.Response.StatusCode -ne 404) { throw }
        }
    }

    # No record (e.g. the state file was deleted): look for one the installer created earlier.
    $escapedSubject = $Subject.Replace("'", "''")
    $candidates = (Invoke-GraphRestMethod -Uri "$graphBaseUrl/users/$Organizer/events?`$filter=subject eq '$escapedSubject'&$select" -Headers $MigrationHeaders -Method Get).value
    $found = @($candidates | Where-Object { $script:ImportedEventCategory -in @($_.categories) }) | Select-Object -First 1

    if (-not $found) {
        $eventBody = @{
            subject               = $Subject
            body                  = @{ contentType = "html"; content = $BodyHtml }
            start                 = @{ dateTime = $Start.ToString("yyyy-MM-ddTHH:mm:ss"); timeZone = "UTC" }
            end                   = @{ dateTime = $End.ToString("yyyy-MM-ddTHH:mm:ss"); timeZone = "UTC" }
            attendees             = @($Attendees)
            isOnlineMeeting       = $true
            onlineMeetingProvider = "teamsForBusiness"
            categories            = @($script:ImportedEventCategory)
            responseRequested     = $false
            allowNewTimeProposals = $false
            isReminderOn          = $false
            transactionId         = "workiqstarterpack-$([Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes("$Organizer|$Key"))).Substring(0, 32).ToLowerInvariant())"
        } | ConvertTo-Json -Depth 8

        $found = Invoke-GraphRestMethod -Uri "$graphBaseUrl/users/$Organizer/events" -Headers $MigrationHeaders -Method Post `
            -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($eventBody))
        if (-not $found.id) { throw "Graph returned no event id when creating the meeting." }
        Write-InstallLogAction -Message "Created meeting '$Subject' ($($Start.ToString('yyyy-MM-dd HH:mm')) UTC) on $Organizer's calendar."
    }

    Set-PersonalContentStateEntry -Section Events -Key $Key -Value ([PSCustomObject]@{ Organizer = $Organizer; EventId = $found.id; Subject = $Subject })
    return $found
}
