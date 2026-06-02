Connect-MgGraph -Scopes "User.RevokeSessions.All" -NoWelcome

$user = Ameer@elveradotech.onmicrosoft.com

Revoke-MgUserSignInSession -UserId $User
