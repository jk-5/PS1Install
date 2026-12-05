$ErrorActionPreference = "Stop"
# Enable TLSv1.2 for compatibility with older clients
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

Clear-Host

# Definicja zmiennych
$officeUrl = "https://raw.githubusercontent.com/jk-5/PS1Install/main/Files/Office_install/setup.exe"
$configurationUrl = "https://raw.githubusercontent.com/jk-5/PS1Install/main/Files/Office_install/Configuration.xml"
$installDir = "C:\Program Files\Microsoft Office"
$app = "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE"

# Pobieranie instalatora pakietu Microsoft Office
Write-Host "Pobieranie instalatora"
$officeInstaller = "$env:TEMP\office_setup.exe"
Invoke-WebRequest -Uri $officeUrl -OutFile $officeInstaller

# Pobieranie pliku konfiguracyjnego
Write-Host "Pobieranie pliku konfiguracyjnego"
$configurationInstaller = "$env:TEMP\Configuration.xml"
Invoke-WebRequest -Uri $configurationUrl -OutFile $configurationInstaller

# Instalacja
Write-Host "Instalacja pakietu Microsoft Office Home 2024 PL Retail x64"
Start-Process -FilePath $officeInstaller -ArgumentList "/configure `"$env:TEMP\Configuration.xml`"" -Wait

Remove-Item -Path $officeInstaller
Remove-Item -Path $configurationInstaller

# Uruchomienie Word
Clear-Host
Write-Host "Instalacja pakietu Microsoft Office Home 2024 PL Retail x64 ukończona."
Start-Process -FilePath $app
