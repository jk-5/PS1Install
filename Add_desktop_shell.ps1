# Zarządzanie menu kontekstowym pulpitu i stylem menu kontekstowego Windows 11.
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
$entries  = 'Bluetooth', 'ControlPanel', 'Settings', 'taskmgr', 'WindowsSecurity', 'WindowsUpdate'
$clsidKey = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}'

function Read-Choice {
    param([string]$Prompt, [string[]]$Allowed)
    do {
        $answer = (Read-Host $Prompt).Trim().ToUpper()
    } until ($answer -in $Allowed)
    return $answer
}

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

function Add-DesktopEntries {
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
    # Nazwa zapisana kodami znaków, żeby wartość w rejestrze była poprawna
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
}

function Remove-DesktopEntries {
    $removed = 0
    foreach ($name in $entries) {
        $path = Join-Path $base $name
        if (Test-Path -LiteralPath $path) {
            Remove-Item -LiteralPath $path -Recurse -Force
            $removed++
        }
    }
    return $removed
}

# ============================================================
# Pytanie 1: wpisy w menu kontekstowym pulpitu
# ============================================================
Write-Host ''
Write-Host 'Wpisy w menu kontekstowym pulpitu' -ForegroundColor Cyan
Write-Host '(Bluetooth, Panel sterowania, Ustawienia, Menedżer zadań, Zabezpieczenia Windows, Windows Update)'
Write-Host '  1 - Dodaj wpisy do menu'
Write-Host '  2 - Usuń wpisy (przywróć oryginalne menu pulpitu)'
Write-Host '  3 - Nic nie zmieniaj'
$choice1 = Read-Choice 'Wybierz opcję (1/2/3)' '1', '2', '3'

switch ($choice1) {
    '1' {
        Add-DesktopEntries
        Write-Host 'Wpisy zostały dodane do menu kontekstowego pulpitu.' -ForegroundColor Green
    }
    '2' {
        $removed = Remove-DesktopEntries
        if ($removed -gt 0) {
            Write-Host "Usunięto wpisy z menu kontekstowego pulpitu ($removed)." -ForegroundColor Green
        } else {
            Write-Host 'Nie znaleziono wpisów do usunięcia - menu pulpitu jest już oryginalne.' -ForegroundColor Yellow
        }
    }
    '3' {
        Write-Host 'Wpisy w menu pulpitu pozostawione bez zmian.'
    }
}

# ============================================================
# Pytanie 2: styl menu kontekstowego Windows 11
# ============================================================
$changed = $false

Write-Host ''
Write-Host 'Styl menu kontekstowego Windows 11' -ForegroundColor Cyan
Write-Host '  1 - Ustaw klasyczne menu kontekstowe (jak w Windows 10)'
Write-Host '  2 - Przywróć nowe menu kontekstowe Windows 11'
Write-Host '  3 - Nic nie zmieniaj'
$choice2 = Read-Choice 'Wybierz opcję (1/2/3)' '1', '2', '3'

switch ($choice2) {
    '1' {
        New-Item -Path "$clsidKey\InprocServer32" -Force | Out-Null
        Set-ItemProperty -LiteralPath "$clsidKey\InprocServer32" -Name '(default)' -Value ''
        Write-Host 'Ustawiono klasyczne menu kontekstowe.' -ForegroundColor Green
        $changed = $true
    }
    '2' {
        if (Test-Path -LiteralPath $clsidKey) {
            Remove-Item -LiteralPath $clsidKey -Recurse -Force
            Write-Host 'Przywrócono nowe menu kontekstowe Windows 11.' -ForegroundColor Green
            $changed = $true
        } else {
            Write-Host 'Nowe menu kontekstowe Windows 11 jest już ustawione - nic do zmiany.' -ForegroundColor Yellow
        }
    }
    '3' {
        Write-Host 'Styl menu kontekstowego pozostawiony bez zmian.'
    }
}

# ============================================================
# Restart Eksploratora (potrzebny tylko po zmianie stylu menu)
# ============================================================
if ($changed) {
    Write-Host ''
    Write-Host 'Aby zmiana stylu menu zaczęła działać, konieczny jest restart Eksploratora Windows (explorer.exe).' -ForegroundColor Yellow
    $answer = Read-Choice 'Czy zrestartować Eksploratora teraz? (T/N)' 'T', 'N'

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

Write-Host ''
Write-Host 'Gotowe.' -ForegroundColor Green
