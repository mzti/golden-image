# Golden preparation - run elevated in Audit Mode
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$repo='https://raw.githubusercontent.com/mzti/golden-image/main'
$admin=[Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Execute elevado no Audit Mode.' }
$items=@(
 @{Name='unattend.xml';Dest='C:\Windows\System32\Sysprep\unattend.xml'},
 @{Name='CleanGolden.ps1';Dest='C:\Scripts\CleanGolden.ps1'},
 @{Name='PostDeploy.ps1';Dest='C:\Scripts\PostDeploy.ps1'},
 @{Name='TaskbarLayoutModification.xml';Dest='C:\Windows\OEM\TaskbarLayoutModification.xml'}
)
foreach($item in $items){
 New-Item -ItemType Directory -Path (Split-Path $item.Dest -Parent) -Force | Out-Null
 $tmp=$item.Dest+'.download'
 try {
  Invoke-WebRequest -Uri "$repo/$($item.Name)" -OutFile $tmp -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop
  if((Get-Item $tmp).Length -eq 0){throw "Download vazio: $($item.Name)"}
  Move-Item -LiteralPath $tmp -Destination $item.Dest -Force
 } finally {Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}
 Write-Host "[OK] $($item.Name)"
}
foreach($name in @('CleanGolden.ps1','PostDeploy.ps1')){
 $tokens=$null;$errors=$null
 [System.Management.Automation.Language.Parser]::ParseFile("C:\Scripts\$name",[ref]$tokens,[ref]$errors)|Out-Null
 if($errors.Count){throw "Sintaxe invalida em ${name}: $($errors[0])"}
}
[xml](Get-Content 'C:\Windows\System32\Sysprep\unattend.xml' -Raw)|Out-Null
[xml](Get-Content 'C:\Windows\OEM\TaskbarLayoutModification.xml' -Raw)|Out-Null
# Stage taskbar layout before generalization.
New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer' -Name LayoutXMLPath -Value 'C:\Windows\OEM\TaskbarLayoutModification.xml' -PropertyType String -Force | Out-Null
# Apply the user's visual settings to the Audit Mode profile for CopyProfile.
$adv='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
New-Item -Path $adv -Force | Out-Null
New-ItemProperty -Path $adv -Name TaskbarDa -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $adv -Name ShowTaskViewButton -Value 0 -PropertyType DWord -Force | Out-Null
$cdm='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
New-Item -Path $cdm -Force | Out-Null
foreach($n in @('RotatingLockScreenEnabled','RotatingLockScreenOverlayEnabled','SubscribedContent-338387Enabled')){
 New-ItemProperty -Path $cdm -Name $n -Value 0 -PropertyType DWord -Force | Out-Null
}
# Machine-wide widgets policy, if supported by this edition/build.
New-Item -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' -Force | Out-Null
New-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' -Name AllowNewsAndInterests -Value 0 -PropertyType DWord -Force | Out-Null
# AnyDesk is prepared now, not at first logon.
$desk='C:\Users\Public\Desktop'
New-Item -ItemType Directory -Path $desk -Force | Out-Null
Invoke-WebRequest -Uri 'https://download.anydesk.com/AnyDesk-CM.exe' -OutFile (Join-Path $desk 'AnyDesk.exe') -UseBasicParsing -ErrorAction Stop
& "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File 'C:\Scripts\CleanGolden.ps1'
if($LASTEXITCODE -ne 0){throw "CleanGolden falhou: $LASTEXITCODE"}
Write-Host 'Golden preparada. Execute Sysprep somente apos validar o layout e os aplicativos.' -ForegroundColor Green
