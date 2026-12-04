$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Flaga: efekt startowy (matrix + "zrzucenie" menu) pokazujemy tylko raz,
# przy pierwszym wejściu do głównego menu w tym uruchomieniu programu.
$script:MainMenuIntroShown = $false

#region Efekty wizualne

function Show-MatrixRain {
    param(
        [int]$DurationMs = 1800,
        [int]$FrameDelayMs = 40
    )

    try {
        $width  = [Math]::Max(20, $Host.UI.RawUI.WindowSize.Width - 1)
        $height = [Math]::Max(10, $Host.UI.RawUI.WindowSize.Height - 1)
    }
    catch {
        $width = 80; $height = 24
    }

    $matrixChars = @('0','1','7','9','$','#','%','&','*','+','-','/','<','>','=',
                      'ｱ','ｲ','ｳ','ｴ','ｵ','ｶ','ｷ','ｸ','ｹ','ｺ','ﾊ','ﾋ','ﾌ','ﾍ','ﾎ','ﾗ','ﾘ','ﾙ')

    $drops = New-Object int[] $width
    for ($c = 0; $c -lt $width; $c++) {
        $drops[$c] = Get-Random -Minimum (-$height) -Maximum 0
    }

    try {
        Clear-Host
        [Console]::CursorVisible = $false
        $sw = [Diagnostics.Stopwatch]::StartNew()

        while ($sw.ElapsedMilliseconds -lt $DurationMs) {
            for ($c = 0; $c -lt $width; $c++) {
                if ((Get-Random -Minimum 0 -Maximum 100) -lt 30) {
                    $row = $drops[$c]

                    if ($row -ge 0 -and $row -lt $height) {
                        [Console]::SetCursorPosition($c, $row)
                        Write-Host $matrixChars[(Get-Random -Maximum $matrixChars.Length)] -NoNewline -ForegroundColor DarkGreen
                    }

                    $newRow = $row + 1
                    if ($newRow -ge 0 -and $newRow -lt $height) {
                        [Console]::SetCursorPosition($c, $newRow)
                        Write-Host $matrixChars[(Get-Random -Maximum $matrixChars.Length)] -NoNewline -ForegroundColor Green
                    }

                    if ($newRow -gt $height + (Get-Random -Maximum $height)) {
                        $newRow = -(Get-Random -Maximum $height)
                    }
                    $drops[$c] = $newRow
                }
            }
            Start-Sleep -Milliseconds $FrameDelayMs
        }
    }
    catch {
        # Jeśli konsola nie wspiera pozycjonowania kursora - pomiń efekt bez przerywania programu
    }
    finally {
        try { [Console]::CursorVisible = $true } catch {}
        Clear-Host
    }
}

function Show-MenuDropIn {
    param(
        [string[]]$Lines,
        [ConsoleColor]$Color = 'Green'
    )

    $noiseChars = '01ｱｲｳｴｵｶｷｸｹｺﾊﾋﾌﾍﾎ#$%&*+-/<>='.ToCharArray()

    try {
        [Console]::CursorVisible = $false

        for ($i = 0; $i -lt $Lines.Count; $i++) {
            $line = $Lines[$i]
            [Console]::SetCursorPosition(0, $i)

            # krótkie "materializowanie się" linii z przypadkowych znaków, zanim pojawi się właściwy tekst
            for ($f = 0; $f -lt 3; $f++) {
                $noise = -join (1..$line.Length | ForEach-Object { $noiseChars[(Get-Random -Maximum $noiseChars.Length)] })
                [Console]::SetCursorPosition(0, $i)
                Write-Host $noise -NoNewline -ForegroundColor DarkGreen
                Start-Sleep -Milliseconds 18
            }

            [Console]::SetCursorPosition(0, $i)
            Write-Host $line -ForegroundColor $Color
            Start-Sleep -Milliseconds 25
        }
    }
    catch {
        # Awaryjnie: po prostu pokaż menu bez animacji
        Clear-Host
        $Lines | ForEach-Object { Write-Host $_ -ForegroundColor $Color }
    }
    finally {
        try { [Console]::CursorVisible = $true } catch {}
    }
}

function Show-Outro {
    $text = "Created by J.K"
    $delay = 50

    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'

    for ($i = 1; $i -le $text.Length; $i++) {
        Write-Host "`r$($text.Substring(0, $i))" -NoNewline
        Start-Sleep -Milliseconds $delay
    }

    Start-Sleep -Milliseconds 700

    for ($i = $text.Length; $i -ge 0; $i--) {
        $visible = $text.Substring(0, $i)
        $pad = ' ' * ($text.Length - $i)
        Write-Host "`r$visible$pad" -NoNewline
        Start-Sleep -Milliseconds $delay
    }

    Write-Host ""
}

#endregion

function Show-MainMenu {
    $lines = @(
        "╔══════════════════════════════════╗",
        "║      Multi Installer by J.K      ║",
        "║         v.26.12.05.00.01         ║",
        "╠══════════════════════════════════╣",
        "║1. Podstawowe                     ║",
        "║2. Zaawansowane                   ║",
        "║3. Aktywatory                     ║",
        "║4. Test ustawień domyślnych       ║",
        "║5. Winget - aktualizacje          ║",
        "║0. Zamknij                        ║",
        "╚══════════════════════════════════╝"
    )

    $Host.UI.RawUI.ForegroundColor = 'Green'

    if (-not $script:MainMenuIntroShown) {
        Show-MatrixRain
        Show-MenuDropIn -Lines $lines -Color Green
        $script:MainMenuIntroShown = $true
    }
    else {
        Clear-Host
        $lines | ForEach-Object { Write-Host $_ }
    }
}

function Show-PodstawoweMenu {
    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'
    Write-Host "╔═══════════ Podstawowe ═══════════╗"
    Write-Host "║1. Google Chrome                  ║"
    Write-Host "║2. WinRAR                         ║"
    Write-Host "║3. InfanView                      ║"
    Write-Host "║4. K-Lite Codec Pack Mega         ║"
    Write-Host "║5. PDF-XChange Editor             ║"
    Write-Host "║6. TeamViewer                     ║"
    Write-Host "║7. SpotX (Spotify mod)            ║"
    Write-Host "║8. Office                         ║"
    Write-Host "║9. Wszystkie podstawowe (1-5)     ║"
    Write-Host "║0. Powrót                         ║"
    Write-Host "╚══════════════════════════════════╝"
}

function Execute-Podstawowe {
    while ($true) {
        Show-PodstawoweMenu
        $choice = Read-Host "Wybierz opcję"
        switch ($choice) {
            '1' { winget install Google.Chrome.EXE }
            '2' {
                winget install RARLab.WinRAR
                irm https://raw.githubusercontent.com/jk-5/PS1Install/main/ActivateWinRAR.ps1 | iex
            }
            '3' {
                winget install IrfanSkiljan.IrfanView
                winget install IrfanSkiljan.IrfanView.PlugIns
                irm https://raw.githubusercontent.com/jk-5/PS1Install/main/InstallIrfanView.ps1 | iex
            }
            '4' { winget install CodecGuide.K-LiteCodecPack.Mega }
            '5' { winget install TrackerSoftware.PDF-XChangeEditor }
            '6' {
                winget install TeamViewer.TeamViewer
                Set-ItemProperty -Path "HKCU:\SOFTWARE\TeamViewer" -Name "UIVersion" -Value 2
            }
            '7' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/InstallSpotX.ps1 | iex }
            '8' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/InstallOffice.ps1 | iex }
            '9' {
                Write-Host "Instalacja wszystkich podstawowych programów"
                $confirm = Read-Host "Czy chcesz kontynuować? (t/n)"
                if ($confirm -eq 't') {
                    winget install Google.Chrome.EXE
                    winget install RARLab.WinRAR
                    irm https://raw.githubusercontent.com/jk-5/PS1Install/main/ActivateWinRAR.ps1 | iex
                    winget install IrfanSkiljan.IrfanView
                    winget install IrfanSkiljan.IrfanView.PlugIns
                    irm https://raw.githubusercontent.com/jk-5/PS1Install/main/InstallIrfanView.ps1 | iex
                    winget install CodecGuide.K-LiteCodecPack.Mega
                    winget install TrackerSoftware.PDF-XChangeEditor
                }
            }
            '0' { return }
            default { Write-Host "Nieprawidłowy wybór." }
        }
        Start-Sleep -Seconds 1
    }
}

function Show-ZaawansowaneMenu {
    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'
    Write-Host "╔══════════ Zaawansowane ══════════╗"
    Write-Host "║1. Winaero Tweaker                ║"
    Write-Host "║2. LocalSend                      ║"
    Write-Host "║3. Notepad++                      ║"
    Write-Host "║4. Menu kontekstowe pulpitu       ║"
    Write-Host "║5. ADB Manager by J.K             ║"
    Write-Host "║6. TeamViewer - ClassicUI         ║"
    Write-Host "║7. TightVNC                       ║"
    Write-Host "║8. IObit Uninstaller + Unlocker   ║"
    Write-Host "║9. qBittorrent                    ║"
    Write-Host "║0. Powrót                         ║"
    Write-Host "╚══════════════════════════════════╝"
}

function Execute-Zaawansowane {
    while ($true) {
        Show-ZaawansowaneMenu
        $choice = Read-Host "Wybierz opcję"
        switch ($choice) {
            '1' { winget install winaero.tweaker }
            '2' { winget install LocalSend.LocalSend }
            '3' { winget install Notepad++.Notepad++ }
            '4' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/Add_desktop_shell.ps1 | iex }
            '5' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/InstallADB_Manager_by_J.K.ps1 | iex }
            '6' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/TeamViewerClassicUI.ps1 | iex }
            '7' { winget install GlavSoft.TightVNC }
            '8' { 
                  winget install IObit.Uninstaller
                  winget install IObit.IObitUnlocker
            }
            '9' { winget install qBittorrent.qBittorrent }
            '0' { return }
            default { Write-Host "Nieprawidłowy wybór." }
        }
        Start-Sleep -Seconds 1
    }
}

function Show-AktywatoryMenu {
    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'
    Write-Host "╔═══════════ Aktywatory ═══════════╗"
    Write-Host "║1. Windows & Office (Permanent)   ║"
    Write-Host "║2. Windows & Office (Renewal)     ║"
    Write-Host "║3. WinRAR                         ║"
    Write-Host "║0. Powrót                         ║"
    Write-Host "╚══════════════════════════════════╝"
}

function Execute-Aktywatory {
    while ($true) {
        Show-AktywatoryMenu
        $choice = Read-Host "Wybierz opcję"
        switch ($choice) {
            '1' { irm https://get.activated.win | iex }
            '2' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/ActivateKMS.ps1 | iex }
            '3' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/ActivateWinRAR.ps1 | iex }
            '0' { return }
            default { Write-Host "Nieprawidłowy wybór." }
        }
        Start-Sleep -Seconds 1
    }
}

function Show-TestMenu {
    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'
    Write-Host "╔════ Test ustawień domyślnych ════╗"
    Write-Host "║1. Przeglądarka                   ║"
    Write-Host "║2. Muzyka                         ║"
    Write-Host "║3. Zdjęcia                        ║"
    Write-Host "║4. Filmy                          ║"
    Write-Host "║0. Powrót                         ║"
    Write-Host "╚══════════════════════════════════╝"
}

function Execute-Test {
    while ($true) {
        Show-TestMenu
        $choice = Read-Host "Wybierz opcję"
        switch ($choice) {
            '1' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/Download_Web.ps1 | iex }
            '2' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/Download_Music.ps1 | iex }
            '3' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/Download_Image.ps1 | iex }
            '4' { irm https://raw.githubusercontent.com/jk-5/PS1Install/main/Download_Video.ps1 | iex }
            '0' { return }
            default { Write-Host "Nieprawidłowy wybór." }
        }
        Start-Sleep -Seconds 1
    }
}

function Show-WingetMenu {
    Clear-Host
    $Host.UI.RawUI.ForegroundColor = 'Green'
    Write-Host "╔═══════ Winget - aktualizacje ═══════╗"
    Write-Host "║1. Wyszukaj aktualizacje             ║"
    Write-Host "║2. Zainstaluj aktualizacje           ║"
    Write-Host "║0. Powrót                            ║"
    Write-Host "╚═════════════════════════════════════╝"
}

function Execute-Winget {
    while ($true) {
        Show-WingetMenu
        $choice = Read-Host "Wybierz opcję"
        switch ($choice) {
            '1' {
                Clear-Host
                winget upgrade
                Write-Host ""
                Read-Host "Naciśnij klawisz Enter, aby kontynuować..."
            }
            '2' {
                $confirm = Read-Host "Czy chcesz kontynuować? (t/n)"
                if ($confirm -eq 't') {
                    Clear-Host
                    winget upgrade --all
                    Write-Host ""
                    Read-Host "Aktualizacja zakończona. Naciśnij klawisz Enter, aby kontynuować..."
                }
            }
            '0' { return }
            default { Write-Host "Nieprawidłowy wybór." }
        }
        Start-Sleep -Seconds 1
    }
}

while ($true) {
    Show-MainMenu
    $mainChoice = Read-Host "Wybierz opcję"
    switch ($mainChoice) {
        '1' { Execute-Podstawowe }
        '2' { Execute-Zaawansowane }
        '3' { Execute-Aktywatory }
        '4' { Execute-Test }
        '5' { Execute-Winget }
        '0' { Show-Outro; exit }
        default { Write-Host "Opcja niedostępna." }
    }
    Start-Sleep -Seconds 1
}
