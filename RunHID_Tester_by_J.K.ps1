$ErrorActionPreference = "Stop"
# Enable TLSv1.2 for compatibility with older clients
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

Clear-Host

# Definicja zmiennych
$appUrl = "https://github.com/jk-5/PS1Install/raw/refs/heads/main/Files/HID_Tester_by_J.K_26.12.29.0140.exe"
$appFile = "$env:TEMP\HID_Tester_by_J.K.exe"

# Pobranie i uruchomienie programu
Invoke-WebRequest -Uri $appUrl -OutFile $appFile
Start-Process -FilePath $appFile

Clear-Host