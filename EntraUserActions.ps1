# Requires Microsoft Graph PowerShell SDK
# Install if not already: Install-Module Microsoft.Graph -Scope CurrentUser -Force

# Connect to Microsoft Graph
#Connect-MgGraph -Scopes "User.Read.All","AuditLog.Read.All","Directory.ReadWrite.All"

# Set the UPN of the target user
$UserUPN = "ameer@elveradotech.onmicrosoft.com"

# Retrieve the user object
$User = Get-MgUser -UserId $UserUPN

Write-Host "Selected User:" $User.DisplayName "($User.UserPrincipalName)" -ForegroundColor Cyan

# Menu of options
Write-Host "Choose an action:" -ForegroundColor Yellow
Write-Host "1. Find user's last login"
Write-Host "2. Revoke all sign-in sessions"
Write-Host "3. Reset password"
Write-Host "4. Disable account"
Write-Host "5. Enable account"
Write-Host "6. Get assigned licenses"
Write-Host "7. Get MFA methods"
Write-Host "8. Exit"

$choice = Read-Host "Enter option number"

switch ($choice) {
    1 {
        # Last login (sign-in logs)
        $signIns = Get-MgAuditLogSignIn -Filter "userPrincipalName eq '$UserUPN'" -Top 1 -Sort "createdDateTime desc"
        if ($signIns) {
            Write-Host "Last login:" $signIns.CreatedDateTime "from" $signIns.ClientAppUsed
        } else {
            Write-Host "No sign-in records found."
        }
    }
    2 {
        # Revoke sessions
        Invoke-MgInvalidateUserRefreshToken -UserId $User.Id
        Write-Host "All sign-in sessions revoked for $UserUPN" -ForegroundColor Green
    }
    3 {
        # Reset password
        $newPassword = Read-Host "Enter new temporary password"
        Update-MgUser -UserId $User.Id -PasswordProfile @{ ForceChangePasswordNextSignIn = $true; Password = $newPassword }
        Write-Host "Password reset completed. User must change at next login." -ForegroundColor Green
    }
    4 {
        # Disable account
        Update-MgUser -UserId $User.Id -AccountEnabled:$false
        Write-Host "Account disabled." -ForegroundColor Red
    }
    5 {
        # Enable account
        Update-MgUser -UserId $User.Id -AccountEnabled:$true
        Write-Host "Account enabled." -ForegroundColor Green
    }
    6 {
        # Get licenses
        $licenses = Get-MgUserLicenseDetail -UserId $User.Id
        $licenses | ForEach-Object { Write-Host $_.SkuPartNumber }
    }
    7 {
        # Get MFA methods
        $methods = Get-MgUserAuthenticationMethod -UserId $User.Id
        $methods | ForEach-Object { Write-Host $_.AdditionalProperties }
    }
    8 {
        Write-Host "Exiting script..."
    }
    Default {
        Write-Host "Invalid choice."
    }
}
