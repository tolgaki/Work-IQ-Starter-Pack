param(
    [string]$PersonalContentStatePath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../.state/personal-content.json'))
)

# One-on-one chats, group chats and meeting companion chats.
# Chats are created with the app's certificate token (Chat.Create) and their history is imported with the
# beta chat migration API (Teamwork.Migrate.All). Meeting chats themselves can't be imported into, so each
# meeting gets a companion group chat instead (see Add-TeamMeetings).

$script:graphBetaUrl = 'https://graph.microsoft.com/beta'

# --- State ---------------------------------------------------------------------------------------------
# The migration API can't de-duplicate, and group chats are created anew on every POST /chats, so the
# installer records each chat it created (by key) and which conversations were imported into it.

function Get-PersonalContentState {
    if (-not (Test-Path -LiteralPath $PersonalContentStatePath)) {
        return [PSCustomObject]@{ Chats = [PSCustomObject]@{}; Events = [PSCustomObject]@{} }
    }
    $state = Get-Content -LiteralPath $PersonalContentStatePath -Raw | ConvertFrom-Json
    foreach ($section in 'Chats', 'Events') {
        if (-not $state.PSObject.Properties[$section]) {
            $state | Add-Member -NotePropertyName $section -NotePropertyValue ([PSCustomObject]@{})
        }
    }
    return $state
}

function Save-PersonalContentState {
    param([Parameter(Mandatory = $true)]$State)

    $null = New-Item -Path (Split-Path $PersonalContentStatePath) -ItemType Directory -Force
    $State | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $PersonalContentStatePath
}

function Get-PersonalContentStateEntry {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('Chats', 'Events')][string]$Section,
        [Parameter(Mandatory = $true)][string]$Key
    )

    $property = (Get-PersonalContentState).$Section.PSObject.Properties[$Key]
    if ($property) { return $property.Value }
    return $null
}

function Set-PersonalContentStateEntry {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('Chats', 'Events')][string]$Section,
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)]$Value
    )

    $state = Get-PersonalContentState
    $state.$Section | Add-Member -NotePropertyName $Key -NotePropertyValue $Value -Force
    Save-PersonalContentState -State $state
}

function Remove-PersonalContentStateEntry {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('Chats', 'Events')][string]$Section,
        [Parameter(Mandatory = $true)][string]$Key
    )

    $state = Get-PersonalContentState
    $state.$Section.PSObject.Properties.Remove($Key)
    Save-PersonalContentState -State $state
}

# --- Chats ---------------------------------------------------------------------------------------------

function Get-WorkIQChatKey {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('OneOnOne', 'Group')][string]$Type,
        [Parameter(Mandatory = $true)][string[]]$MemberIds,
        [Parameter(Mandatory = $true)][string]$Scope,
        [Parameter(Mandatory = $true)][string]$Title
    )

    # A 1:1 chat is unique per pair of people (Teams returns the existing chat), so two conversations
    # between the same pair share one chat. A group chat is unique per site and title.
    if ($Type -eq 'OneOnOne') {
        return "oneOnOne:$((@($MemberIds | Sort-Object)) -join ',')"
    }
    return "group:$($Scope):$Title"
}

function Get-OrCreateWorkIQChat {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('OneOnOne', 'Group')][string]$Type,
        # Graph user identities (id, displayName) from Resolve-TeamsChatUserIdentity.
        [Parameter(Mandatory = $true)]$Members,
        [Parameter(Mandatory = $true)][string]$Scope,
        [Parameter(Mandatory = $true)][string]$Title,
        [Parameter(Mandatory = $true)][hashtable]$MigrationHeaders
    )

    $key = Get-WorkIQChatKey -Type $Type -MemberIds @($Members | ForEach-Object { $_.id }) -Scope $Scope -Title $Title
    # Reading a chat needs a Chat.Read* permission the app doesn't have, so a recorded chat is trusted as is;
    # if it was deleted since, the import's startMigration returns 404 and the record is dropped (see
    # Add-WorkIQChatConversation).
    $entry = Get-PersonalContentStateEntry -Section Chats -Key $key
    if ($entry -and $entry.ChatId) {
        return [PSCustomObject]@{ Key = $key; Id = $entry.ChatId; WebUrl = $entry.WebUrl; CreatedDateTime = $entry.CreatedDateTime }
    }

    $chatType = if ($Type -eq 'OneOnOne') { 'oneOnOne' } else { 'group' }
    $body = @{
        chatType = $chatType
        members  = @($Members | ForEach-Object {
                @{
                    '@odata.type'     = '#microsoft.graph.aadUserConversationMember'
                    roles             = @('owner')
                    'user@odata.bind' = "https://graph.microsoft.com/v1.0/users('$($_.id)')"
                }
            })
    }
    if ($Type -eq 'Group') { $body.topic = $Title }

    $requestedAt = [DateTime]::UtcNow
    $chat = Invoke-GraphRestMethod -Uri "$graphBaseUrl/chats" -Headers $MigrationHeaders -Method Post `
        -ContentType 'application/json' -Body ($body | ConvertTo-Json -Depth 6)
    if (-not $chat.id) { throw "Graph returned no chat id for '$Title'." }

    # A one-on-one chat that already existed (a real conversation between existing users) is returned as is.
    # Only chats the installer created are deleted by cleanup.
    $createdDateTime = ([DateTimeOffset]$chat.createdDateTime).UtcDateTime
    $createdByInstaller = $createdDateTime -ge $requestedAt.AddMinutes(-2)
    if (-not $createdByInstaller) {
        Write-InstallLogAction -Message "'$Title' uses an existing one-on-one chat; demo messages are added to it and cleanup will not delete it." -Level Warning
    }

    Set-PersonalContentStateEntry -Section Chats -Key $key -Value ([PSCustomObject]@{
            ChatId             = $chat.id
            Type               = $Type
            Title              = $Title
            WebUrl             = $chat.webUrl
            CreatedDateTime    = $chat.createdDateTime
            CreatedByInstaller = $createdByInstaller
            Imported           = @()
        })
    Write-InstallLogAction -Message "Ready: $Type chat '$Title' ($($chat.id))."
    return [PSCustomObject]@{ Key = $key; Id = $chat.id; WebUrl = $chat.webUrl; CreatedDateTime = $chat.createdDateTime }
}

function Import-WorkIQChatHistory {
    <#
    Imports backdated messages into a 1:1 or group chat with the beta chat migration API:
    startMigration -> POST messages (createdDateTime + from) -> completeMigration.
    Messages: Timestamp, Sender (display name), Message (plain text with @mentions) or Html, Members.
    #>
    param(
        [Parameter(Mandatory = $true)]$Chat,
        # Name of this conversation, recorded so a re-run never imports it twice.
        [Parameter(Mandatory = $true)][string]$Conversation,
        [Parameter(Mandatory = $true)]$Messages,
        [Parameter(Mandatory = $true)]$Settings,
        [Parameter(Mandatory = $true)][hashtable]$MigrationHeaders
    )

    $entry = Get-PersonalContentStateEntry -Section Chats -Key $Chat.Key
    if ($entry -and $Conversation -in @($entry.Imported)) {
        Write-InstallLogAction -Message "Chat conversation '$Conversation' was already imported - skipping."
        return 0
    }

    $Messages = @($Messages | Sort-Object -Property Timestamp)
    if ($Messages.Count -eq 0) { return 0 }

    $chatUrl = "$script:graphBetaUrl/chats/$($Chat.Id)"
    $chatCreated = if ($Chat.CreatedDateTime) { ([DateTimeOffset]$Chat.CreatedDateTime).UtcDateTime } else { [DateTime]::UtcNow }
    $earliest = $Messages[0].Timestamp.ToUniversalTime()
    $anchor = if ($chatCreated -lt $earliest) { $chatCreated } else { $earliest }
    $startBody = @{ conversationCreationDateTime = $anchor.AddSeconds(-60).ToString('yyyy-MM-ddTHH:mm:ss.fffZ') } | ConvertTo-Json

    try {
        $null = Invoke-GraphRestMethod -Uri "$chatUrl/startMigration" -Headers $MigrationHeaders -Method Post -ContentType 'application/json' -Body $startBody
    }
    catch {
        # A previous run that failed part-way leaves the chat in migration mode; carry on importing into it.
        if ("$($_.ErrorDetails.Message) $($_.Exception.Message)" -notmatch 'already|inProgress|migration mode') { throw }
        Write-InstallLogAction -Message "Chat '$Conversation' is already in migration mode - continuing the import." -Level Warning
    }

    $senderCache = @{}
    $lastUsedTimestamp = [DateTime]::MinValue
    try {
        foreach ($message in $Messages) {
            $timestamp = $message.Timestamp
            if ($timestamp -le $lastUsedTimestamp) { $timestamp = $lastUsedTimestamp.AddMilliseconds(1) }
            $lastUsedTimestamp = $timestamp

            $sender = Resolve-TeamsChatSender -SenderName $message.Sender -Settings $Settings -SenderCache $senderCache
            $rendered = if ($message.Html) {
                @{ contentType = 'html'; content = $message.Html; mentions = @() }
            }
            else {
                ConvertTo-TeamsChatMessageBody -Text $message.Message -MentionCandidates $message.Members -Settings $Settings -SenderCache $senderCache
            }

            $body = @{
                createdDateTime = $timestamp.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
                from            = @{ user = $sender }
                body            = @{ contentType = $rendered.contentType; content = $rendered.content }
            }
            if ($rendered.mentions.Count -gt 0) { $body.mentions = $rendered.mentions }

            $null = Invoke-GraphRestMethod -Uri "$chatUrl/messages" -Headers $MigrationHeaders -Method Post `
                -ContentType 'application/json; charset=utf-8' -Body ([System.Text.Encoding]::UTF8.GetBytes(($body | ConvertTo-Json -Depth 8)))
        }

        # Only complete once every message is in - completing after a partial failure locks in a half-imported chat.
        $null = Invoke-GraphRestMethod -Uri "$chatUrl/completeMigration" -Headers $MigrationHeaders -Method Post
    }
    catch {
        Write-InstallLogAction -Message "Chat import failed for '$Conversation': $($_.Exception.Message) $($_.ErrorDetails.Message)" -Level Error
        throw
    }

    $entry = Get-PersonalContentStateEntry -Section Chats -Key $Chat.Key
    $entry.Imported = @(@($entry.Imported) + $Conversation | Where-Object { $_ } | Select-Object -Unique)
    Set-PersonalContentStateEntry -Section Chats -Key $Chat.Key -Value $entry
    return $Messages.Count
}

function Add-WorkIQChatConversation {
    <#
    Creates (or reuses) the 1:1 or group chat for one conversation and imports its history.
    Returns the number of messages imported. Errors are logged and swallowed so one chat can't stop the site.
    #>
    param(
        [Parameter(Mandatory = $true)][ValidateSet('OneOnOne', 'Group')][string]$Type,
        [Parameter(Mandatory = $true)][string]$Title,
        [Parameter(Mandatory = $true)][string[]]$MemberNames,
        [Parameter(Mandatory = $true)]$Messages,
        [Parameter(Mandatory = $true)][string]$Scope,
        [Parameter(Mandatory = $true)]$Settings,
        [Parameter(Mandatory = $true)][hashtable]$MigrationHeaders
    )

    try {
        $cache = @{}
        $members = @(foreach ($name in $MemberNames) {
                $identity = Resolve-TeamsChatUserIdentity -Name $name -Settings $Settings -SenderCache $cache
                if (-not $identity) { throw "Chat member '$name' is not in the provisioned users list." }
                $identity
            })
        if ($Type -eq 'OneOnOne' -and $members.Count -ne 2) { throw "A one-on-one chat needs exactly 2 members; '$Title' has $($members.Count)." }
        if ($Type -eq 'Group' -and $members.Count -lt 3) { throw "A group chat needs at least 3 members; '$Title' has $($members.Count)." }

        $chat = Get-OrCreateWorkIQChat -Type $Type -Members $members -Scope $Scope -Title $Title -MigrationHeaders $MigrationHeaders
        try {
            $count = Import-WorkIQChatHistory -Chat $chat -Conversation "$($Scope):$Title" -Messages $Messages -Settings $Settings -MigrationHeaders $MigrationHeaders
        }
        catch {
            # The recorded chat was deleted since the last run: forget it and create a new one.
            if ([int]$_.Exception.Response.StatusCode -ne 404) { throw }
            Write-InstallLogAction -Message "Recorded chat for '$Title' no longer exists - creating a new one." -Level Warning
            Remove-PersonalContentStateEntry -Section Chats -Key $chat.Key
            $chat = Get-OrCreateWorkIQChat -Type $Type -Members $members -Scope $Scope -Title $Title -MigrationHeaders $MigrationHeaders
            $count = Import-WorkIQChatHistory -Chat $chat -Conversation "$($Scope):$Title" -Messages $Messages -Settings $Settings -MigrationHeaders $MigrationHeaders
        }
        if ($count) { Write-InstallLogAction -Message "Imported $count message(s) into $Type chat '$Title'." -Level Success }
        return $count
    }
    catch {
        Write-InstallLogAction -Message "Failed to provision $Type chat '$Title': $($_.Exception.Message) $($_.ErrorDetails.Message)" -Level Error
        return 0
    }
}

function Remove-WorkIQChats {
    <# Deletes every chat the installer recorded (DELETE /beta/chats/{id}, Chat.ManageDeletion.All). #>
    param([Parameter(Mandatory = $true)][hashtable]$MigrationHeaders)

    $state = Get-PersonalContentState
    $removed = 0
    foreach ($property in @($state.Chats.PSObject.Properties)) {
        if ($property.Value.CreatedByInstaller -ne $true) {
            # An existing one-on-one chat between real users: deleting it would delete their own history too.
            Write-InstallLogAction -Message "Kept chat '$($property.Value.Title)' ($($property.Value.ChatId)): it existed before the install, so the imported demo messages remain in it." -Level Warning
            $state.Chats.PSObject.Properties.Remove($property.Name)
            continue
        }
        try {
            Invoke-GraphRestMethod -Uri "$script:graphBetaUrl/chats/$($property.Value.ChatId)" -Headers $MigrationHeaders -Method Delete | Out-Null
            $removed++
        }
        catch {
            if ([int]$_.Exception.Response.StatusCode -ne 404) {
                Write-InstallLogAction -Message "Could not delete chat '$($property.Value.Title)' ($($property.Value.ChatId)): $($_.Exception.Message)" -Level Warning
                continue
            }
        }
        $state.Chats.PSObject.Properties.Remove($property.Name)
    }
    Save-PersonalContentState -State $state
    Write-InstallLogAction -Message "Removed $removed imported chat(s)."
}

# --- Personal calendar meetings ------------------------------------------------------------------------

function Remove-WorkIQOrganizerMeetings {
    <# Deletes the meetings the installer created on organizers' calendars (cancels them for attendees). #>
    param([Parameter(Mandatory = $true)][hashtable]$MigrationHeaders)

    $state = Get-PersonalContentState
    $removed = 0
    foreach ($property in @($state.Events.PSObject.Properties)) {
        $entry = $property.Value
        try {
            Invoke-GraphRestMethod -Uri "$graphBaseUrl/users/$($entry.Organizer)/events/$($entry.EventId)" -Headers $MigrationHeaders -Method Delete | Out-Null
            $removed++
        }
        catch {
            if ([int]$_.Exception.Response.StatusCode -ne 404) {
                Write-InstallLogAction -Message "Could not delete meeting '$($entry.Subject)' from $($entry.Organizer): $($_.Exception.Message)" -Level Warning
                continue
            }
        }
        $state.Events.PSObject.Properties.Remove($property.Name)
    }
    Save-PersonalContentState -State $state
    Write-InstallLogAction -Message "Removed $removed meeting(s) from organizer calendars."
}
