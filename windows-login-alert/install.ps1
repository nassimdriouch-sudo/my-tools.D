# Installs the login alert: copies alert.ps1 to C:\ProgramData\LoginAlert and
# creates Scheduled Tasks that run it at every logon, unlock and Remote Desktop
# connection, for any user. Run from an Administrator PowerShell.

#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

$dest = "C:\ProgramData\LoginAlert"
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Force -Path (Join-Path $PSScriptRoot "alert.ps1") -Destination $dest

$phone  = Read-Host "Numero WhatsApp dyalek b l-code (ex: +212600000000)"
$apikey = Read-Host "API key li 3titk CallMeBot"
@{ phone = $phone.Trim(); apikey = $apikey.Trim() } |
    ConvertTo-Json | Set-Content -Encoding ASCII -Path (Join-Path $dest "config.json")

# Only Administrators and SYSTEM may read the folder (it holds the API key).
icacls $dest /inheritance:r /grant:r "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" | Out-Null

$script    = Join-Path $dest "alert.ps1"
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                -StartWhenAvailable -MultipleInstances Parallel -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
$stateCls  = Get-CimClass -Namespace Root/Microsoft/Windows/TaskScheduler -ClassName MSFT_TaskSessionStateChangeTrigger

function New-StateTrigger([int]$state) {
    $t = New-CimInstance -CimClass $stateCls -ClientOnly
    $t.StateChange = $state   # 3 = remote connect, 8 = session unlock
    $t.Enabled = $true
    return $t
}

$tasks = @(
    @{ Name = "LoginAlert-Logon";  Event = "Logon";  Trigger = (New-ScheduledTaskTrigger -AtLogOn) },
    @{ Name = "LoginAlert-Unlock"; Event = "Unlock"; Trigger = (New-StateTrigger 8) },
    @{ Name = "LoginAlert-Remote"; Event = "Remote"; Trigger = (New-StateTrigger 3) }
)

foreach ($t in $tasks) {
    $action = New-ScheduledTaskAction -Execute "powershell.exe" `
        -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`" -Event $($t.Event)"
    Register-ScheduledTask -TaskName $t.Name -Action $action -Trigger $t.Trigger `
        -Principal $principal -Settings $settings -Force | Out-Null
    Write-Host "Task tcrea: $($t.Name)"
}

Write-Host "Kansift message dyal test..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -Event Test
if ($LASTEXITCODE -eq 0) {
    Write-Host "Safi! Chouf WhatsApp dyalek, khass ykon wslek message dyal test."
} else {
    Write-Host "Message ma tsiftch. Chouf $dest\alert.log w t2kd mn numero w API key."
}
