# Limpeza pre-Sysprep sem remover PowerShell/Terminal/AppInstaller
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
if (-not (Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'Microsoft.Winget.Source')) {
    $src = Join-Path $env:TEMP 'source.msix'
    try {
        Invoke-WebRequest 'https://cdn.winget.microsoft.com/cache/source.msix' -OutFile $src -UseBasicParsing -ErrorAction Stop
        Add-AppxProvisionedPackage -Online -PackagePath $src -SkipLicense -ErrorAction Stop | Out-Null
    }
    finally { Remove-Item $src -Force -ErrorAction SilentlyContinue }
}
#& dism.exe /Online /Cleanup-Image /StartComponentCleanup
if ($LASTEXITCODE -ne 0) { throw "DISM falhou: $LASTEXITCODE" }
