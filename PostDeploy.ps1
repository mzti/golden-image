# First login only: Windows Update + Winget, visible Windows PowerShell 5.1
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$state='C:\ProgramData\MZTI'
New-Item -ItemType Directory -Path $state -Force | Out-Null
$done=Join-Path $state 'PostDeploy.success'
if(Test-Path $done){Write-Host 'Atualizacoes ja concluidas.';exit 0}
$admin=[Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if(-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Execute o PowerShell como administrador.'}
Start-Transcript -Path (Join-Path $state 'PostDeploy.log') -Append | Out-Null
$ok=$false
try {
 Write-Host 'MZTI - WINDOWS UPDATE E WINGET' -ForegroundColor Cyan
 if(-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)){
  Install-PackageProvider -Name NuGet -Force -ErrorAction Stop | Out-Null
 }
 if(-not (Get-Module -ListAvailable -Name PSWindowsUpdate)){
  Install-Module -Name PSWindowsUpdate -Repository PSGallery -Scope AllUsers -Force -ErrorAction Stop
 }
 Import-Module PSWindowsUpdate -ErrorAction Stop
 Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot -ErrorAction Stop
 function Test-Winget {
  $c=Get-Command winget.exe -ErrorAction SilentlyContinue
  if(-not $c){return $false}
  try { & $c.Source --version | Out-Null; return ($LASTEXITCODE -eq 0) } catch {return $false}
 }
 if(-not (Test-Winget)){
  try {Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop}
  catch {Write-Warning "Registro App Installer: $($_.Exception.Message)"}
 }
 if(-not (Test-Winget)){
  if(-not (Get-Module -ListAvailable Microsoft.WinGet.Client)){
   Install-Module Microsoft.WinGet.Client -Repository PSGallery -Force -ErrorAction Stop
  }
  Import-Module Microsoft.WinGet.Client -ErrorAction Stop
  Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
 }
 if(-not (Test-Winget)){throw 'Winget indisponivel apos reparo.'}
 for($i=1;$i -le 2;$i++){
  Write-Host "Winget upgrade $i/2" -ForegroundColor Cyan
  & winget.exe upgrade --all --accept-source-agreements --accept-package-agreements --disable-interactivity
  if($LASTEXITCODE -ne 0){throw "Winget upgrade $i falhou: $LASTEXITCODE"}
 }
 New-Item -ItemType File -Path $done -Force | Out-Null
 $ok=$true
 Write-Host 'Atualizacoes concluidas.' -ForegroundColor Green
} catch {
 Write-Warning "Falha: $($_.Exception.Message)"
 Write-Warning "Linha: $($_.InvocationInfo.ScriptLineNumber)"
 Write-Warning "Comando: $($_.InvocationInfo.Line)"
} finally {Stop-Transcript | Out-Null}
if($ok){
 # Cleanup from an external cmd file after this PowerShell exits.
 $cleanup=Join-Path $state 'CleanupGolden.cmd'
 @'
@echo off
setlocal
ping 127.0.0.1 -n 8 >nul
if exist "C:\Scripts" rmdir /s /q "C:\Scripts"
exit /b 0
'@ | Set-Content -Path $cleanup -Encoding ASCII
 Start-Process -FilePath "$env:WINDIR\System32\cmd.exe" -ArgumentList '/c',('"'+$cleanup+'"') -WindowStyle Hidden
 Write-Host 'Limpeza agendada. Pressione Enter para fechar.' -ForegroundColor Green
 [void](Read-Host)
 exit 0
}
Write-Host 'Falha: C:\Scripts preservado para diagnostico.' -ForegroundColor Yellow
[void](Read-Host 'Pressione Enter para fechar')
exit 1
