# Pre-OOBE: personalizacoes, mantendo o metodo PINICONS
$ProgressPreference='SilentlyContinue'
Write-Host 'MZTI POST DEPLOY - PERSONALIZACOES'
try {Get-AppxPackage *WebExperience*|Remove-AppxPackage -ErrorAction SilentlyContinue}catch{}
& reg.exe add 'HKLM\SOFTWARE\Policies\Microsoft\Dsh' /v AllowNewsAndInterests /t REG_DWORD /d 0 /f|Out-Null
function PINICONS {
 $TASKBAR=Get-Content 'C:\Windows\OEM\TaskbarLayoutModification.xml' -Raw
 [System.IO.FileInfo]$PATH="$env:ProgramData\provisioning\taskbar_layout.xml"
 if(-not $PATH.Directory.Exists){$PATH.Directory.Create()|Out-Null}
 $TASKBAR|Out-File $PATH.FullName -Encoding utf8
 $settings=@(
  [PSCustomObject]@{Path='SOFTWARE\Policies\Microsoft\Windows\Explorer';Value=$PATH.FullName;Name='StartLayoutFile';Type=[Microsoft.Win32.RegistryValueKind]::ExpandString},
  [PSCustomObject]@{Path='SOFTWARE\Policies\Microsoft\Windows\Explorer';Value=1;Name='LockedStartLayout'}
 )|Group-Object Path
 foreach($setting in $settings){
  $registry=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($setting.Name,$true)
  if($null -eq $registry){$registry=[Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($setting.Name,$true)}
  foreach($entry in $setting.Group){if($entry.Type){$registry.SetValue($entry.Name,$entry.Value,$entry.Type)}else{$registry.SetValue($entry.Name,$entry.Value)}}
  $registry.Dispose()
 }
 $advanced='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
 $property=@{Start_SearchFiles=2;ServerAdminUI=0;Hidden=1;ShowCompColor=1;HideFileExt=1;DontPrettyPath=0;ShowInfoTip=1;HideIcons=0;MapNetDrvBtn=0;WebView=1;Filter=0;ShowSuperHidden=0;SeparateProcess=0;AutoCheckSelect=0;IconsOnly=0;ShowTypeOverlay=1;ShowStatusBar=1;ListviewAlphaSelect=1;ListviewShadow=1;TaskbarAnimations=1;TaskbarSizeMove=0;DisablePreviewDesktop=1;TaskbarSmallIcons=0;TaskbarAutoHideInTabletMode=0;ShellMigrationLevel=3;StartShownOnUpgrade=1;ReindexedProfile=1;StartMenuInit=13;OTPTBAttempted=1;WinXMigrationLevel=1;OTPTBImprSuccess=1;ShowCopilotButton=0;ShowTaskViewButton=0}
 foreach($name in $property.Keys){Set-ItemProperty -Path $advanced -Name $name -Value $property[$name] -Type DWord -ErrorAction SilentlyContinue}
 Set-ItemProperty -Path $advanced -Name TaskbarStateLastRun -Value 0x5eae966600000000 -Type QWord -ErrorAction SilentlyContinue
 if(-not (Test-Path 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer')){New-Item 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -Force -ErrorAction SilentlyContinue|Out-Null}
 Set-ItemProperty 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer' -Name DisableNotificationCenter -Type DWord -Value 1 -ErrorAction SilentlyContinue
 Set-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\PushNotifications' -Name ToastEnabled -Type DWord -Value 0 -ErrorAction SilentlyContinue
}
PINICONS
# Disable Spotlight desktop policy where supported. Use a static wallpaper in Audit Mode.
& reg.exe add 'HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent' /v DisableWindowsSpotlightFeatures /t REG_DWORD /d 1 /f|Out-Null
try {Invoke-WebRequest 'https://download.anydesk.com/AnyDesk-CM.exe' -OutFile 'C:\Users\Public\Desktop\AnyDesk.exe' -UseBasicParsing -ErrorAction Stop}catch{Write-Warning $_.Exception.Message}
Write-Host 'Personalizacoes finalizadas.'
