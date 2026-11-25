# Shared mailboxes (for example "Caldova Procurement Desk").
# Microsoft Graph can't create shared mailboxes or grant mailbox permissions, so this uses Exchange Online
# PowerShell (ExchangeOnlineManagement) signed in as the installing admin. Shared mailboxes need no licence.
# Their email is written with the same certificate token and code as user mail (Import-UserEmails).

function Connect-WorkIQExchangeOnline {
    param([Parameter(Mandatory = $true)][string]$TenantPrefix)

    if (Get-Command Get-ConnectionInformation -ErrorAction SilentlyContinue) {
        if (@(Get-ConnectionInformation | Where-Object { $_.State -eq 'Connected' }).Count) { return }
    }
    if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
        Write-InstallLogAction -Message "ExchangeOnlineManagement module was not found. Installing it for the current user..."
        Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser -Force -ErrorAction Stop
    }
    Import-Module ExchangeOnlineManagement -ErrorAction Stop
    Write-Host "Signing in to Exchange Online to manage shared mailboxes. Use the same Global Administrator account." -ForegroundColor Yellow
    Connect-ExchangeOnline -Organization "$TenantPrefix.onmicrosoft.com" -ShowBanner:$false -ErrorAction Stop
    Write-InstallLogAction -Message "Connected to Exchange Online."
}

function Add-SharedMailboxes {
    <#
    Creates the site's shared mailboxes (if missing) and grants Full Access (auto-mapped in Outlook) and
    Send As to the listed users, then waits until Graph can write to them. Returns $true when every mailbox
    is ready, so the caller can skip the shared mailbox email otherwise.
    #>
    param(
        [Parameter(Mandatory = $true)]$Site,
        [Parameter(Mandatory = $true)][hashtable]$MailHeaders
    )

    $mailboxes = @($Site.Content.SharedMailboxes | Where-Object { $_ })
    $allReady = $true
    foreach ($mailbox in $mailboxes) {
        try {
            $existing = Get-EXOMailbox -Identity $mailbox.Email -ErrorAction SilentlyContinue
            if (-not $existing) {
                $null = New-Mailbox -Shared -Name $mailbox.DisplayName -DisplayName $mailbox.DisplayName -Alias $mailbox.Alias `
                    -PrimarySmtpAddress $mailbox.Email -ErrorAction Stop
                Write-InstallLogAction -Message "Created shared mailbox '$($mailbox.DisplayName)' ($($mailbox.Email))."
            }
            else {
                Write-InstallLogAction -Message "Shared mailbox '$($mailbox.Email)' already exists, skipping creation."
            }

            foreach ($user in @($mailbox.FullAccess | Where-Object { $_ })) {
                try {
                    $null = Add-MailboxPermission -Identity $mailbox.Email -User $user -AccessRights FullAccess -InheritanceType All -AutoMapping $true -ErrorAction Stop
                    Write-InstallLogAction -Message "Granted $user Full Access to '$($mailbox.Email)'."
                }
                catch {
                    if ($_.Exception.Message -notmatch 'already') { throw }
                }
            }
            foreach ($user in @($mailbox.SendAs | Where-Object { $_ })) {
                try {
                    $null = Add-RecipientPermission -Identity $mailbox.Email -Trustee $user -AccessRights SendAs -Confirm:$false -ErrorAction Stop
                    Write-InstallLogAction -Message "Granted $user Send As on '$($mailbox.Email)'."
                }
                catch {
                    if ($_.Exception.Message -notmatch 'already') { throw }
                }
            }

            # A new mailbox takes a few minutes to show up in Graph.
            $deadline = (Get-Date).AddMinutes(10)
            $ready = $false
            do {
                try {
                    $null = Invoke-GraphRestMethod -Uri "$graphBaseUrl/users/$($mailbox.Email)/mailFolders/inbox?`$select=id" -Headers $MailHeaders -Method Get
                    $ready = $true
                }
                catch {
                    Write-InstallLogAction -Message "Waiting for shared mailbox '$($mailbox.Email)' to be available in Microsoft Graph..."
                    Start-Sleep -Seconds 30
                }
            } while (-not $ready -and (Get-Date) -lt $deadline)
            if (-not $ready) { throw "The mailbox was not reachable through Microsoft Graph after 10 minutes." }
        }
        catch {
            $allReady = $false
            Write-InstallLogAction -Message "Failed to provision shared mailbox '$($mailbox.Email)': $($_.Exception.Message)" -Level Error
        }
    }
    return $allReady
}

function Remove-SharedMailboxes {
    <# Deletes the shared mailboxes defined in the content file, including their soft-deleted copies. #>
    param(
        [Parameter(Mandatory = $true)][string]$ContentPath,
        [Parameter(Mandatory = $true)][string]$TenantPrefix
    )

    $contentConfig = (Get-Content -LiteralPath $ContentPath -Raw).Replace('<TENANTPREFIX>', $TenantPrefix) | ConvertFrom-Json
    foreach ($mailbox in @($contentConfig.Sites | ForEach-Object { $_.Content.SharedMailboxes } | Where-Object { $_ })) {
        try {
            if (Get-EXOMailbox -Identity $mailbox.Email -ErrorAction SilentlyContinue) {
                Remove-Mailbox -Identity $mailbox.Email -Confirm:$false -ErrorAction Stop
                Write-InstallLogAction -Message "Removed shared mailbox '$($mailbox.Email)'."
            }
            else {
                Write-InstallLogAction -Message "Shared mailbox '$($mailbox.Email)' does not exist, skipping."
            }
            # Purge the soft-deleted copy so the address can be reused by a later install.
            $softDeleted = Get-Mailbox -SoftDeletedMailbox -Identity $mailbox.Email -ErrorAction SilentlyContinue
            if ($softDeleted) {
                Remove-Mailbox -Identity $softDeleted.ExchangeGuid.ToString() -PermanentlyDelete -Confirm:$false -ErrorAction Stop
                Write-InstallLogAction -Message "Purged soft-deleted shared mailbox '$($mailbox.Email)'."
            }
        }
        catch {
            Write-InstallLogAction -Message "Failed to remove shared mailbox '$($mailbox.Email)': $($_.Exception.Message)" -Level Warning
        }
    }
}
