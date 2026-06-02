# Requires Microsoft Graph PowerShell SDK
# Install if not already: Install-Module Microsoft.Graph -Scope CurrentUser -Force

# Connect to Microsoft Graph
Connect-MgGraph -Scopes "User.Read.All","AuditLog.Read.All","Directory.ReadWrite.All", "User.ManageIdentities.All"

# Set the UPN of the target user
$UserUPN = Read-Host "Enter the target user's UPN (e.g., user@domain.com)"

# Retrieve the user object
try {
    $User = Get-MgUser -UserId $UserUPN
    Write-Host "Selected User:" $User.DisplayName "($User.UserPrincipalName)" -ForegroundColor Cyan
} catch {
    Write-Host "Failed to find user. Please check the UPN." -ForegroundColor Red
    exit
}

# Menu of options
Write-Host "Choose an action:" -ForegroundColor Yellow
Write-Host "1.  Find user's last login"
Write-Host "2.  Revoke all sign-in sessions"
Write-Host "3.  Reset password"
Write-Host "4.  Disable account"
Write-Host "5.  Enable account"
Write-Host "6.  Get assigned licenses"
Write-Host "7.  Get MFA methods"
Write-Host "8.  Exit"
Write-Host "9.  Get user groups"
Write-Host "10. Get assigned roles"
Write-Host "11. Get devices registered"
Write-Host "12. Get mailbox settings"
Write-Host "13. Block sign-in temporarily"
Write-Host "14. Enable re-register multifactor authentication"
Write-Host "15. Get user's manager"
Write-Host "16. Update Job Title & Department"
Write-Host "17. Get direct reports"
Write-Host "18. Soft Delete user account"

$choice = Read-Host "Enter option number"

switch ($choice) {
    1 {
        $signIns = Get-MgAuditLogSignIn -Filter "userPrincipalName eq '$UserUPN'" -Top 1 -Sort "createdDateTime desc"
        if ($signIns) {
            Write-Host "Last login:" $signIns.CreatedDateTime "from" $signIns.ClientAppUsed
        } else {
            Write-Host "No sign-in records found."
        }
    }
    2 {
        Invoke-MgInvalidateUserRefreshToken -UserId $User.Id
        Write-Host "All sign-in sessions revoked for $UserUPN" -ForegroundColor Green
    }
    3 {
        $newPassword = Read-Host "Enter new temporary password"
        Update-MgUser -UserId $User.Id -PasswordProfile @{ ForceChangePasswordNextSignIn = $true; Password = $newPassword }
        Write-Host "Password reset completed. User must change at next login." -ForegroundColor Green
    }
    4 {
        Update-MgUser -UserId $User.Id -AccountEnabled:$false
        Write-Host "Account disabled." -ForegroundColor Red
    }
    5 {
        Update-MgUser -UserId $User.Id -AccountEnabled:$true
        Write-Host "Account enabled." -ForegroundColor Green
    }
    6 {
        $licenses = Get-MgUserLicenseDetail -UserId $User.Id
        if ($licenses) {
            $licenses | ForEach-Object { Write-Host $_.SkuPartNumber }
        } else {
            Write-Host "No licenses assigned."
        }
    }
    7 {
        $methods = Get-MgUserAuthenticationMethod -UserId $User.Id
        $methods | ForEach-Object { Write-Host $_.AdditionalProperties }
    }
    8 {
        Write-Host "Exiting script..."
    }
    9 {
        $groups = Get-MgUserMemberOf -UserId $User.Id
        $groups | ForEach-Object { Write-Host $_.Id $_.AdditionalProperties.displayName }
    }
    10 {
        $roles = Get-MgUserAppRoleAssignment -UserId $User.Id
        $roles | ForEach-Object { Write-Host $_.ResourceDisplayName ":" $_.AppRoleDisplayName }
    }
    11 {
        $devices = Get-MgUserOwnedDevice -UserId $User.Id
        if ($devices) {
            $devices | ForEach-Object { Write-Host $_.DisplayName $_.DeviceId }
        } else {
            Write-Host "No registered devices found."
        }
    }
    12 {
        $mailbox = Get-MgUserMailboxSetting -UserId $User.Id
        Write-Host "Mailbox Settings:" $mailbox.Language.DisplayName "," $mailbox.TimeZone
    }
    13 {
        # Note: AccountEnabled is the correct Graph property for blocking sign-in.
        Update-MgUser -UserId $User.Id -AccountEnabled:$false
        Write-Host "Sign-in temporarily blocked for $UserUPN" -ForegroundColor Red
    }
    14 {
        # Force re-register MFA
        Reset-MgUserAuthenticationMethod -UserId $User.Id
        Write-Host "MFA methods cleared. User must re-register at next login." -ForegroundColor Yellow
    }
    15 {
        try {
            $manager = Get-MgUserManager -UserId $User.Id
            Write-Host "Manager:" $manager.AdditionalProperties.displayName "($($manager.AdditionalProperties.userPrincipalName))" -ForegroundColor Cyan
        } catch {
            Write-Host "No manager assigned." -ForegroundColor Yellow
        }
    }
    16 {
        $newJobTitle = Read-Host "Enter new Job Title (leave blank to skip)"
        $newDepartment = Read-Host "Enter new Department (leave blank to skip)"
        
        $updateParams = @{}
        if (![string]::IsNullOrWhiteSpace($newJobTitle)) { $updateParams.JobTitle = $newJobTitle }
        if (![string]::IsNullOrWhiteSpace($newDepartment)) { $updateParams.Department = $newDepartment }
        
        if ($updateParams.Count -gt 0) {
            Update-MgUser -UserId $User.Id -BodyParameter $updateParams
            Write-Host "User profile updated successfully." -ForegroundColor Green
        } else {
            Write-Host "No updates provided."
        }
    }
    17 {
        $directReports = Get-MgUserDirectReport -UserId $User.Id
        if ($directReports) {
            Write-Host "Direct Reports:" -ForegroundColor Cyan
            $directReports | ForEach-Object { Write-Host "- $($_.AdditionalProperties.displayName) ($($_.AdditionalProperties.userPrincipalName))" }
        } else {
            Write-Host "No direct reports found."
        }
    }
    18 {
        $confirm = Read-Host "Are you sure you want to delete this user? This will send the account to the recycle bin. (Y/N)"
        if ($confirm -eq 'Y' -or $confirm -eq 'y') {
            Remove-MgUser -UserId $User.Id
            Write-Host "User deleted and moved to the recycle bin." -ForegroundColor Red
        } else {
            Write-Host "Deletion cancelled." -ForegroundColor Green
        }
    }
    Default {
        Write-Host "Invalid choice."
    }
}
