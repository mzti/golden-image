# PostDeploy.ps1 - primeiro login do User, tarefa elevada
$ErrorActionPreference = 'Stop'
$stateDir = 'C:\ProgramData\MZTI'
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
$success = Join-Path $stateDir 'PostDeploy.success'
if (Test-Path $success) { exit 0 }
Start-Transcript -Path (Join-Path $stateDir 'PostDeploy.log') -Append | Out-Null
$completed = $false
try {
    Write-Host 'MZTI POST DEPLOY' -ForegroundColor Cyan
    # Preferencias do usuario. O layout de apps fixados deve ser preparado antes do Sysprep.
    $advanced = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    New-Item $advanced -Force | Out-Null
    Set-ItemProperty $advanced -Name TaskbarDa -Type DWord -Value 0
    Set-ItemProperty $advanced -Name ShowTaskViewButton -Type DWord -Value 0
    $widgets = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'
    New-Item $widgets -Force | Out-Null
    New-ItemProperty $widgets -Name AllowNewsAndInterests -Value 0 -PropertyType DWord -Force | Out-Null
    # Dispositivos Unknown nao sao necessariamente ocultos. Registrar para revisao, sem remocao cega.
    Get-PnpDevice | Where-Object { $_.Status -eq 'Unknown' } | Out-File (Join-Path $stateDir 'DevicesUnknown.txt')
    # Windows Update antes do Winget.
    if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
        Install-PackageProvider NuGet -Force -ErrorAction Stop | Out-Null
        Install-Module PSWindowsUpdate -Scope AllUsers -Force -ErrorAction Stop
    }
    Import-Module PSWindowsUpdate -ErrorAction Stop
    Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot -ErrorAction Stop
    function Test-Winget {
        $cmd = Get-Command winget.exe -ErrorAction SilentlyContinue
        if (-not $cmd) { return $false }
        try { & $cmd.Source --version | Out-Null; return ($LASTEXITCODE -eq 0) } catch { return $false }
    }
    if (-not (Test-Winget)) {
        try { Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop }
        catch { Write-Warning $_.Exception.Message }
    }
    if (-not (Test-Winget)) {
        Install-Module Microsoft.WinGet.Client -Repository PSGallery -Force -ErrorAction Stop
        Import-Module Microsoft.WinGet.Client -ErrorAction Stop
        Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
    }
    if (-not (Test-Winget)) { throw 'Winget indisponivel apos reparo.' }
    for ($i=1; $i -le 2; $i++) {
        winget upgrade --all --accept-source-agreements --accept-package-agreements --disable-interactivity
        if ($LASTEXITCODE -ne 0) { throw "Winget upgrade $i falhou: $LASTEXITCODE" }
    }
    $desktop = 'C:\Users\Public\Desktop'
    New-Item -ItemType Directory -Path $desktop -Force | Out-Null
    Invoke-WebRequest -Uri 'https://download.anydesk.com/AnyDesk-CM.exe' -OutFile (Join-Path $desktop 'AnyDesk.exe') -UseBasicParsing -ErrorAction Stop
    New-Item -ItemType File -Path $success -Force | Out-Null
    $completed = $true
    Write-Host 'POST DEPLOY FINALIZADO' -ForegroundColor Green
} catch {
    Write-Warning "PostDeploy falhou: $($_.Exception.Message)"
} finally {
    Stop-Transcript | Out-Null
}
if ($completed) {
    Unregister-ScheduledTask -TaskName 'MZTI-PostDeploy' -Confirm:$false -ErrorAction SilentlyContinue
    exit 0
}
exit 1
# Os arquivos e logs sao mantidos para diagnostico; limpeza apos validacao manual.
