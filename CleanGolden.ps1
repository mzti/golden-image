Write-Host ""
Write-Host "MZTI GOLDEN CLEANUP" -ForegroundColor Cyan
Write-Host ""

#
# WINGET SOURCE - PROVISIONAMENTO
#

Write-Host "Provisionando Winget.Source..." -ForegroundColor Yellow

$Source = Join-Path $env:TEMP "source.msix"

try {
    Invoke-WebRequest `
        -Uri "https://cdn.winget.microsoft.com/cache/source.msix" `
        -OutFile $Source `
        -UseBasicParsing `
        -ErrorAction Stop

    Add-AppxProvisionedPackage `
        -Online `
        -PackagePath $Source `
        -SkipLicense `
        -ErrorAction Stop | Out-Null

    Write-Host "[OK] Winget.Source provisionado." -ForegroundColor Green
}
catch {
    Write-Host "[ERRO] $($_.Exception.Message)" -ForegroundColor Red
    throw
}
finally {
    Remove-Item $Source -Force -ErrorAction SilentlyContinue
}


#
# TEMP DO USUARIO
#

Remove-Item `
    "$env:TEMP\*" `
    -Recurse `
    -Force `
    -ErrorAction SilentlyContinue

#
# TEMP DO WINDOWS
#

Remove-Item `
    "C:\Windows\Temp\*" `
    -Recurse `
    -Force `
    -ErrorAction SilentlyContinue

#
# LIXEIRA
#

try {

    Clear-RecycleBin `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

#
# LIMPEZA DE DISCO
#

Write-Host "Executando Limpeza de Disco..." -ForegroundColor Yellow

cleanmgr /sageset:1

cleanmgr /sagerun:1

#
# COMPONENT STORE
#

Write-Host "Executando DISM..." -ForegroundColor Yellow

DISM /Online `
    /Cleanup-Image `
    /StartComponentCleanup `
    /ResetBase

Write-Host ""
Write-Host "LIMPEZA FINALIZADA" -ForegroundColor Green
Write-Host ""