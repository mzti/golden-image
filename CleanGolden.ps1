Write-Host ""
Write-Host "MZTI GOLDEN CLEANUP" -ForegroundColor Cyan
Write-Host ""

#
# APPX QUE BLOQUEIAM O SYSPREP
#

Write-Host "Removendo AppX problematicos..." -ForegroundColor Yellow

try {

    Get-AppxPackage -AllUsers |
    Where-Object {
        $_.Name -eq "Microsoft.Winget.Source"
    } |
    ForEach-Object {

        Write-Host "Removendo $($_.Name)"

        Remove-AppxPackage `
            -Package $_.PackageFullName `
            -AllUsers `
            -ErrorAction SilentlyContinue

    }

}
catch {}

try {

    Get-AppxPackage -AllUsers |
    Where-Object {
        $_.Name -eq "Microsoft.PowerShell"
    } |
    ForEach-Object {

        Write-Host "Removendo $($_.Name)"

        Remove-AppxPackage `
            -Package $_.PackageFullName `
            -AllUsers `
            -ErrorAction SilentlyContinue

    }

}
catch {}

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