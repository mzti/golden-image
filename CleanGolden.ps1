# CleanGolden.ps1 - pre-Sysprep
$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue'
$source=Join-Path $env:TEMP 'source.msix'
try {
 Invoke-WebRequest 'https://cdn.winget.microsoft.com/cache/source.msix' -OutFile $source -UseBasicParsing -ErrorAction Stop
 $pkg=Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'Microsoft.Winget.Source'
 if (-not $pkg) { Add-AppxProvisionedPackage -Online -PackagePath $source -SkipLicense -ErrorAction Stop | Out-Null }
} finally { Remove-Item $source -Force -ErrorAction SilentlyContinue }
# Nao remover PowerShell, Terminal, App Installer nem AppX genericamente.
& dism.exe /Online /Cleanup-Image /StartComponentCleanup
if ($LASTEXITCODE -ne 0) { throw "DISM falhou: $LASTEXITCODE" }
Write-Host '[OK] CleanGolden finalizado' -ForegroundColor Green
