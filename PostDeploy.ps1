Set-ExecutionPolicy Bypass -Scope Process -Force

Write-Host "MZTI POST DEPLOY"

#
# CRIAÇÃO DO USUÁRIO
#

Write-Host "Criando usuario User..."

try {

    if (-not (Get-LocalUser -Name "User" -ErrorAction SilentlyContinue)) {

        $Password = ConvertTo-SecureString `
            "" `
            -AsPlainText `
            -Force

        New-LocalUser `
            -Name "User" `
            -Password $Password `
            -PasswordNeverExpires

    }

    $AdminGroup = Get-LocalGroup |
    Where-Object SID -Match "S-1-5-32-544"

    Add-LocalGroupMember `
        -Group $AdminGroup.Name `
        -Member "User"

}
catch {

    Write-Host $_.Exception.Message

}

Write-Host "Adicionando User ao grupo Administradores..."

try {

    $AdminGroup = Get-LocalGroup |
    Where-Object SID -Match "S-1-5-32-544"

    Add-LocalGroupMember `
        -Group $AdminGroup.Name `
        -Member "User"

}
catch {

    Write-Host $_.Exception.Message

}

#
# VARIÁVEIS DO MZTOOL
#

try {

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

}
catch {}

#
# REPARA / REINSTALA WINGET
#

try {

    Start-BitsTransfer `
        -Source "https://cdn.winget.microsoft.com/cache/source.msix" `
        -Destination "$env:TEMP\source.msix" `
        -ErrorAction SilentlyContinue

    Add-AppxPackage `
        -Path "$env:TEMP\source.msix" `
        -ErrorAction SilentlyContinue

    Start-BitsTransfer `
        -Source "https://github.com/microsoft/winget-cli/releases/latest/download/Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle" `
        -Destination "$env:TEMP\AppInstaller.msixbundle" `
        -ErrorAction SilentlyContinue

    Add-AppxPackage `
        -Path "$env:TEMP\AppInstaller.msixbundle" `
        -ErrorAction SilentlyContinue

}
catch {}

#
# PSWINDOWSUPDATE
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
# REMOVE GHOST DRIVERS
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
# WINDOWS UPDATE
#

try {

    Install-WindowsUpdate `
        -MicrosoftUpdate `
        -AcceptAll `
        -IgnoreReboot

}
catch {}

#
# WINGET UPGRADE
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
# ANYDESK
#

try {

    Invoke-WebRequest `
        -Uri "https://download.anydesk.com/AnyDesk-CM.exe" `
        -OutFile "C:\Users\Public\Desktop\AnyDesk.exe"

}
catch {}

#
# REINSTALA POWERSHELL 7
#

try {

    winget install Microsoft.PowerShell `
        --accept-package-agreements `
        --accept-source-agreements

}
catch {}

#
# REPARA WINGET
#

try {

    Start-BitsTransfer `
        -Source "https://cdn.winget.microsoft.com/cache/source.msix" `
        -Destination "$env:TEMP\source.msix" `
        -ErrorAction SilentlyContinue

    Add-AppPackage `
        -Path "$env:TEMP\source.msix" `
        -ErrorAction SilentlyContinue

}
catch {}

#
# LIMPEZA FINAL
#

try {

    Remove-Item `
        "C:\Scripts\PostDeploy.ps1" `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Scripts\CleanGolden.ps1" `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Windows\Setup\Scripts\SetupComplete.cmd" `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Windows\System32\Sysprep\unattend.xml" `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Scripts" `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Windows\Setup\Scripts" `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

Write-Host "FINALIZADO"