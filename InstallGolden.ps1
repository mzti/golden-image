# MZTI Installer - Audit Mode
$ErrorActionPreference='Stop';$ProgressPreference='SilentlyContinue'
$repo='https://raw.githubusercontent.com/mzti/golden-image/main'
$items=@(
 @('unattend.xml','C:\Windows\System32\Sysprep\unattend.xml'),
 @('SetupComplete.cmd','C:\Windows\Setup\Scripts\SetupComplete.cmd'),
 @('CleanGolden.ps1','C:\Scripts\CleanGolden.ps1'),
 @('PostDeploy.ps1','C:\Scripts\PostDeploy.ps1'),
 @('UpdateGolden.ps1','C:\Scripts\UpdateGolden.ps1'),
 @('TaskbarLayoutModification.xml','C:\Windows\OEM\TaskbarLayoutModification.xml')
)
foreach($item in $items){
 $dest=$item[1];New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force|Out-Null
 $tmp=$dest+'.download'
 try {
  Invoke-WebRequest -Uri "$repo/$($item[0])" -OutFile $tmp -UseBasicParsing -ErrorAction Stop
  if((Get-Item $tmp).Length -le 0){throw "Arquivo vazio: $($item[0])"}
  Move-Item -LiteralPath $tmp -Destination $dest -Force
 } finally {Remove-Item $tmp -Force -ErrorAction SilentlyContinue}
 Write-Host "[OK] $dest" -ForegroundColor Green
}
foreach($name in @('CleanGolden.ps1','PostDeploy.ps1','UpdateGolden.ps1')){
 $t=$null;$e=$null
 [System.Management.Automation.Language.Parser]::ParseFile("C:\Scripts\$name",[ref]$t,[ref]$e)|Out-Null
 if($e.Count){throw "Sintaxe em ${name}: $($e[0])"}
}
[xml](Get-Content 'C:\Windows\System32\Sysprep\unattend.xml' -Raw)|Out-Null
[xml](Get-Content 'C:\Windows\OEM\TaskbarLayoutModification.xml' -Raw)|Out-Null
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Scripts\CleanGolden.ps1'
if($LASTEXITCODE -ne 0){throw 'CleanGolden falhou'}
Write-Host 'Preparado. Confirme a Golden antes do Sysprep.' -ForegroundColor Green
