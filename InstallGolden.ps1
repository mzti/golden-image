#
# Executa CleanGolden automaticamente
#

Write-Host ""
Write-Host "Executando CleanGolden..." -ForegroundColor Yellow
Write-Host ""

powershell.exe `
    -ExecutionPolicy Bypass `
    -File "C:\Scripts\CleanGolden.ps1"

Write-Host ""
Write-Host "Golden pronta para captura." -ForegroundColor Green
Write-Host ""

Write-Host "Comando final:" -ForegroundColor Yellow
Write-Host ""

Write-Host "sysprep /generalize /oobe /shutdown"

Write-Host ""