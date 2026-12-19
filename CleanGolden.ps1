# CleanGolden.ps1 - limpeza pre-Sysprep
$ErrorActionPreference = 'Stop'
Write-Host 'MZTI GOLDEN CLEANUP' -ForegroundColor Cyan
$source = Join-Path $env:TEMP 'source.msix'
try {
    Invoke-WebRequest -Uri 'https://cdn.winget.microsoft.com/cache/source.msix' -OutFile $source -UseBasicParsing -ErrorAction Stop
    Add-AppxProvisionedPackage -Online -PackagePath $source -SkipLicense -ErrorAction Stop | Out-Null
    Write-Host '[OK] Winget.Source provisionado.'
} finally { Remove-Item $source -Force -ErrorAction SilentlyContinue }
# Nao remover App Installer, Terminal ou PowerShell 5.1.
foreach ($dir in @($env:TEMP, "$env:WINDIR\Temp")) {
    Get-ChildItem -LiteralPath $dir -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}
& dism.exe /Online /Cleanup-Image /StartComponentCleanup
if ($LASTEXITCODE -ne 0) { throw "DISM falhou: $LASTEXITCODE" }
Write-Host '[OK] Limpeza finalizada.' -ForegroundColor Green
