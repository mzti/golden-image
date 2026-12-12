# InstallGolden.ps1

$Repo =
"https://raw.githubusercontent.com/mzti/golden-image/main"

Write-Host ""
Write-Host "MZTI GOLDEN INSTALLER" -ForegroundColor Cyan
Write-Host ""

#
# Diretórios
#

New-Item `
    -ItemType Directory `
    -Path "C:\Scripts" `
    -Force | Out-Null

New-Item `
    -ItemType Directory `
    -Path "C:\Windows\Setup\Scripts" `
    -Force | Out-Null

#
# Download dos arquivos
#

Write-Host "Baixando arquivos..." -ForegroundColor Yellow

Invoke-WebRequest `
    -Uri "$Repo/unattend.xml" `
    -OutFile "C:\Windows\System32\Sysprep\unattend.xml"

Invoke-WebRequest `
    -Uri "$Repo/PostDeploy.ps1" `
    -OutFile "C:\Scripts\PostDeploy.ps1"

Invoke-WebRequest `
    -Uri "$Repo/CleanGolden.ps1" `
    -OutFile "C:\Scripts\CleanGolden.ps1"

Invoke-WebRequest `
    -Uri "$Repo/SetupComplete.cmd" `
    -OutFile "C:\Windows\Setup\Scripts\SetupComplete.cmd"

#
# Confirmação
#

Write-Host ""
Write-Host "Arquivos instalados com sucesso." -ForegroundColor Green
Write-Host ""

Write-Host "Arquivos instalados:" -ForegroundColor Cyan
Write-Host ""

Write-Host "C:\Windows\System32\Sysprep\Unattend.xml"
Write-Host "C:\Scripts\PostDeploy.ps1"
Write-Host "C:\Scripts\CleanGolden.ps1"
Write-Host "C:\Windows\Setup\Scripts\SetupComplete.cmd"

Write-Host ""
Write-Host "Golden pronta para captura."
Write-Host ""