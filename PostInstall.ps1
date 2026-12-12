# Salvar em C:\Scripts.

Set-ExecutionPolicy Bypass -Scope Process -Force

Write-Host "MZTI POST DEPLOY"

#
# Criação do usuário padrão
#

try {

    if (-not (Get-LocalUser -Name "User" -ErrorAction SilentlyContinue)) {
        net user User "" /add
    }

    net localgroup Administrators User /add

}
catch {}

#
# Instalação do PSWindowsUpdate
#

try {

    Install-PackageProvider NuGet -Force

    Set-PSRepository PSGallery -InstallationPolicy Trusted

    if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
        Install-Module PSWindowsUpdate -Force
    }

    Import-Module PSWindowsUpdate

}
catch {}

#
# Remove dispositivos ocultos
# Mesmo conceito do REMOVEGHOSTDRIVERS do MZTOOL
#

try {

    Get-PnpDevice |
    Where-Object { $_.Status -eq 'Unknown' } |
    ForEach-Object {

        pnputil /remove-device $_.InstanceId

    }

}
catch {}

#
# Windows Update + Drivers
# Mesmo conceito do WINUPDATE do MZTOOL
#

try {

    Install-WindowsUpdate `
        -MicrosoftUpdate `
        -AcceptAll `
        -IgnoreReboot

}
catch {}

#
# Atualização dos aplicativos já presentes na Golden
#
# Mesmo conceito do WINGETUPGRADE do MZTOOL
#

try {

    winget upgrade --all `
        --accept-source-agreements `
        --accept-package-agreements

    winget upgrade --all `
        --accept-source-agreements `
        --accept-package-agreements

}
catch {}

#
# AnyDesk portátil
# Mesmo link do MZTOOL
#

try {

    Invoke-WebRequest `
        -Uri "https://download.anydesk.com/AnyDesk-CM.exe" `
        -OutFile "C:\Users\Public\Desktop\AnyDesk.exe"

}
catch {}

[Environment]::SetEnvironmentVariable(
    "TOOL",
    "C:\MZTOOL",
    "User"
)

[Environment]::SetEnvironmentVariable(
    "MZTOOL",
    "PowerShell irm https://raw.githubusercontent.com/mzti/mztool/main/mztool.ps1 | iex",
    "User"
)

Write-Host "FINALIZADO"