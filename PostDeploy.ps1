Set-ExecutionPolicy Bypass -Scope Process -Force

Write-Host "MZTI POST DEPLOY"

#
# REMOVER WIDGETS
#

try {

    Get-AppxPackage *WebExperience* |
    Remove-AppxPackage `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    reg add `
        "HKLM\SOFTWARE\Policies\Microsoft\Dsh" `
        /v AllowNewsAndInterests `
        /t REG_DWORD `
        /d 0 `
        /f

}
catch {}

#
# TASKBAR
#

$TaskbarLayout = @'
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate
xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification"
xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout"
xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout"
Version="1">

<CustomTaskbarLayoutCollection PinListPlacement="Replace">

<defaultlayout:TaskbarLayout>

<taskbar:TaskbarPinList>

<taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer"/>

<taskbar:DesktopApp DesktopApplicationID="Chrome"/>

<taskbar:DesktopApp DesktopApplicationLinkPath="%ProgramData%\Microsoft\Windows\Start Menu\Programs\Adobe Acrobat.lnk"/>

<taskbar:DesktopApp DesktopApplicationLinkPath="%ProgramData%\Microsoft\Windows\Start Menu\Programs\Word.lnk"/>

</taskbar:TaskbarPinList>

</defaultlayout:TaskbarLayout>

</CustomTaskbarLayoutCollection>

</LayoutModificationTemplate>
'@

New-Item `
    -ItemType Directory `
    -Path "C:\Scripts" `
    -Force | Out-Null

$TaskbarLayout |
Set-Content `
    "C:\Scripts\TaskbarLayout.xml"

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