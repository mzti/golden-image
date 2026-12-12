Write-Host ""
Write-Host "MZTI GOLDEN CLEANUP" -ForegroundColor Cyan
Write-Host ""

#
# REMOÇÃO DE PACOTES QUE COSTUMAM QUEBRAR O SYSPREP
#

Write-Host "Removendo pacotes AppX problemáticos..." -ForegroundColor Yellow

$Packages = @(
    "*WinGet*",
    "*Winget.Source*",
    "*Microsoft.PowerShell*",
    "*WindowsTerminal*"
)

foreach ($Package in $Packages) {
    try {
        Get-AppxPackage -AllUsers $Package |
        Remove-AppxPackage `
            -AllUsers `
            -ErrorAction SilentlyContinue
    }
    catch {}
}



#
# TEMP DO USUÁRIO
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
