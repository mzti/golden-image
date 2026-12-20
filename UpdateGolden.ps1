# First logon, visible Windows PowerShell: only Windows Update and Winget
$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue'
$dir='C:\ProgramData\MZTI';New-Item -ItemType Directory -Path $dir -Force|Out-Null
$done=Join-Path $dir 'UpdateGolden.success'
if(Test-Path $done){exit 0}
Start-Transcript -Path (Join-Path $dir 'UpdateGolden.log') -Append|Out-Null
$ok=$false
try {
 Write-Host 'MZTI - WINDOWS UPDATE E WINGET' -ForegroundColor Cyan
 if(-not (Get-Module -ListAvailable PSWindowsUpdate)){
  Install-PackageProvider NuGet -Force -ErrorAction Stop|Out-Null
  Install-Module PSWindowsUpdate -Repository PSGallery -Scope AllUsers -Force -ErrorAction Stop
 }
 Import-Module PSWindowsUpdate -ErrorAction Stop
 Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot -ErrorAction Stop
 function Test-Winget {
  $c=Get-Command winget.exe -ErrorAction SilentlyContinue
  if(-not $c){return $false}
  try {& $c.Source --version|Out-Null;return ($LASTEXITCODE -eq 0)}catch{return $false}
 }
 if(-not (Test-Winget)){
  try {Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop}catch{Write-Warning $_.Exception.Message}
 }
 if(-not (Test-Winget)){
  Install-Module Microsoft.WinGet.Client -Repository PSGallery -Force -ErrorAction Stop
  Import-Module Microsoft.WinGet.Client -ErrorAction Stop
  Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
 }
 if(-not (Test-Winget)){throw 'Winget indisponivel apos reparo'}
 for($i=1;$i -le 2;$i++){
  Write-Host "Winget upgrade $i/2"
  & winget.exe upgrade --all --accept-source-agreements --accept-package-agreements --disable-interactivity
  if($LASTEXITCODE -ne 0){throw "Winget upgrade falhou: $LASTEXITCODE"}
 }
 New-Item -ItemType File -Path $done -Force|Out-Null
 $ok=$true
}catch{
 Write-Warning "Erro: $($_.Exception.Message)"
 Write-Warning "Linha: $($_.InvocationInfo.ScriptLineNumber)"
}finally{Stop-Transcript|Out-Null}
if($ok){
 $clean=Join-Path $dir 'CleanupGolden.cmd'
 @'
@echo off
ping 127.0.0.1 -n 8 >nul
if exist "C:\Scripts" rmdir /s /q "C:\Scripts"
exit /b 0
'@|Set-Content -Path $clean -Encoding ASCII
 Start-Process -FilePath "$env:WINDIR\System32\cmd.exe" -ArgumentList ('/c "'+$clean+'"') -WindowStyle Hidden
 Write-Host 'Atualizacoes concluidas. Pressione Enter para fechar.' -ForegroundColor Green
 [void](Read-Host)
 exit 0
}
Write-Warning 'Falha: scripts preservados para diagnostico.'
[void](Read-Host 'Pressione Enter para fechar')
exit 1
