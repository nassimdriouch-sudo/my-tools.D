# Removes the login alert tasks and files. Run from an Administrator PowerShell.

#Requires -RunAsAdministrator
foreach ($name in "LoginAlert-Logon", "LoginAlert-Unlock", "LoginAlert-Remote") {
    Unregister-ScheduledTask -TaskName $name -Confirm:$false -ErrorAction SilentlyContinue
}
Remove-Item -Recurse -Force "C:\ProgramData\LoginAlert" -ErrorAction SilentlyContinue
Write-Host "L-alerte t7ydat."
