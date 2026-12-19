# PostDeploy.ps1 - executar no contexto User, elevado
$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue'
$state='C:\ProgramData\MZTI';New-Item -ItemType Directory -Path $state -Force | Out-Null
$success=Join-Path $state 'PostDeploy.success'
if (Test-Path $success) { exit 0 }
Start-Transcript -Path (Join-Path $state 'PostDeploy.log') -Append | Out-Null
$completed=$false
try {
 Write-Host 'MZTI POST DEPLOY' -ForegroundColor Cyan
 # Reforco HKCU para o perfil User; evita mexer em AppX e em outros perfis.
 $advanced='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
 New-Item $advanced -Force | Out-Null
 Set-ItemProperty $advanced -Name TaskbarDa -Type DWord -Value 0
 Set-ItemProperty $advanced -Name ShowTaskViewButton -Type DWord -Value 0
 $spotlight='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
 New-Item $spotlight -Force | Out-Null
 foreach ($key in @('RotatingLockScreenEnabled','RotatingLockScreenOverlayEnabled','SubscribedContent-338387Enabled')) {
  New-ItemProperty $spotlight -Name $key -PropertyType DWord -Value 0 -Force | Out-Null
 }
 $policy='HKLM:\SOFTWARE\Policies\Microsoft\Dsh'
 New-Item $policy -Force | Out-Null
 New-ItemProperty $policy -Name AllowNewsAndInterests -PropertyType DWord -Value 0 -Force | Out-Null
 # Drivers desconhecidos: diagnostico, nao remover cegamente.
 Get-PnpDevice | Where-Object Status -eq 'Unknown' | Out-File (Join-Path $state 'DevicesUnknown.txt')
 if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
  Install-PackageProvider NuGet -Force -ErrorAction Stop | Out-Null
  Install-Module PSWindowsUpdate -Scope AllUsers -Force -ErrorAction Stop
 }
 Import-Module PSWindowsUpdate -ErrorAction Stop
 Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot -ErrorAction Stop
 function Test-Winget {
  $command=Get-Command winget.exe -ErrorAction SilentlyContinue
  if (-not $command) { return $false }
  try { & $command.Source --version | Out-Null;return ($LASTEXITCODE -eq 0) } catch { return $false }
 }
 if (-not (Test-Winget)) {
  try { Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop }
  catch { Write-Warning $_.Exception.Message }
 }
 if (-not (Test-Winget)) {
  Install-Module Microsoft.WinGet.Client -Repository PSGallery -Force -ErrorAction Stop
  Import-Module Microsoft.WinGet.Client -ErrorAction Stop
  Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
 }
 if (-not (Test-Winget)) { throw 'Winget indisponivel apos reparo.' }
 for ($i=1;$i -le 2;$i++) {
  winget upgrade --all --accept-source-agreements --accept-package-agreements --disable-interactivity
  if ($LASTEXITCODE -ne 0) { throw "Winget falhou na execucao $i : $LASTEXITCODE" }
 }
 $desktop='C:\Users\Public\Desktop';New-Item -ItemType Directory -Path $desktop -Force | Out-Null
 Invoke-WebRequest 'https://download.anydesk.com/AnyDesk-CM.exe' -OutFile (Join-Path $desktop 'AnyDesk.exe') -UseBasicParsing -ErrorAction Stop
 New-Item -ItemType File -Path $success -Force | Out-Null
 $completed=$true
} catch { Write-Warning "PostDeploy falhou: $($_.Exception.Message)" }
finally { Stop-Transcript | Out-Null }
if ($completed) {
 Unregister-ScheduledTask -TaskName 'MZTI-PostDeploy' -Confirm:$false -ErrorAction SilentlyContinue
 Write-Host '[OK] PostDeploy concluido' -ForegroundColor Green
 exit 0
}
exit 1
