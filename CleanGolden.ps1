Write-Host ""
Write-Host "MZTI GOLDEN CLEANUP"
Write-Host ""

#
# Limpeza de Disco - Marca tudo
#

$VolumeCaches =
"Active Setup Temp Folders",
"BranchCache",
"Content Indexer Cleaner",
"D3D Shader Cache",
"Delivery Optimization Files",
"Diagnostic Data Viewer database files",
"Downloaded Program Files",
"Internet Cache Files",
"Language Pack",
"Old ChkDsk Files",
"Previous Installations",
"Recycle Bin",
"RetailDemo Offline Content",
"Service Pack Cleanup",
"Setup Log Files",
"System error memory dump files",
"System error minidump files",
"Temporary Files",
"Temporary Setup Files",
"Thumbnail Cache",
"Update Cleanup",
"User file versions",
"Windows Defender",
"Windows Error Reporting Files"

foreach ($Item in $VolumeCaches)
{
    $Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\$Item"

    if(Test-Path $Path)
    {
        New-ItemProperty `
        -Path $Path `
        -Name StateFlags0001 `
        -Value 2 `
        -PropertyType DWord `
        -Force | Out-Null
    }
}

Write-Host "Executando Limpeza de Disco..." -ForegroundColor Yellow

cleanmgr /sagerun:1

#
# TEMP DO USUARIO
#

Write-Host "Limpando TEMP..." -ForegroundColor Yellow

Remove-Item `
"$env:TEMP\*" `
-Recurse `
-Force `
-ErrorAction SilentlyContinue

#
# WINDOWS TEMP
#

Remove-Item `
"C:\Windows\Temp\*" `
-Recurse `
-Force `
-ErrorAction SilentlyContinue

#
# DELIVERY OPTIMIZATION
#

Remove-Item `
"C:\Windows\SoftwareDistribution\DeliveryOptimization\*" `
-Recurse `
-Force `
-ErrorAction SilentlyContinue

#
# CACHE DO EXPLORER
#

Remove-Item `
"$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache*" `
-Force `
-ErrorAction SilentlyContinue

#
# CESTA
#

Clear-RecycleBin `
-Force `
-ErrorAction SilentlyContinue

#
# COMPONENT STORE
#

Write-Host "Executando DISM..." -ForegroundColor Yellow

DISM /Online `
     /Cleanup-Image `
     /StartComponentCleanup `
     /ResetBase

#
# WINSXS
#

Dism.exe `
/online `
/Cleanup-Image `
/AnalyzeComponentStore

Write-Host ""
Write-Host "LIMPEZA FINALIZADA" -ForegroundColor Green
Write-Host ""
Write-Host "Executar agora:"
Write-Host ""
Write-Host "sysprep /generalize /oobe /shutdown"