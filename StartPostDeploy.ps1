# StartPostDeploy.ps1

$ErrorActionPreference = "Stop"

$TaskName = "MZTI-PostDeploy"
$Script = "C:\Scripts\PostDeploy.ps1"

if (-not (Test-Path $Script)) {
    throw "PostDeploy.ps1 nao encontrado."
}

$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$Script`""

$Principal = New-ScheduledTaskPrincipal `
    -UserId "$env:COMPUTERNAME\User" `
    -LogonType Interactive `
    -RunLevel Highest

$Settings = New-ScheduledTaskSettingsSet `
    -ExecutionTimeLimit (New-TimeSpan -Hours 6) `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $Action `
    -Principal $Principal `
    -Settings $Settings `
    -Force | Out-Null

Start-ScheduledTask -TaskName $TaskName

Write-Host "MZTI PostDeploy iniciado." -ForegroundColor Green
