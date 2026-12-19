Set-ExecutionPolicy Bypass -Scope Process -Force

$LogDir = "C:\ProgramData\MZTI"

New-Item -ItemType Directory -Path $LogDir -Force | Out-Null

Start-Transcript `
    -Path "$LogDir\PostDeploy.log" `
    -Append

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

function PINICONS {

    #Fixa os ícones dos softwares Google Chrome, Acrobat Reader, Microsoft Word e do Windows Explorer na barra de tarefas e remove os demais ícones.
    $TASKBAR =
    @"
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification" xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout" xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout" xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout" Version="1">
  <CustomTaskbarLayoutCollection PinListPlacement="Replace">
    <defaultlayout:TaskbarLayout>
      <taskbar:TaskbarPinList>
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" />
        <taskbar:DesktopApp DesktopApplicationID="Chrome" />
        <taskbar:DesktopApp DesktopApplicationID="{6D809377-6AF0-444B-8957-A3773F02200E}\Adobe\Acrobat DC\Acrobat\Acrobat.exe" />
        <taskbar:DesktopApp DesktopApplicationLinkPath="%ALLUSERSPROFILE%\Microsoft\Windows\Start Menu\Programs\Adobe Acrobat.lnk" />
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Office.WINWORD.EXE.15" />
        <taskbar:DesktopApp DesktopApplicationID="C:\ProgramData\Microsoft\Windows\Start Menu\Programs\WINWORD.lnk" />
        <taskbar:DesktopApp DesktopApplicationID="{7C5A40EF-A0FB-4BFC-874A-C0F2E0B9FA8E}\Microsoft Office\Office12\WINWORD.exe" />
      </taskbar:TaskbarPinList>
    </defaultlayout:TaskbarLayout>
  </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
"@

    # Define o caminho do arquivo de layout
    [System.IO.FileInfo]$PATH = "$($env:ProgramData)\provisioning\taskbar_layout.xml"
    if (-not $PATH.Directory.Exists) {
        $PATH.Directory.Create()
    }

    # Cria o arquivo XML com o layout da taskbar
    $TASKBAR | Out-File $PATH.FullName -Encoding utf8

    # Define as configurações do registro utilizando o caminho correto ($PATH.FullName)
    $settings = @(
        [PSCustomObject]@{
            Path  = "SOFTWARE\Policies\Microsoft\Windows\Explorer"
            Value = $PATH.FullName
            Name  = "StartLayoutFile"
            Type  = [Microsoft.Win32.RegistryValueKind]::ExpandString
        },
        [PSCustomObject]@{
            Path  = "SOFTWARE\Policies\Microsoft\Windows\Explorer"
            Value = 1
            Name  = "LockedStartLayout"
        }
    ) | Group-Object Path

    foreach ($setting in $settings) {
        # Abre ou cria a chave no registro
        $registry = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($setting.Name, $true)
        if ($null -eq $registry) {
            $registry = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($setting.Name, $true)
        }
        # Define as propriedades para essa chave
        $setting.Group | ForEach-Object {
            if (-not $_.Type) {
                $registry.SetValue($_.Name, $_.Value)
            }
            else {
                $registry.SetValue($_.Name, $_.Value, $_.Type)
            }
        }
        $registry.Dispose()
    }

    Write-Host "Layout da taskbar e configurações foram aplicadas com sucesso!"


    #Remove o ícone do Microsoft CoPilot da barra de tarefas.
    $settings = [PSCustomObject]@{
        Path  = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
        Value = 0
        Name  = 'ShowCopilotButton'
    } | Group-Object Path

    foreach ($setting in $settings) {
        $registry = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($setting.Name, $true)
        if ($null -eq $registry) {
            $registry = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($setting.Name, $true)
        }
        $setting.Group | ForEach-Object {
            if (!$_.Type) {
                $registry.SetValue($_.name, $_.value)
            }
            else {
                $registry.SetValue($_.name, $_.value, $_.type)
            }
        }
        $registry.Dispose()
    }

    function TRAYICONS {

        #Define e personaliza as configurações dos ícones da barra de tarefas.
        $property = @{
            "Start_SearchFiles"           = 2
            "ServerAdminUI"               = 0
            "Hidden"                      = 1
            "ShowCompColor"               = 1
            "HideFileExt"                 = 1
            "DontPrettyPath"              = 0
            "ShowInfoTip"                 = 1
            "HideIcons"                   = 0
            "MapNetDrvBtn"                = 0
            "WebView"                     = 1
            "Filter"                      = 0
            "ShowSuperHidden"             = 0
            "SeparateProcess"             = 0
            "AutoCheckSelect"             = 0
            "IconsOnly"                   = 0
            "ShowTypeOverlay"             = 1
            "ShowStatusBar"               = 1
            "ListviewAlphaSelect"         = 1
            "ListviewShadow"              = 1
            "TaskbarAnimations"           = 1
            "TaskbarSizeMove"             = 0
            "DisablePreviewDesktop"       = 1
            "TaskbarSmallIcons"           = 0
            "TaskbarAutoHideInTabletMode" = 0
            "ShellMigrationLevel"         = 3
            "StartShownOnUpgrade"         = 1
            "ReindexedProfile"            = 1
            "StartMenuInit"               = 13
            "OTPTBAttempted"              = 1
            "WinXMigrationLevel"          = 1
            "OTPTBImprSuccess"            = 1
            "ShowCopilotButton"           = 0
            "ShowTaskViewButton"          = 0
        }

        foreach ($name in $property.Keys) {
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name $name -Value $property[$name] -Type DWord
        }

        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarStateLastRun" -Value 0x5eae966600000000 -Type QWord

    }
    
    TRAYICONS

    #Desabilita as notificações da central de ações.    
    If (!(Test-Path 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -ErrorAction SilentlyContinue)) {
        New-Item -Path 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -ErrorAction SilentlyContinue
    }
    Set-ItemProperty -Path 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -Name 'DisableNotificationCenter' -Type DWord -Value 1
    Set-ItemProperty -Path 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\PushNotifications' -Name 'ToastEnabled' -Type DWord -Value 0
  

          
}

PINICONS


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
# WINGET - VERIFICAR, REPARAR E ATUALIZAR
# Executar no primeiro login do User, com elevacao.
#

Write-Host "MZTI WINGET UPDATE" -ForegroundColor Cyan

function Test-Winget {

    $Command = Get-Command winget.exe -ErrorAction SilentlyContinue

    if (-not $Command) {
        return $false
    }

    try {
        & $Command.Source --version | Out-Null
        return ($LASTEXITCODE -eq 0)
    }
    catch {
        return $false
    }
}

#
# VERIFICAR
#

if (-not (Test-Winget)) {

    Write-Host "Winget indisponivel. Iniciando reparo..." -ForegroundColor Yellow

    #
    # PRIMEIRA TENTATIVA - REGISTRAR APP INSTALLER
    #

    try {

        Add-AppxPackage `
            -RegisterByFamilyName `
            -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe `
            -ErrorAction Stop

    }
    catch {
        Write-Warning $_.Exception.Message
    }

    Start-Sleep -Seconds 5

    #
    # SEGUNDA TENTATIVA - REPARO OFICIAL
    #

    if (-not (Test-Winget)) {

        Write-Host "Executando reparo completo..." -ForegroundColor Yellow

        try {

            Install-PackageProvider `
                -Name NuGet `
                -Force `
                -ErrorAction Stop | Out-Null

            Install-Module `
                -Name Microsoft.WinGet.Client `
                -Repository PSGallery `
                -Force `
                -ErrorAction Stop

            Import-Module Microsoft.WinGet.Client -ErrorAction Stop

            Repair-WinGetPackageManager `
                -Force `
                -Latest `
                -ErrorAction Stop

        }
        catch {
            Write-Warning "Falha no reparo: $($_.Exception.Message)"
        }
    }
}

#
# VALIDACAO FINAL
#

if (-not (Test-Winget)) {
    throw "Winget continua indisponivel apos o reparo."
}

Write-Host "[OK] Winget funcionando." -ForegroundColor Green

#
# ATUALIZACAO DOS APLICATIVOS
#

for ($i = 1; $i -le 2; $i++) {

    Write-Host "Winget Upgrade All - Execucao $i/2" -ForegroundColor Cyan

    winget upgrade --all `
        --accept-source-agreements `
        --accept-package-agreements `
        --disable-interactivity

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Winget retornou codigo $LASTEXITCODE na execucao $i."
    }
}

Write-Host "Processamento do Winget finalizado." -ForegroundColor Green

catch {}

Write-Host ""
Write-Host "MZTI POST DEPLOY FINALIZADO" -ForegroundColor Green

Stop-Transcript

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
        "C:\Windows\Setup\Scripts" `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue

}
catch {}

try {

    Remove-Item `
        "C:\Windows.old" `
        -Recurse `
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

Write-Host "FINALIZADO"