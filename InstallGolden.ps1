# InstallGolden.ps1 - executar no Audit Mode como administrador
$ErrorActionPreference = 'Stop'
$Repo = 'https://raw.githubusercontent.com/mzti/golden-image/main'
$Files = @(
    @{ Name='unattend.xml'; Destination='C:\Windows\System32\Sysprep\unattend.xml' },
    @{ Name='CleanGolden.ps1'; Destination='C:\Scripts\CleanGolden.ps1' },
    @{ Name='PostDeploy.ps1'; Destination='C:\Scripts\PostDeploy.ps1' },
    @{ Name='StartPostDeploy.ps1'; Destination='C:\Scripts\StartPostDeploy.ps1' }
)
$admin = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Execute como administrador.' }
if (-not (Test-Path 'C:\Windows\System32\Sysprep')) { throw 'Sysprep nao encontrado.' }
New-Item -ItemType Directory -Path 'C:\Scripts' -Force | Out-Null
foreach ($entry in $Files) {
    $url = "$Repo/$($entry.Name)"
    $temp = "$($entry.Destination).download"
    try {
        $head = Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing -ErrorAction Stop
        if ($head.StatusCode -ne 200) { throw "HTTP $($head.StatusCode): $url" }
        Invoke-WebRequest -Uri $url -OutFile $temp -UseBasicParsing -ErrorAction Stop
        if ((Get-Item $temp).Length -eq 0) { throw "Arquivo vazio: $url" }
        Move-Item -LiteralPath $temp -Destination $entry.Destination -Force
        Write-Host "[OK] $($entry.Name)" -ForegroundColor Green
    } finally { Remove-Item $temp -Force -ErrorAction SilentlyContinue }
}
foreach ($name in @('CleanGolden.ps1','PostDeploy.ps1','StartPostDeploy.ps1')) {
    $tokens=$null; $errors=$null
    [System.Management.Automation.Language.Parser]::ParseFile("C:\Scripts\$name",[ref]$tokens,[ref]$errors) | Out-Null
    if ($errors.Count -gt 0) { throw "Erro de sintaxe em $name : $($errors[0])" }
}
[xml]$xml = Get-Content 'C:\Windows\System32\Sysprep\unattend.xml' -Raw
& "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File 'C:\Scripts\CleanGolden.ps1'
if ($LASTEXITCODE -ne 0) { throw "CleanGolden falhou com codigo $LASTEXITCODE" }
Write-Host 'Arquivos preparados. Valide a VM e execute sysprep /generalize /oobe /shutdown.' -ForegroundColor Green
