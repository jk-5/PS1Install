# Dodaje pozycje do menu kontekstowego pulpitu (odpowiednik pliku .reg).
# HKEY_CLASSES_ROOT dla nowych kluczy systemowych = HKLM\SOFTWARE\Classes

# Enable TLSv1.2 for compatibility with older clients
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Sprawdzenie uprawnień administratora (działa też przy uruchamianiu przez irm | iex,
# gdzie dyrektywa #Requires jest ignorowana)
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Ten skrypt wymaga uprawnień administratora. Uruchom PowerShell jako administrator i spróbuj ponownie.' -ForegroundColor Red
    return
}

$ErrorActionPreference = 'Stop'
$base     = 'HKLM:\SOFTWARE\Classes\DesktopBackground\Shell'
$delegate = '{556FF0D6-A1EE-49E5-9FA4-90AE116AD744}'

function Set-RegValue {
    param(
        [string]$Key,
        [string]$Name,            # '(default)' = wartość domyślna (@)
        [string]$Value,
        [string]$Type = 'String'  # String = REG_SZ, ExpandString = REG_EXPAND_SZ
    )
    $path = Join-Path $base $Key
    if (-not (Test-Path -LiteralPath $path)) {
        New-Item -Path $path -Force | Out-Null
    }
    New-ItemProperty -LiteralPath $path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

# --- Bluetooth ---
Set-RegValue 'Bluetooth' 'Icon'        'bthudtask.exe'
Set-RegValue 'Bluetooth' 'Position'    'Bottom'
Set-RegValue 'Bluetooth' 'SettingsURI' 'ms-settings:bluetooth'
Set-RegValue 'Bluetooth\command' 'DelegateExecute' $delegate

# --- Panel sterowania ---
Set-RegValue 'ControlPanel' 'MUIVerb'  '@shell32.dll,-4161'
Set-RegValue 'ControlPanel' 'Icon'     'imageres.dll,-27'
Set-RegValue 'ControlPanel' 'Position' 'Bottom'
Set-RegValue 'ControlPanel\command' '(default)' 'explorer.exe shell:::{21EC2020-3AEA-1069-A2DD-08002B30309D}'

# --- Ustawienia ---
Set-RegValue 'Settings' 'MUIVerb'     'Ustawienia'
Set-RegValue 'Settings' 'Icon'        'SystemSettingsBroker.exe'
Set-RegValue 'Settings' 'Position'    'Bottom'
Set-RegValue 'Settings' 'SettingsURI' 'ms-settings:'
Set-RegValue 'Settings\command' 'DelegateExecute' $delegate

# --- Menedżer zadań ---
# "Menedżer zadań" zapisane kodami znaków, żeby wartość w rejestrze była poprawna
# niezależnie od kodowania, w jakim PowerShell odczyta plik
Set-RegValue 'taskmgr' 'MUIVerb'  "Mened$([char]0x017C)er zada$([char]0x0144)"
Set-RegValue 'taskmgr' 'Icon'     '%SystemRoot%\System32\taskmgr.exe' 'ExpandString'
Set-RegValue 'taskmgr' 'Position' 'Bottom'
Set-RegValue 'taskmgr\Command' '(default)' 'taskmgr.exe'

# --- Zabezpieczenia Windows ---
Set-RegValue 'WindowsSecurity' 'MUIVerb'  'Zabezpieczenia Windows'
Set-RegValue 'WindowsSecurity' 'Icon'     '%ProgramFiles%\\Windows Defender\\EppManifest.dll,-101' 'ExpandString'
Set-RegValue 'WindowsSecurity' 'Position' 'Bottom'
Set-RegValue 'WindowsSecurity\command' '(default)' 'explorer.exe windowsdefender:'

# --- Windows Update ---
Set-RegValue 'WindowsUpdate' 'Icon'        '%SystemRoot%\\System32\\shell32.dll,-47'
Set-RegValue 'WindowsUpdate' 'Position'    'Bottom'
Set-RegValue 'WindowsUpdate' 'SettingsURI' 'ms-settings:windowsupdate'
Set-RegValue 'WindowsUpdate' 'MUIVerb'     'Windows Update'
Set-RegValue 'WindowsUpdate\command' 'DelegateExecute' $delegate

Write-Host 'Gotowe - wpisy dodane do rejestru.' -ForegroundColor Green

# ============================================================
# Menu kontekstowe Windows 11: klasyczne / domyślne
# ============================================================
$clsidKey = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}'
$changed  = $false

Write-Host ''
Write-Host 'Menu kontekstowe Windows 11:' -ForegroundColor Cyan
Write-Host '  1 - Ustaw klasyczne menu kontekstowe (jak w Windows 10)'
Write-Host '  2 - Przywróć domyślne menu kontekstowe Windows 11'
Write-Host '  3 - Nie zmieniaj'

do {
    $choice = (Read-Host 'Wybierz opcję (1/2/3)').Trim()
} until ($choice -in '1', '2', '3')

switch ($choice) {
    '1' {
        New-Item -Path "$clsidKey\InprocServer32" -Force | Out-Null
        Set-ItemProperty -LiteralPath "$clsidKey\InprocServer32" -Name '(default)' -Value ''
        Write-Host 'Ustawiono klasyczne menu kontekstowe.' -ForegroundColor Green
        $changed = $true
    }
    '2' {
        if (Test-Path -LiteralPath $clsidKey) {
            Remove-Item -LiteralPath $clsidKey -Recurse -Force
            Write-Host 'Przywrócono domyślne menu kontekstowe Windows 11.' -ForegroundColor Green
            $changed = $true
        } else {
            Write-Host 'Domyślne menu kontekstowe jest już ustawione - nic do zmiany.' -ForegroundColor Yellow
        }
    }
    '3' {
        Write-Host 'Menu kontekstowe pozostawione bez zmian.'
    }
}

# ============================================================
# Restart Eksploratora
# ============================================================
if ($changed) {
    Write-Host ''
    Write-Host 'Aby zmiana zaczęła działać, konieczny jest restart Eksploratora Windows (explorer.exe).' -ForegroundColor Yellow
    do {
        $answer = (Read-Host 'Czy zrestartować Eksploratora teraz? (T/N)').Trim().ToUpper()
    } until ($answer -in 'T', 'N')

    if ($answer -eq 'T') {
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
        if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
            Start-Process explorer.exe
        }
        Write-Host 'Eksplorator został zrestartowany.' -ForegroundColor Green
    } else {
        Write-Host 'Pamiętaj, aby zrestartować Eksploratora lub wylogować się, żeby zobaczyć zmiany.'
    }
}
