$ErrorActionPreference = "Stop"
# Enable TLSv1.2 for compatibility with older clients
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

Clear-Host

# Definicja zmiennych
$setupUrl = "https://github.com/jk-5/PS1Install/raw/refs/heads/main/Files/Setup_GitHub_Update_Monitor_by_J.K_26.12.13.0045.exe"
$setupInstaller = "$env:TEMP\GitHub_Update_Monitor_by_J.K.exe"

# Pobranie i uruchomienie instalatora
Invoke-WebRequest -Uri $setupUrl -OutFile $setupInstaller
Start-Process -FilePath $setupInstaller -Wait
Remove-Item -Path $setupInstaller -Force -ErrorAction SilentlyContinue

Clear-Host
Write-Host "Instalacja GitHub Update Monitor by J.K ukończona."