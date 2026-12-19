# InstallGolden.ps1
# MZTI Golden Image Installer

$Repo = "https://raw.githubusercontent.com/mzti/golden-image/main"

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       MZTI GOLDEN INSTALLER"
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

#
# Verificações
#

if (-not (Test-Path "C:\Windows\System32\Sysprep")) {
    Write-Host "Sysprep nao encontrado." -ForegroundColor Red
    return
}

#
# Função de Download
#

function Get-RepoFile {

    param(
        [string]$Uri,
        [string]$Destination
    )

    try {

        Write-Host ""
        Write-Host "Validando $Uri"

        $Response = Invoke-WebRequest `
            -Uri $Uri `
            -Method Head `
            -UseBasicParsing `
            -ErrorAction Stop

        if ($Response.StatusCode -ne 200) {
            throw "HTTP $($Response.StatusCode)"
        }

        Invoke-WebRequest `
            -Uri $Uri `
            -OutFile $Destination `
            -UseBasicParsing `
            -ErrorAction Stop

        if (-not (Test-Path $Destination)) {
            throw "Arquivo nao encontrado apos download."
        }

        $FileSize = (Get-Item $Destination).Length

        if ($FileSize -le 0) {
            throw "Arquivo vazio."
        }

        Write-Host "[OK] $Destination" -ForegroundColor Green

    }
    catch {

        Write-Host "[ERRO] $Uri" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Yellow

        throw
    }
}

#
# Diretórios
#

Write-Host ""
Write-Host "Preparando diretorios..." -ForegroundColor Yellow

New-Item `
    -ItemType Directory `
    -Path "C:\Scripts" `
    -Force | Out-Null

New-Item `
    -ItemType Directory `
    -Path "C:\Windows\Setup\Scripts" `
    -Force | Out-Null

#
# Downloads
#

Write-Host ""
Write-Host "Baixando arquivos..." -ForegroundColor Yellow

try {

    Get-RepoFile `
        -Uri "$Repo/unattend.xml" `
        -Destination "C:\Windows\System32\Sysprep\unattend.xml"

    Get-RepoFile `
        -Uri "$Repo/PostDeploy.ps1" `
        -Destination "C:\Scripts\PostDeploy.ps1"

    Get-RepoFile `
        -Uri "$Repo/CleanGolden.ps1" `
        -Destination "C:\Scripts\CleanGolden.ps1"

    Get-RepoFile `
        -Uri "$Repo/StartPostDeploy.ps1" `
        -Destination "C:\Scripts\StartPostDeploy.ps1"

    Get-RepoFile `
        -Uri "$Repo/SetupComplete.cmd" `
        -Destination "C:\Windows\Setup\Scripts\SetupComplete.cmd"

}
catch {

    Write-Host ""
    Write-Host "Falha ao baixar arquivos." -ForegroundColor Red
    Write-Host ""

    return
}

#
# Validação local
#

Write-Host ""
Write-Host "Validando arquivos locais..." -ForegroundColor Yellow
Write-Host ""

$Files = @(
    "C:\Windows\System32\Sysprep\unattend.xml",
    "C:\Scripts\PostDeploy.ps1",
    "C:\Scripts\CleanGolden.ps1",
    "C:\Windows\Setup\Scripts\SetupComplete.cmd"
)

$Failed = $false

foreach ($File in $Files) {
    if (Test-Path $File) {
        Write-Host "[OK] $File" -ForegroundColor Green
    }
    else {
        Write-Host "[ERRO] $File" -ForegroundColor Red
        $Failed = $true
    }
}

if ($Failed) {
    Write-Host ""
    Write-Host "Falha na validacao dos arquivos." -ForegroundColor Red
    Write-Host ""
    return
}

#
# Resumo
#

Write-Host ""
Write-Host "Arquivos instalados com sucesso." -ForegroundColor Green
Write-Host ""

Write-Host "Arquivos:" -ForegroundColor Cyan

Write-Host " - C:\Windows\System32\Sysprep\unattend.xml"
Write-Host " - C:\Scripts\PostDeploy.ps1"
Write-Host " - C:\Scripts\CleanGolden.ps1"
Write-Host " - C:\Windows\Setup\Scripts\SetupComplete.cmd"

#
# Executa CleanGolden
#

Write-Host ""
Write-Host "Executando CleanGolden..." -ForegroundColor Yellow
Write-Host ""

powershell.exe `
    -ExecutionPolicy Bypass `
    -File "C:\Scripts\CleanGolden.ps1"

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host " Golden pronta para captura"
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""

Write-Host "Checklist:" -ForegroundColor Cyan

Write-Host ""
Write-Host "1 - Executar MZTOOL"
Write-Host "2 - Implementacao Completa"
Write-Host "3 - Ajustar Visual Effects"
Write-Host "4 - Definir Chrome como navegador padrao"
Write-Host "5 - Definir Acrobat como PDF padrao"
Write-Host "6 - Conferir area de trabalho"
Write-Host "7 - Conferir taskbar"
Write-Host "8 - Conferir atalhos"

Write-Host ""
Write-Host "Comando final:" -ForegroundColor Yellow
Write-Host ""

Write-Host "sysprep /generalize /oobe /shutdown"

Write-Host ""