# InstallGolden.ps1 - Windows PowerShell 5.1, Audit Mode, elevado
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$repo='https://raw.githubusercontent.com/mzti/golden-image/main'
$admin=[Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Execute como administrador.' }
$files=@(
 @{Name='unattend.xml';Dest='C:\Windows\System32\Sysprep\unattend.xml'},
 @{Name='CleanGolden.ps1';Dest='C:\Scripts\CleanGolden.ps1'},
 @{Name='PostDeploy.ps1';Dest='C:\Scripts\PostDeploy.ps1'},
 @{Name='StartPostDeploy.ps1';Dest='C:\Scripts\StartPostDeploy.ps1'},
 @{Name='TaskbarLayoutModification.xml';Dest='C:\Windows\OEM\TaskbarLayoutModification.xml'}
)
foreach ($file in $files) {
 $parent=Split-Path $file.Dest -Parent
 New-Item -ItemType Directory -Path $parent -Force | Out-Null
 $temp="$($file.Dest).download"
 try {
  Invoke-WebRequest -Uri "$repo/$($file.Name)" -OutFile $temp -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop
  if ((Get-Item $temp).Length -eq 0) { throw "Download vazio: $($file.Name)" }
  Move-Item $temp $file.Dest -Force
  Write-Host "[OK] $($file.Name)" -ForegroundColor Green
 } finally { Remove-Item $temp -Force -ErrorAction SilentlyContinue }
}
foreach ($name in @('CleanGolden.ps1','PostDeploy.ps1','StartPostDeploy.ps1')) {
 $tokens=$null;$errors=$null
 [System.Management.Automation.Language.Parser]::ParseFile("C:\Scripts\$name",[ref]$tokens,[ref]$errors) | Out-Null
 if ($errors.Count) { throw "Sintaxe invalida em $name : $($errors[0])" }
}
[xml]$answer=Get-Content 'C:\Windows\System32\Sysprep\unattend.xml' -Raw
[xml]$taskbar=Get-Content 'C:\Windows\OEM\TaskbarLayoutModification.xml' -Raw
$acrobat='C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Adobe Acrobat.lnk'
if (-not (Test-Path $acrobat)) { throw "Atalho Adobe nao encontrado: $acrobat" }
# Aplicar layout na imagem ANTES do Sysprep. Nao usar LockedStartLayout.
$explorer='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer'
New-ItemProperty -Path $explorer -Name LayoutXMLPath -Value 'C:\Windows\OEM\TaskbarLayoutModification.xml' -PropertyType String -Force | Out-Null
& "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File 'C:\Scripts\CleanGolden.ps1'
if ($LASTEXITCODE -ne 0) { throw "CleanGolden falhou: $LASTEXITCODE" }
Write-Host 'Golden preparada. Teste CopyProfile e taskbar em VM antes de capturar.' -ForegroundColor Green
