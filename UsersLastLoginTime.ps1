$CompanyName = "Elverado"
$ReportName  = "LastLoginTime"
$OutputFolder = "C:\Temp"

$FileName = "$CompanyName"+"$ReportName"+"_$(get-date -f dd-MM-yyyy).csv"

cd "$OutputFolder"


$users = Get-MgUser -All -Property 'UserPrincipalName','SignInActivity','Mail','DisplayName'| Select-Object @{N='UserPrincipalName';E={$_.UserPrincipalName}}, @{N='DisplayName';E={$_.DisplayName }}, @{N='Mail';E={$_.Mail }}, @{N='LastSignInDate';E={$_.SignInActivity.LastSignInDateTime}}

$users | Export-Csv "$FileName" -NoTypeInformation -Encoding UTF8


