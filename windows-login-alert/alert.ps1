# Sends a WhatsApp message (via CallMeBot) when a session is opened on this PC.
# Called by the Scheduled Tasks created by install.ps1. Keep this file ASCII-only
# (Windows PowerShell 5.1 reads BOM-less scripts as ANSI).

param(
    [string]$Event = "Logon"
)

$ErrorActionPreference = "Stop"
$base = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg  = Get-Content -Raw -Path (Join-Path $base "config.json") | ConvertFrom-Json
$log  = Join-Path $base "alert.log"

# Who is on the console (the task itself runs as SYSTEM).
$user = $null
try { $user = (Get-CimInstance Win32_ComputerSystem).UserName } catch {}
if (-not $user) { $user = "inconnu" }

switch ($Event) {
    "Logon"  { $what = "Session t7llat (login)" }
    "Unlock" { $what = "PC t7ll (unlock)" }
    "Remote" { $what = "Connexion b Remote Desktop" }
    "Test"   { $what = "Test: l-alerte khddama" }
    default  { $what = $Event }
}

$warn = [char]::ConvertFromUtf32(0x26A0)
$time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$text = "$warn $what`nPC: $env:COMPUTERNAME`nUser: $user`nWa9t: $time"

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$url = "https://api.callmebot.com/whatsapp.php?phone=" +
       [uri]::EscapeDataString($cfg.phone) +
       "&text=" + [uri]::EscapeDataString($text) +
       "&apikey=" + [uri]::EscapeDataString($cfg.apikey)

# Right after login the network can take a moment: retry for about 2 minutes.
for ($i = 1; $i -le 12; $i++) {
    try {
        Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 20 | Out-Null
        Add-Content -Path $log -Value "$time OK   $Event $user"
        exit 0
    } catch {
        $err = $_.Exception.Message
        Start-Sleep -Seconds 10
    }
}
Add-Content -Path $log -Value "$time FAIL $Event $user : $err"
exit 1
