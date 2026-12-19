# StartPostDeploy.ps1 - chamado pelo FirstLogonCommands do User
$ErrorActionPreference = 'Stop'
$scriptPath = 'C:\Scripts\PostDeploy.ps1'
$taskName = 'MZTI-PostDeploy'
$stateDir = 'C:\ProgramData\MZTI'
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
if (Test-Path (Join-Path $stateDir 'PostDeploy.success')) { return }
if (-not (Test-Path $scriptPath)) { throw "Arquivo ausente: $scriptPath" }
$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$action = New-ScheduledTaskAction -Execute "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\Scripts\PostDeploy.ps1"'
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 6) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $taskName -Action $action -Principal $principal -Trigger $trigger -Settings $settings -Force -ErrorAction Stop | Out-Null
Start-ScheduledTask -TaskName $taskName -ErrorAction Stop
Write-Host "PostDeploy iniciado para $user"
