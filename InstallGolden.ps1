# InstallGolden.ps1

$Repo = "https://raw.githubusercontent.com/mzti/golden-image/main"

Write-Host ""
Write-Host "MZTI GOLDEN INSTALLER" -ForegroundColor Cyan
Write-Host ""

#
# Verificações
#

if (-not (Test-Path "C:\Windows\System32\Sysprep")) {
    Write-Host "Sysprep nao encontrado." -ForegroundColor Red
    return
}

#
# Função de Download com validação HTTP
#

function Get-RepoFile {

    param(
        [string]$Uri,
        [string]$Destination
    )

    try {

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
            throw "Arquivo baixado vazio."
        }

        Write-Host "[OK] $Uri" -ForegroundColor Green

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
Write-Host ""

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
        -Uri "$Repo/SetupComplete.cmd" `
        -Destination "C:\Windows\Setup\Scripts\SetupComplete.cmd"

}
catch {

    Write-Host ""
    Write-Host "Falha durante o download dos arquivos." -ForegroundColor Red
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

Write-Host "Arquivos instalados:" -ForegroundColor Cyan
Write-Host ""

Write-Host "C:\Windows\System32\Sysprep\unattend.xml"
Write-Host "C:\Scripts\PostDeploy.ps1"
Write-Host "C:\Scripts\CleanGolden.ps1"
Write-Host "C:\Windows\Setup\Scripts\SetupComplete.cmd"

Write-Host ""
Write-Host "Golden pronta para captura." -ForegroundColor Green
Write-Host ""