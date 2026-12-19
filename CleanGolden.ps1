# Run before Sysprep, elevated
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$existing=Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'Microsoft.Winget.Source'
if(-not $existing){
 $source=Join-Path $env:TEMP 'source.msix'
 try {
  Invoke-WebRequest -Uri 'https://cdn.winget.microsoft.com/cache/source.msix' -OutFile $source -UseBasicParsing -ErrorAction Stop
  Add-AppxProvisionedPackage -Online -PackagePath $source -SkipLicense -ErrorAction Stop | Out-Null
 } finally {Remove-Item $source -Force -ErrorAction SilentlyContinue}
}
& dism.exe /Online /Cleanup-Image /StartComponentCleanup
if($LASTEXITCODE -ne 0){throw "DISM falhou: $LASTEXITCODE"}
Write-Host '[OK] Limpeza pre-Sysprep concluida.' -ForegroundColor Green
