# StartPostDeploy.ps1 - primeiro login do User
$ErrorActionPreference='Stop'
$task='MZTI-PostDeploy';$script='C:\Scripts\PostDeploy.ps1';$state='C:\ProgramData\MZTI'
New-Item -ItemType Directory -Path $state -Force | Out-Null
if (Test-Path "$state\PostDeploy.success") { return }
if (-not (Test-Path $script)) { throw "PostDeploy ausente: $script" }
$user=[Security.Principal.WindowsIdentity]::GetCurrent().Name
$action=New-ScheduledTaskAction -Execute "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\Scripts\PostDeploy.ps1"'
$principal=New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$trigger=New-ScheduledTaskTrigger -AtLogOn -User $user
$settings=New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 6) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $task -Action $action -Principal $principal -Trigger $trigger -Settings $settings -Force -ErrorAction Stop | Out-Null
Start-ScheduledTask -TaskName $task -ErrorAction Stop
Write-Host "[OK] $task iniciado para $user"
