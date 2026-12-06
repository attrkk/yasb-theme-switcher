<#
  YASB theme switcher: bar + Windows Terminal (PowerShell colors) + Zen + Zed + Spotify + Discord + Kairos + OpenMouse + Nilesoft Shell + Windhawk mods + Telegram + Steam (SpaceTheme) + app light/dark mode + wallpaper + komorebi borders
  Put this file next to styles.css (C:\Users\attrk\.config\yasb\).

  Usage:
    switch-theme.ps1 pick      # open the theme picker window (default)
    switch-theme.ps1 next      # next theme
    switch-theme.ps1 prev      # previous theme
    switch-theme.ps1 random    # random theme
    switch-theme.ps1 nord      # first theme whose name contains "nord"
    switch-theme.ps1 borders   # re-send the current komorebi border colors (after komorebi restarts)
    switch-theme.ps1 list      # print all theme names
    switch-theme.ps1 check     # report for troubleshooting (also copied to clipboard)
    switch-theme.ps1 telegram  # open the Telegram theme file in Telegram (first-time setup)
    switch-theme.ps1 windhawk  # print every Windhawk color setting (also copied to clipboard)

  Wallpapers: each theme uses one folder inside C:\Users\<you>\Wallpapers\Theme (see $WallpaperFolders below).
  If something does not change, read switch-theme.log (same folder as this file).
#>
param([string]$Action = "pick")

# ---- What should follow the theme? (set to $false to turn one off) ----
$SyncTerminal  = $true    # Windows Terminal: the colors of your PowerShell window
$SyncTerminalUi = $true # Windows Terminal tab bar, window frame and Settings page follow the theme (light theme = light, dark theme = dark)
$SyncZen       = $true    # Zen browser (shows up after you restart Zen)
$SyncGlazeWM   = $false   # GlazeWM window borders (old window manager, turned off)
$SyncKomorebi  = $true    # komorebi window borders
$SyncZed       = $true    # Zed editor
$SyncSpotify   = $true    # Spotify through Spicetify (reopen Spotify to see a change)
$SyncDiscord   = $true    # Discord through Vencord / Vesktop (turn the YASB theme on once in Discord, see README)
$SyncRustCord = $true    # RustCord: uses the same Discord theme file (load %AppData%\Vencord\themes\yasb.theme.css once in RustCord > Settings > Themes)
$RustCordRestart = $false # close and open RustCord again after a switch so it reads the new colors (this drops you from a voice call; false = reopen it yourself)
$SyncKairos    = $true    # Kairos instant replay (quit Kairos from its tray icon and open it again to see a change)
$SyncNilesoft = $true     # Nilesoft Shell context menu (needs write access to its imports folder, see Apply-Nilesoft)
$NilesoftDir = ""         # only if Nilesoft Shell is somewhere unusual, e.g. "D:\Tools\Nilesoft Shell"
$SyncWindhawk = $true     # Windhawk mods (taskbar / notification center / start menu styler colors; needs a one-time admin step, see Apply-Windhawk)
$RestartExplorerForWindhawk = $false  # $false = no black flash: only the Start menu / notification center restart. $true = also restart Explorer (needed only if the TASKBAR colors do not change by themselves)
$SyncTelegram = $true     # Telegram Desktop (one-time setup, see Apply-Telegram; new colors show when Telegram starts)
$TelegramRestart = $false # $true = close Telegram and open it again after a switch so the colors show at once (ends a running call)
$SyncSteam = $true        # Steam with the SpaceTheme skin (Millennium): rewrites the theme's --st-* colors, new colors show after Steam restarts
$SteamRestart = $true     # $true = close Steam and open it again after a switch so the colors show at once (stops downloads for a moment)
$SteamDir = ""            # only if Steam is somewhere unusual, e.g. "D:\Games\Steam"
$SpaceThemeDir = ""       # only if the script cannot find the SpaceTheme folder, e.g. "C:\Program Files (x86)\Steam\millennium\themes\SpaceTheme"
$SyncAppMode = $false     # Windows light / dark mode for apps (Task Manager, Settings, Explorer...) follows the theme: light theme = light mode
$AppModeAlsoSystem = $false  # $true = also switch the system mode (taskbar / Start menu base color)
$SyncOpenMouse = $true    # OpenMouse Desktop (close OpenMouse before you switch, then open it again to see the change)
$OpenMouseRestart = $true  # $true = close OpenMouse before a switch and open it again after, so you do not have to
$SyncWallpaper = $true    # desktop wallpaper: a random picture from the theme's folder
$SyncGallery   = $true    # YASB wallpaper gallery opens the theme's folder (YASB reloads its config)
$ZenForceWebColors = $true  # every website gets the theme background + text colors in Zen (set $false if some sites look broken)
$ZenProfileDir = ""       # leave empty to auto-detect, or put the full profile folder path here
$WallpaperRoot = Join-Path ([Environment]::GetFolderPath("UserProfile")) "Wallpapers\Theme"
# which folder (inside $WallpaperRoot) each theme uses. A theme not listed here uses a folder named
# exactly like the theme (or like your-lie-in-april). Add a line for any theme you add pictures for.
$WallpaperFolders = @{
    'Your Lie In April'    = 'your-lie-in-april'
    'Hokusai x Miku'       = 'Katsushika-Hokusai-x-Miku-theme'
    'Kanagawa'             = 'KanagawaWin11'
    'Sousou no Frieren'    = 'Sousou-no-Frieren-theme'
    'Everforest Dark'      = 'EverforestDarkSoft'
    'Everforest Dark Soft' = 'EverforestDarkSoft'
    'Tokyo Night'          = 'Win11TokyoNight'
    'Monochrome'           = 'MonochromeWin11'
    'Monochrome Light'     = 'MonochromeWin11'
    'Gruvbox Material'     = 'Material theme'
    'My Theme'              = 'My Theme'


}

$ErrorActionPreference = "Stop"
$cssPath   = Join-Path $PSScriptRoot "styles.css"
$statePath = Join-Path $PSScriptRoot ".theme-state"
$logPath   = Join-Path $PSScriptRoot "switch-theme.log"
$glazePath = Join-Path ([Environment]::GetFolderPath("UserProfile")) ".glzr\glazewm\config.yaml"
$komorebiPath = Join-Path ([Environment]::GetFolderPath("UserProfile")) "komorebi.json"
$utf8      = New-Object System.Text.UTF8Encoding($false)

function Log([string]$msg) {
    try {
        if ((Test-Path $logPath) -and ((Get-Item $logPath).Length -gt 50000)) { Remove-Item $logPath -Force }
        Add-Content -Path $logPath -Value ("{0}  {1}" -f (Get-Date -Format s), $msg)
    } catch { }
}

# Name | background | background2 | accent | text | accentText | hover | mutedBG | border | redFlash | subtext
# To add a theme, add one more line here. "My Theme" is yours: change its colors.
$table = @'
My Theme|#14121f|#272338|#a78bfa|#e9e5f5|#14121f|#3a3456|#1c1930|#322d4a|#f7768e|#a9a3c2
Your Lie In April|#223343|#314d6b|#657c9f|#b7c2e9|#b7c2e9|#657c9f|#a9abc0|#314d6b|#7b7193|#a5adcb
Sousou no Frieren|#d4ddd0|#a1b99c|#6d9471|#1d2837|#e3eadf|#6d9471|#e3eadf|#a1b99c|#6b8276|#2b4e55
Tokyo Night|#1a1b26|#414868|#9aa5ce|#c0caf5|#1a1b26|#565f89|#414868|#414868|#f7768e|#9aa5ce
Gruvbox Material|#32302f|#45403d|#ddc7a1|#ddc7a1|#32302f|#5a524c|#252423|#3c3836|#ea6962|#928374
Everforest Dark|#2e383c|#374145|#d3c6aa|#d3c6aa|#2e383c|#414b50|#272e33|#374145|#e59875|#859289
Everforest Dark Soft|#48584e|#5d6b66|#d3c6aa|#d3c6aa|#48584e|#7a8478|#5d6b66|#5d6b66|#e59875|#9aa79d
Kanagawa|#1f1f28|#727169|#c8c093|#dcd7ba|#1f1f28|#76946a|#090618|#c0a36e|#c34043|#c8c093
Monochrome|#18181b|#3f3f42|#b2b2b2|#e5e7eb|#18181b|#7a7c7d|#3f3f42|#3f3f42|#e5e7eb|#b2b2b2
Monochrome Light|#e5e7eb|#a4a4a4|#2f2f36|#18181b|#e5e7eb|#919090|#a4a4a4|#a4a4a4|#18181b|#4b565c
Hokusai x Miku|#f0e4cc|#c0c0a8|#000000|#182430|#f0e4cc|#818f9a|#b49c84|#182430|#603c48|#4b565c
Kirakira|#2c2c2c|#3d3d3d|#9ecbff|#ffffff|#14121f|#4a4a4a|#262626|#3f3f3f|#f2676d|#c9c9c9
'@

$keys = 'background','background2','accent','text','accentText','hover','mutedBG','border','redFlash','subtext'

$themes = @()
foreach ($line in ($table -split "\r?\n")) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $p = $line.Split('|')
    $map = @{}
    for ($k = 0; $k -lt $keys.Count; $k++) { $map[$keys[$k]] = $p[$k + 1].Trim() }
    $themes += ,@{ Name = $p[0].Trim(); Values = $p[1..10]; C = $map }
}

# ---------------------------------------------------------------- color helpers
function Hex2Rgb([string]$hex) {
    $h = $hex.TrimStart('#')
    return @(
        [Convert]::ToInt32($h.Substring(0, 2), 16),
        [Convert]::ToInt32($h.Substring(2, 2), 16),
        [Convert]::ToInt32($h.Substring(4, 2), 16)
    )
}

function Rgb2Hex($r, $g, $b) {
    $out = '#'
    foreach ($v in @($r, $g, $b)) {
        $n = [int][Math]::Round([Math]::Max(0, [Math]::Min(255, [double]$v)))
        $out += $n.ToString('x2')
    }
    return $out
}

# t = 0 gives color a, t = 1 gives color b
function Mix([string]$a, [string]$b, [double]$t) {
    $x = Hex2Rgb $a
    $y = Hex2Rgb $b
    return (Rgb2Hex ($x[0] + ($y[0] - $x[0]) * $t) ($x[1] + ($y[1] - $x[1]) * $t) ($x[2] + ($y[2] - $x[2]) * $t))
}

function Luma([string]$hex) {
    $v = Hex2Rgb $hex
    return (0.299 * $v[0] + 0.587 * $v[1] + 0.114 * $v[2])
}

# WCAG contrast ratio between two colors (1 = identical, 21 = black on white)
function RelLum([string]$hex) {
    $v = Hex2Rgb $hex
    $lin = @()
    foreach ($x in $v) {
        $s = $x / 255.0
        if ($s -le 0.03928) { $lin += ($s / 12.92) } else { $lin += [Math]::Pow(($s + 0.055) / 1.055, 2.4) }
    }
    return (0.2126 * $lin[0] + 0.7152 * $lin[1] + 0.0722 * $lin[2])
}

function Contrast([string]$a, [string]$b) {
    $la = RelLum $a
    $lb = RelLum $b
    if ($la -lt $lb) { $t = $la; $la = $lb; $lb = $t }
    return (($la + 0.05) / ($lb + 0.05))
}

function Hsl2Hex([double]$h, [double]$s, [double]$l) {
    $c  = (1 - [Math]::Abs(2 * $l - 1)) * $s
    $hp = ($h % 360) / 60
    $x  = $c * (1 - [Math]::Abs(($hp % 2) - 1))
    $r = 0; $g = 0; $b = 0
    switch ([int][Math]::Floor($hp)) {
        0 {
            $r = $c; $g = $x; $b = 0
        }
        1 {
            $r = $x; $g = $c; $b = 0
        }
        2 {
            $r = 0; $g = $c; $b = $x
        }
        3 {
            $r = 0; $g = $x; $b = $c
        }
        4 {
            $r = $x; $g = 0; $b = $c
        }
        default {
            $r = $c; $g = 0; $b = $x
        }
    }
    $m = $l - $c / 2
    return (Rgb2Hex (($r + $m) * 255) (($g + $m) * 255) (($b + $m) * 255))
}

function Get-CurrentIndex {
    $idx = 0
    if (Test-Path $statePath) {
        $saved = ([System.IO.File]::ReadAllText($statePath)).Trim()
        for ($i = 0; $i -lt $themes.Count; $i++) {
            if ($themes[$i].Name -eq $saved) { $idx = $i }
        }
    }
    return $idx
}

# ---------------------------------------------------------------- YASB bar
function Apply-Yasb($theme) {
    # a theme with its own full stylesheet has a file named <theme name>.css next to this script
    $full = Join-Path $PSScriptRoot "$($theme.Name).css"
    $base = Join-Path $PSScriptRoot "styles.base.css"
    $isFull = [System.IO.File]::ReadAllText($cssPath, $utf8).Contains("YASB-FULL-THEME")
    if ($theme.Name -eq 'Kirakira') {
        if (-not (Test-Path -LiteralPath $full)) { throw "Missing $full" }
        if (-not $isFull) { Copy-Item -LiteralPath $cssPath -Destination $base -Force }
        $new = [System.IO.File]::ReadAllText($full, $utf8) + "`n/* YASB-FULL-THEME */`n"
        [System.IO.File]::WriteAllText($cssPath, $new, $utf8)
        return
    }
    if ($isFull) {
        if (-not (Test-Path -LiteralPath $base)) { throw "styles.base.css is missing" }
        Copy-Item -LiteralPath $base -Destination $cssPath -Force
    }

    $css = [System.IO.File]::ReadAllText($cssPath, $utf8)
    if ($css.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }

    $lines = @()
    for ($i = 0; $i -lt $keys.Count; $i++) {
        $lines += "    --$($keys[$i]): $($theme.Values[$i]);"
    }
    $block = "/* THEME-START: $($theme.Name) */" + $nl + ($lines -join $nl) + $nl + "    /* THEME-END */"

    # one-time backup of the original file
    if (-not (Test-Path "$cssPath.bak")) { Copy-Item $cssPath "$cssPath.bak" }

    $m = [regex]::Match($css, '(?s)/\*\s*THEME-START.*?THEME-END\s*\*/')
    if ($m.Success) {
        $css = $css.Substring(0, $m.Index) + $block + $css.Substring($m.Index + $m.Length)
    }
    else {
        # first run: find the active (uncommented) palette and wrap it with markers
        $m = [regex]::Match($css, '(?ms)^[ \t]*--background:.*?--subtext:[^\r\n]*')
        if (-not $m.Success) { throw "Could not find the color palette in styles.css." }
        $css = $css.Substring(0, $m.Index) + "    " + $block + $css.Substring($m.Index + $m.Length)
    }
    [System.IO.File]::WriteAllText($cssPath, $css, $utf8)
}

# ---------------------------------------------------------------- GlazeWM borders
function Apply-Glaze($theme) {
    if (-not (Test-Path $glazePath)) { return }
    $g      = [System.IO.File]::ReadAllText($glazePath, $utf8)
    $accent = $theme.C.accent
    $dim    = $theme.C.background
    $g2 = [regex]::Replace($g,  '(# Bright accent color[^\r\n]*\r?\n\s*color: ")#[0-9a-fA-F]{3,8}(")', "`${1}$accent`${2}")
    $g2 = [regex]::Replace($g2, '(# Dim border for inactive windows\.\r?\n\s*color: ")#[0-9a-fA-F]{3,8}(")', "`${1}$dim`${2}")
    if ($g2 -ne $g) {
        [System.IO.File]::WriteAllText($glazePath, $g2, $utf8)
        $cli = Get-Command glazewm -ErrorAction SilentlyContinue
        if ($cli) { & $cli.Source command wm-reload-config | Out-Null }
    }
}

# ---------------------------------------------------------------- komorebi borders
function Apply-Komorebi($theme) {
    # colors are sent to the running komorebi. komorebi.json is NOT written and the configuration is NOT replaced,
    # because both make komorebi reload everything.
    $cli = Get-Command komorebic -ErrorAction SilentlyContinue
    if (-not $cli) { Log "komorebi: komorebic not found"; return }
    if (-not (Get-Process -Name komorebi -ErrorAction SilentlyContinue)) { return }
    $kinds = [ordered]@{ single = $theme.C.accent; stack = $theme.C.accent; monocle = $theme.C.accent; unfocused = $theme.C.background }
    foreach ($kind in $kinds.Keys) {
        $rgb = Hex2Rgb ([string]$kinds[$kind])
        & $cli.Source border-colour --window-kind $kind $rgb[0] $rgb[1] $rgb[2] | Out-Null
    }
}

# The YASB color scheme below only colors the text area. The tab bar, the window frame and the Settings page come from a
# Windows Terminal "theme" ("themes" + "theme" in settings.json); without one they follow the Windows light / dark mode,
# so a light YASB theme still had a dark Settings page. This writes a theme called YASB-UI and selects it.
function Set-TerminalUi([string]$text, [string]$nl, $theme) {
    $c = $theme.C
    if ((Luma $c.background) -lt 128) { $app = 'dark' } else { $app = 'light' }
    $tabRow = $c.background
    $tab    = $c.background
    $idle   = Mix $c.background2 $c.background 0.5
    $lines = @(
        '        {',
        '            "name": "YASB-UI",',
        '            "tab": {',
        ('                "background": "{0}",' -f $tab),
        ('                "unfocusedBackground": "{0}",' -f $idle),
        '                "showCloseButton": "always"',
        '            },',
        '            "tabRow": {',
        ('                "background": "{0}",' -f $tabRow),
        ('                "unfocusedBackground": "{0}"' -f $tabRow),
        '            },',
        '            "window": {',
        ('                "applicationTheme": "{0}",' -f $app),
        '                "useMica": false',
        '            }',
        '        }'
    )
    $obj = $lines -join $nl

    # one level of nested objects (tab, tabRow, window) is all our own entry has
    $rx = '(?s)\{\s*"name"\s*:\s*"YASB-UI"(?:[^{}]|\{[^{}]*\})*\}'
    $m = [regex]::Match($text, $rx)
    if ($m.Success) {
        $text = $text.Substring(0, $m.Index) + $obj.TrimStart() + $text.Substring($m.Index + $m.Length)
    }
    else {
        $s = [regex]::Match($text, '"themes"\s*:\s*\[')
        if ($s.Success) {
            $pos = $s.Index + $s.Length
            if ($text.Substring($pos) -match '^\s*\]') { $comma = "" } else { $comma = "," }
            $text = $text.Substring(0, $pos) + $nl + $obj + $comma + $text.Substring($pos)
        }
        else {
            $r = $text.IndexOf('{')
            $text = $text.Substring(0, $r + 1) + $nl + '    "themes": [' + $nl + $obj + $nl + '    ],' + $text.Substring($r + 1)
        }
    }

    if ($text -match '"theme"\s*:\s*"') {
        $text = [regex]::Replace($text, '("theme"\s*:\s*)"[^"]*"', '${1}"YASB-UI"')
    }
    elseif ($text -match '"theme"\s*:') {
        Log "Windows Terminal: 'theme' in settings.json is not a plain name, left as it is"
    }
    else {
        $r = $text.IndexOf('{')
        $text = $text.Substring(0, $r + 1) + $nl + '    "theme": "YASB-UI",' + $text.Substring($r + 1)
    }
    return $text
}

# ---------------------------------------------------------------- Windows Terminal (PowerShell colors)
function Apply-Terminal($theme) {
    $c = $theme.C
    $dark = (Luma $c.background) -lt 128
    if ($dark) { $sat = 0.55; $lo = 0.68; $hi = 0.78 } else { $sat = 0.60; $lo = 0.36; $hi = 0.44 }
    $hues = @{ red = 355; green = 125; yellow = 45; blue = 215; purple = 285; cyan = 180 }
    $brightName = @{ red = 'brightRed'; green = 'brightGreen'; yellow = 'brightYellow'; blue = 'brightBlue'; purple = 'brightPurple'; cyan = 'brightCyan' }

    $o = [ordered]@{}
    $o['name']                = 'YASB'
    $o['foreground']          = $c.text
    $o['background']          = $c.background
    $o['cursorColor']         = $c.accent
    $o['selectionBackground'] = Mix $c.background $c.accent 0.35
    $o['black']               = $c.background2
    $o['white']               = Mix $c.background $c.text 0.85
    $o['brightBlack']         = Mix $c.background $c.text 0.45
    $o['brightWhite']         = $c.text
    foreach ($n in 'red', 'green', 'yellow', 'blue', 'purple', 'cyan') {
        $o[$n]                = Mix (Hsl2Hex $hues[$n] $sat $lo) $c.accent 0.10
        $o[$brightName[$n]]   = Mix (Hsl2Hex $hues[$n] $sat $hi) $c.accent 0.10
    }

    $props = @()
    foreach ($k in $o.Keys) { $props += ('        "{0}": "{1}"' -f $k, $o[$k]) }
    $obj = "    {`n" + ($props -join ",`n") + "`n    }"

    $local = $env:LOCALAPPDATA
    $files = @(
        (Join-Path $local "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"),
        (Join-Path $local "Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json"),
        (Join-Path $local "Microsoft\Windows Terminal\settings.json")
    )

    $found = $false
    foreach ($f in $files) {
        if (-not (Test-Path $f)) { continue }
        $found = $true
        $t = [System.IO.File]::ReadAllText($f, $utf8)
        if ($t.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
        $objN = $obj -replace "`n", $nl

        $m = [regex]::Match($t, '(?s)\{[^{}]*"name"\s*:\s*"YASB"[^{}]*\}')
        if ($m.Success) {
            # the YASB scheme already exists: replace just that object
            $newText = $t.Substring(0, $m.Index) + $objN.TrimStart() + $t.Substring($m.Index + $m.Length)
        }
        else {
            $s = [regex]::Match($t, '"schemes"\s*:\s*\[')
            if ($s.Success) {
                $pos  = $s.Index + $s.Length
                $rest = $t.Substring($pos)
                if ($rest -match '^\s*\]') { $comma = "" } else { $comma = "," }
                $newText = $t.Substring(0, $pos) + $nl + $objN + $comma + $t.Substring($pos)
            }
            else {
                $r = $t.IndexOf('{')
                $newText = $t.Substring(0, $r + 1) + $nl + '    "schemes": [' + $nl + $objN + $nl + '    ],' + $t.Substring($r + 1)
            }
        }

        # point every profile at the YASB scheme, including ones that had their own
        $newText = [regex]::Replace($newText, '("colorScheme"\s*:\s*)"[^"]*"', '${1}"YASB"')
        $d = [regex]::Match($newText, '"defaults"\s*:\s*\{')
        if ($d.Success) {
            $pos = $d.Index + $d.Length
            $depth = 1
            $end = $pos
            while ($end -lt $newText.Length -and $depth -gt 0) {
                if ($newText[$end] -eq '{') { $depth++ } elseif ($newText[$end] -eq '}') { $depth-- }
                $end++
            }
            if ($newText.Substring($pos, $end - $pos) -notmatch '"colorScheme"') {
                if ($newText.Substring($pos) -match '^\s*\}') { $cs = '"colorScheme": "YASB"' } else { $cs = '"colorScheme": "YASB",' }
                $newText = $newText.Substring(0, $pos) + $nl + '            ' + $cs + $newText.Substring($pos)
            }
        }

        if ($SyncTerminalUi) { $newText = Set-TerminalUi $newText $nl $theme }

        if ($newText -ne $t) { [System.IO.File]::WriteAllText($f, $newText, $utf8) }
    }
    if (-not $found) { Log "Windows Terminal: settings.json not found (is it installed?)" }
}

# ---------------------------------------------------------------- Zen browser
function Get-ZenProfileDir {
    $root = Join-Path $env:APPDATA "zen"
    $ini  = Join-Path $root "profiles.ini"
    if (-not (Test-Path $ini)) { return $null }

    $section = ""
    $installDefault = $null
    $profiles = @()
    $cur = $null
    foreach ($l in [System.IO.File]::ReadAllLines($ini)) {
        $t = $l.Trim()
        if ($t -match '^\[(.+)\]$') {
            $section = $Matches[1]
            if ($section -like 'Profile*') {
                $cur = @{ Path = $null; Rel = $true; Default = $false }
                $profiles += ,$cur
            }
            else { $cur = $null }
        }
        elseif ($t -match '^([^=]+)=(.*)$') {
            $k = $Matches[1].Trim()
            $v = $Matches[2].Trim()
            if ($section -like 'Install*') {
                if ($k -eq 'Default' -and -not $installDefault) { $installDefault = $v }
            }
            elseif ($cur) {
                if ($k -eq 'Path') { $cur.Path = $v }
                elseif ($k -eq 'IsRelative') { $cur.Rel = ($v -eq '1') }
                elseif ($k -eq 'Default') { $cur.Default = ($v -eq '1') }
            }
        }
    }

    if ($installDefault) {
        $path = $installDefault -replace '/', '\'
        if ([System.IO.Path]::IsPathRooted($path)) { return $path }
        return (Join-Path $root $path)
    }
    $pick = $null
    foreach ($pr in $profiles) { if ($pr.Default -and -not $pick) { $pick = $pr } }
    if (-not $pick -and $profiles.Count -gt 0) { $pick = $profiles[0] }
    if (-not $pick -or -not $pick.Path) { return $null }
    $path = $pick.Path -replace '/', '\'
    if ($pick.Rel) { return (Join-Path $root $path) }
    return $path
}

# make sure the user CSS file loads ours (the @import has to be at the very top)
function Add-CssImport([string]$file, [string]$name) {
    $import = '@import url("' + $name + '");'
    if (Test-Path $file) {
        $t = [System.IO.File]::ReadAllText($file, $utf8)
        if (-not $t.Contains($name)) {
            if ($t.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
            [System.IO.File]::WriteAllText($file, $import + $nl + $t, $utf8)
        }
    }
    else {
        [System.IO.File]::WriteAllText($file, $import + "`n", $utf8)
    }
}

function Apply-Zen($theme) {
    $dir = $ZenProfileDir
    if (-not $dir) { $dir = Get-ZenProfileDir }
    if (-not $dir -or -not (Test-Path $dir)) {
        Log "Zen: profile folder not found. Set `$ZenProfileDir at the top of the script."
        return
    }

    $chrome = Join-Path $dir "chrome"
    if (-not (Test-Path $chrome)) { New-Item -ItemType Directory -Path $chrome | Out-Null }

    $c   = $theme.C
    $b00 = $c.background
    $b01 = Mix $c.background $c.background2 0.5
    $b02 = $c.background2
    $b04 = Mix $c.background $c.text 0.6
    $b05 = $c.text
    $acc = $c.accent

    $vars = [ordered]@{
        '--zen-primary-color'             = $acc
        '--zen-colors-primary'            = $acc
        '--zen-colors-secondary'          = $b02
        '--zen-colors-tertiary'           = $b01
        '--zen-colors-hover-bg'           = $b02
        '--zen-colors-primary-foreground' = $b05
        '--zen-colors-border'             = $b02
        '--zen-colors-border-contrast'    = $b04
        '--zen-colors-input-bg'           = $b01
        '--zen-main-browser-background'   = $b00
        '--zen-dialog-background'         = $b01
        '--zen-toolbar-element-bg'        = $b01
        '--zen-toolbar-element-bg-hover'  = $b02
        '--zen-urlbar-background'         = $b01
        '--zen-branding-dark'             = $b00
        '--zen-branding-paper'            = $b05
        '--zen-sidebar-notification-bg'   = $acc
        '--zen-sidebar-themed-icon-fill'  = $b05
        '--toolbar-bgcolor'               = $b01
        '--toolbar-color'                 = $b05
        '--tab-selected-bgcolor'          = $b02
        '--tab-selected-color'            = $b05
        '--arrowpanel-background'         = $b01
    }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("/* Written by switch-theme.ps1 (theme: $($theme.Name)). Rewritten on every switch, do not edit. */")
    [void]$sb.AppendLine(":root {")
    foreach ($k in $vars.Keys) { [void]$sb.AppendLine(("  {0}: {1} !important;" -f $k, $vars[$k])) }
    [void]$sb.AppendLine("}")
    [void]$sb.AppendLine(@"
:root:root {
  --toolbox-textcolor: $b05 !important;
  --toolbar-field-color: $b05 !important;
  --toolbar-color: $b05 !important;
  --lwt-text-color: $b05 !important;
  --sidebar-text-color: $b05 !important;
  --tab-selected-textcolor: $b05 !important;
}
#navigator-toolbox, #zen-appcontent-navbar-container, .tabbrowser-tab, .tab-label, #urlbar-input {
  color: $b05 !important;
}
:root:root #zen-browser-background::before, :root:root #zen-browser-background::after,
:root:root #zen-toolbar-background::before, :root:root #zen-toolbar-background::after {
  background: $b00 !important;
}
#zen-browser-background, .zen-browser-generic-background {
  --zen-main-browser-background: $b00 !important;
  --zen-main-browser-background-old: $b00 !important;
}
#zen-toolbar-background, .zen-browser-generic-background.zen-toolbar-background {
  --zen-main-browser-background-toolbar: $b00 !important;
  --zen-main-browser-background-toolbar-old: $b00 !important;
}
#urlbar-background {
  border-radius: 12px !important;
  border: 1px solid $b02 !important;
}
.tabbrowser-tab .tab-background { border-radius: 10px !important; }
.tabbrowser-tab:hover:not([selected]) .tab-background { background-color: $b01 !important; }
.tabbrowser-tab[selected] .tab-background {
  background-color: $b02 !important;
  box-shadow: inset 3px 0 0 $acc !important;
}
/* window and bar: the same background and text colors as the YASB bar (kept small on purpose) */
#navigator-toolbox, #nav-bar, #TabsToolbar, #titlebar {
  background-color: $b00 !important;
}
.tab-label, #urlbar-input {
  color: $b05 !important;
}
.tabbrowser-tab:not([selected]) .tab-label { opacity: 1 !important; }
/* the search / switch-to-tab popup */
#urlbar[breakout][breakout-extend] #urlbar-background, #urlbar[open] > #urlbar-background, .urlbarView {
  background-color: $b01 !important;
}
.urlbarView-row, .urlbarView-title, .urlbarView-url, .urlbarView-action, .urlbarView-row-inner {
  color: $b05 !important;
}
.urlbarView-row[selected] { background-color: $b02 !important; }
menupopup, panel {
  --panel-background: $b01 !important;
  --panel-color: $b05 !important;
  --panel-border-color: $b02 !important;
}
"@)
    [System.IO.File]::WriteAllText((Join-Path $chrome "zen-theme.css"), $sb.ToString(), $utf8)

    $content = @"
/* Written by switch-theme.ps1. Rewritten on every switch, do not edit. */
@-moz-document url("about:newtab"), url("about:home"), url-prefix("about:preferences"), url-prefix("about:addons") {
  :root {
    --newtab-background-color: $b00 !important;
    --newtab-background-color-secondary: $b01 !important;
    --newtab-text-primary-color: $b05 !important;
    --in-content-page-background: $b00 !important;
    --in-content-page-color: $b05 !important;
    --in-content-box-background: $b01 !important;
    --in-content-primary-button-background: $acc !important;
  }
  body { background-color: $b00 !important; }
}
/* YouTube: its text and icons use the theme colors instead of white */
@-moz-document domain(youtube.com) {
  html, html[dark], :root, ytd-app, body {
    --yt-spec-text-primary: $b05 !important;
    --yt-spec-text-secondary: $($c.subtext) !important;
    --yt-spec-text-disabled: $($c.subtext) !important;
    --yt-spec-static-brand-white: $b05 !important;
    --yt-spec-icon-active-other: $b05 !important;
    --yt-spec-icon-inactive: $($c.subtext) !important;
    --yt-spec-call-to-action: $acc !important;
    --yt-spec-brand-link-text: $acc !important;
    --yt-endpoint-color: $b05 !important;
    --yt-sys-color-baseline--text-primary: $b05 !important;
    --yt-sys-color-baseline--text-secondary: $($c.subtext) !important;
    --yt-sys-color-baseline--text-disabled: $($c.subtext) !important;
    --yt-sys-color-baseline--base-background: $b00 !important;
    --yt-sys-color-baseline--raised-background: $b01 !important;
    --yt-sys-color-baseline--menu-background: $b01 !important;
    --yt-sys-color-baseline--additive-background: $b02 !important;
    --yt-sys-color-baseline--icon-primary: $b05 !important;
    --yt-sys-color-baseline--icon-secondary: $($c.subtext) !important;
    --yt-sys-color-baseline--brand-link-text: $acc !important;
    --yt-lightsource-primary-title-color: $b05 !important;
    --yt-lightsource-secondary-title-color: $($c.subtext) !important;
    --yt-lightsource-section1-color: $b00 !important;
    --yt-lightsource-section2-color: $b01 !important;
    --yt-lightsource-section3-color: $b02 !important;
    --yt-lightsource-section4-color: $b01 !important;
    --yt-lightsource-section5-color: $b00 !important;
    --yt-lightsource-primary-text-color: $b05 !important;
    --yt-lightsource-secondary-text-color: $($c.subtext) !important;
    --yt-endpoint-hover-color: $acc !important;
    --yt-endpoint-visited-color: $($c.subtext) !important;
  }
  .yt-lockup-metadata-view-model__title, .yt-lockup-metadata-view-model__title *, yt-lockup-view-model h3, yt-lockup-view-model h3 *, a#video-title, #video-title *, h1, h1 *, ytd-watch-metadata #title, ytd-watch-metadata #title * {
    color: $b05 !important;
  }
  .yt-content-metadata-view-model__metadata-text, .yt-lockup-metadata-view-model__metadata, .yt-lockup-metadata-view-model__metadata * {
    color: $($c.subtext) !important;
  }
  #video-title, #channel-name, #metadata-line, yt-formatted-string, .yt-core-attributed-string, .yt-spec-button-shape-next__button-text-content {
    color: $b05 !important;
  }
  #metadata-line span, #byline-container, ytd-channel-name yt-formatted-string {
    color: $($c.subtext) !important;
  }
  /* the red box under the video (YouTube paints it from the video colors) and the other tinted areas */
  html, html[dark], :root, ytd-app, ytd-watch-flexy {
    --yt-spec-badge-chip-background: $b01 !important;
    --yt-spec-10-percent-layer: $b02 !important;
    --yt-spec-raised-background: $b01 !important;
    --yt-spec-general-background-a: $b00 !important;
    --yt-spec-general-background-b: $b00 !important;
    --yt-spec-general-background-c: $b00 !important;
    --yt-spec-base-background: $b00 !important;
    --yt-spec-menu-background: $b01 !important;
    --yt-spec-brand-icon-active: $acc !important;
    --yt-spec-themed-blue: $acc !important;
  }
  html, body, ytd-app, ytd-watch-flexy, #page-manager, ytd-masthead, #masthead-container, tp-yt-app-drawer, #guide-content {
    background: $b00 !important;
    background-color: $b00 !important;
  }
  #description, #description-inner, #description.ytd-watch-metadata, ytd-text-inline-expander, ytd-watch-metadata #description {
    background: $b01 !important;
    background-color: $b01 !important;
    color: $b05 !important;
  }
  #description *, ytd-text-inline-expander * { color: $b05 !important; }
  #description a, ytd-text-inline-expander a { color: $acc !important; }
}
"@
    [System.IO.File]::WriteAllText((Join-Path $chrome "zen-content.css"), $content, $utf8)

    Add-CssImport (Join-Path $chrome "userChrome.css") "zen-theme.css"
    Add-CssImport (Join-Path $chrome "userContent.css") "zen-content.css"

    # Zen only reads userChrome.css when this pref is on
    $uj = Join-Path $dir "user.js"
    $pref = 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
    if (Test-Path $uj) {
        $t = [System.IO.File]::ReadAllText($uj, $utf8)
        if ($t -notmatch 'legacyUserProfileCustomizations\.stylesheets') {
            [System.IO.File]::AppendAllText($uj, "`n" + $pref + "`n", $utf8)
        }
    }
    else {
        [System.IO.File]::WriteAllText($uj, $pref + "`n", $utf8)
    }

    # every website: Firefox's own "override page colors" with the theme's background and text (applies when Zen restarts)
    $t = [System.IO.File]::ReadAllText($uj, $utf8)
    $t = [regex]::Replace($t, '(?s)\r?\n?// YASB-WEB-START.*?// YASB-WEB-END\r?\n?', "`n")
    if ($ZenForceWebColors) {
        $web = "// YASB-WEB-START`n" +
            'user_pref("browser.display.document_color_use", 2);' + "`n" +
            'user_pref("browser.display.use_system_colors", false);' + "`n" +
            ('user_pref("browser.display.background_color", "{0}");' -f $c.background) + "`n" +
            ('user_pref("browser.display.foreground_color", "{0}");' -f $c.text) + "`n" +
            ('user_pref("browser.anchor_color", "{0}");' -f $c.accent) + "`n" +
            ('user_pref("browser.active_color", "{0}");' -f $c.accent) + "`n" +
            ('user_pref("browser.visited_color", "{0}");' -f $c.subtext) + "`n" +
            "// YASB-WEB-END`n"
        $t = $t.TrimEnd() + "`n" + $web
    }
    [System.IO.File]::WriteAllText($uj, $t, $utf8)
}

# ---------------------------------------------------------------- Zed editor
function ZedColor($color) { return @{ color = $color } }

function Apply-Zed($theme) {
    $dir = Join-Path $env:APPDATA "Zed"
    if (-not (Test-Path $dir)) { Log "Zed: $dir not found (is it installed?)"; return }

    $c      = $theme.C
    $dark   = (Luma $c.background) -lt 128
    $bg     = $c.background
    $side   = Mix $c.background $c.background2 0.35
    $raised = Mix $c.background $c.background2 0.6
    $border = $c.border
    $text   = $c.text
    $muted  = Mix $c.background $c.text 0.65
    $faint  = Mix $c.background $c.text 0.45
    if ($dark) { $sat = 0.55; $lig = 0.72 } else { $sat = 0.60; $lig = 0.36 }
    $red    = Hsl2Hex 355 $sat $lig
    $green  = Hsl2Hex 125 $sat $lig
    $yellow = Hsl2Hex 45  $sat $lig
    $blue   = Hsl2Hex 215 $sat $lig
    $purple = Hsl2Hex 285 $sat $lig
    $cyan   = Hsl2Hex 180 $sat $lig
    $white  = $text

    $style = [ordered]@{
        'background'                    = $side
        'surface.background'            = $side
        'elevated_surface.background'   = $raised
        'border'                        = $border
        'border.variant'                = $border
        'border.focused'                = $c.accent
        'element.background'            = $raised
        'element.hover'                 = $c.background2
        'element.selected'              = $c.background2
        'ghost_element.hover'           = $raised
        'ghost_element.selected'        = $c.background2
        'text'                          = $text
        'text.muted'                    = $muted
        'text.placeholder'              = $faint
        'text.accent'                   = $blue
        'icon'                          = $text
        'icon.muted'                    = $muted
        'icon.accent'                   = $blue
        'title_bar.background'          = $side
        'status_bar.background'         = $side
        'toolbar.background'            = $bg
        'tab_bar.background'            = $side
        'tab.inactive_background'       = $side
        'tab.active_background'         = $bg
        'panel.background'              = $side
        'editor.background'             = $bg
        'editor.foreground'             = $text
        'editor.gutter.background'      = $bg
        'editor.active_line.background' = $side
        'editor.line_number'            = $faint
        'editor.active_line_number'     = $text
        'search.match_background'       = $c.accent + '66'
        'scrollbar.thumb.background'    = $c.accent + '55'
        'terminal.background'           = $bg
        'terminal.foreground'           = $text
        'terminal.ansi.black'           = $c.background2
        'terminal.ansi.red'             = $red
        'terminal.ansi.green'           = $green
        'terminal.ansi.yellow'          = $yellow
        'terminal.ansi.blue'            = $blue
        'terminal.ansi.magenta'         = $purple
        'terminal.ansi.cyan'            = $cyan
        'terminal.ansi.white'           = $muted
        'error'                         = $red
        'warning'                       = $yellow
        'created'                       = $green
        'modified'                      = $yellow
        'deleted'                       = $red
        'players'                       = @(@{ cursor = $text; background = $c.accent; selection = $c.accent + '55' })
        'syntax'                        = [ordered]@{
            'comment'     = (ZedColor $faint)
            'string'      = (ZedColor $green)
            'number'      = (ZedColor $yellow)
            'boolean'     = (ZedColor $yellow)
            'constant'    = (ZedColor $yellow)
            'keyword'     = (ZedColor $purple)
            'function'    = (ZedColor $blue)
            'type'        = (ZedColor $cyan)
            'property'    = (ZedColor $white)
            'tag'         = (ZedColor $white)
            'attribute'   = (ZedColor $yellow)
            'variable'    = (ZedColor $text)
            'operator'    = (ZedColor $muted)
            'punctuation' = (ZedColor $muted)
        }
    }
    if ($dark) { $appearance = 'dark' } else { $appearance = 'light' }
    $file = [ordered]@{
        '$schema' = 'https://zed.dev/schema/themes/v0.2.0.json'
        name      = 'YASB'
        author    = 'switch-theme.ps1'
        themes    = @([ordered]@{ name = 'YASB'; appearance = $appearance; style = $style })
    }
    $themeDir = Join-Path $dir "themes"
    if (-not (Test-Path $themeDir)) { New-Item -ItemType Directory -Path $themeDir | Out-Null }
    [System.IO.File]::WriteAllText((Join-Path $themeDir "yasb.json"), ($file | ConvertTo-Json -Depth 10), $utf8)

    # select the theme in settings.json (edited as text, so your comments stay)
    $settings = Join-Path $dir "settings.json"
    $t = ""
    if (Test-Path $settings) {
        $t = [System.IO.File]::ReadAllText($settings, $utf8)
        if (-not (Test-Path "$settings.bak")) { Copy-Item $settings "$settings.bak" }
    }
    if ($t.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
    $m = [regex]::Match($t, '(?m)^([ \t]*\{?[ \t]*"theme"\s*:\s*)("[^"\r\n]*"|\{[^{}]*\})')
    if ($m.Success) {
        $g = $m.Groups[2]
        $new = $t.Substring(0, $g.Index) + '"YASB"' + $t.Substring($g.Index + $g.Length)
    }
    else {
        $r = [regex]::Match($t, '(?m)^[ \t]*\{')
        if ($r.Success) {
            $pos = $r.Index + $r.Length
            $new = $t.Substring(0, $pos) + $nl + '  "theme": "YASB",' + $t.Substring($pos)
        }
        elseif (-not $t.Trim()) { $new = '{' + $nl + '  "theme": "YASB"' + $nl + '}' + $nl }
        else { Log "Zed: could not edit settings.json, pick the YASB theme by hand"; return }
    }
    if ($new -ne $t) { [System.IO.File]::WriteAllText($settings, $new, $utf8) }
}

# ---------------------------------------------------------------- Spotify (Spicetify)
function Find-Spicetify {
    $cmd = Get-Command spicetify -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $exe = Join-Path $env:LOCALAPPDATA "spicetify\spicetify.exe"
    if (Test-Path $exe) { return $exe }
    return $null
}

function Apply-Spotify($theme) {
    $exe = Find-Spicetify
    if (-not $exe) { Log "Spotify: spicetify not found"; return }

    $c = $theme.C
    $side = Mix $c.background $c.background2 0.35
    $card = Mix $c.background $c.background2 0.6
    $o = [ordered]@{
        'text'               = $c.text
        'subtext'            = $c.subtext
        'main'               = $c.background
        'main-elevated'      = $card
        'highlight'          = $c.background2
        'highlight-elevated' = $c.background2
        'sidebar'            = $side
        'player'             = $side
        'card'               = $card
        'shadow'             = (Mix $c.background '#000000' 0.5)
        'selected-row'       = $c.text
        'button'             = $c.accent
        'button-active'      = $c.accent
        'button-disabled'    = (Mix $c.background $c.text 0.35)
        'tab-active'         = $c.background2
        'notification'       = $c.accent
        'notification-error' = $c.redFlash
        'misc'               = (Mix $c.background $c.text 0.5)
    }
    $ini = @('[base]')
    foreach ($k in $o.Keys) { $ini += ('{0} = {1}' -f $k, $o[$k].TrimStart('#')) }

    $root = Join-Path $env:APPDATA "spicetify"
    $dir = Join-Path $root "Themes\YASB"
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText((Join-Path $dir "color.ini"), ($ini -join "`r`n") + "`r`n", $utf8)
    $userCss = Join-Path $dir "user.css"
    if (-not (Test-Path $userCss)) { [System.IO.File]::WriteAllText($userCss, "/* your own Spotify CSS goes here */`r`n", $utf8) }

    # first time: select the theme and apply (restarts Spotify). Later: only refresh the colors.
    $config = Join-Path $root "config-xpui.ini"
    $selected = (Test-Path $config) -and ([System.IO.File]::ReadAllText($config) -match '(?m)^current_theme\s*=\s*YASB\s*$')
    if ($selected) {
        & $exe refresh | Out-Null
    }
    else {
        & $exe config current_theme YASB color_scheme base inject_css 1 replace_colors 1 | Out-Null
        & $exe apply | Out-Null
    }
    if ($LASTEXITCODE -ne 0) { Log "Spotify: spicetify failed. Run 'spicetify backup apply' in PowerShell once." }
}

# ---------------------------------------------------------------- Discord (Vencord / Vesktop)
# Writes yasb.theme.css into the Vencord themes folder. Vencord reloads it by itself.
# You only have to switch it on once: Discord > Settings > Vencord > Themes > turn on "yasb.theme.css".
function Apply-Discord($theme) {
    $c      = $theme.C
    $dark   = (Luma $c.background) -lt 128
    $bg     = $c.background
    $side   = Mix $c.background $c.background2 0.35
    $raised = Mix $c.background $c.background2 0.6
    # Discord uses the exact colours from your theme table (no darker or lighter mixes)
    $hi     = $c.background2
    $side   = $c.background
    $raised = $c.background2
    $lowest = $c.background
    $text   = $c.text
    $muted  = $c.subtext
    $faint  = $c.subtext
    $acc    = $c.accent
    $notif  = $c.text   # color of the notification badges (change to $c.accent if you prefer)
    $accHi  = Mix $c.accent $c.text 0.18
    $blue   = $c.text   # Discord's blue (buttons, sliders, radio dots) becomes the text color
    $blueHi = $c.hover   # hover color of the blue things (the theme's hover color)
    $blueLo = Mix $c.text $c.background 0.30
    $accLo  = Mix $c.accent $c.background 0.20
    $accTxt = $c.accentText
    $border = $c.border
    if ($dark) { $red = Hsl2Hex 355 0.55 0.66 } else { $red = Hsl2Hex 355 0.60 0.40 }
    $mention = Mix $c.background $c.accent 0.22

    $css = @"
/**
 * @name YASB
 * @author switch-theme.ps1
 * @description Follows the YASB theme ($($theme.Name)). Rewritten on every switch, do not edit.
 * @version 1.0.0
 */
:root,
.theme-dark, .theme-light, .theme-darker, .theme-midnight,
.visual-refresh, .visual-refresh.theme-dark, .visual-refresh.theme-light {
  /* surfaces (new Discord names) */
  --background-base-lowest: $lowest !important;
  --background-base-lower: $side !important;
  --background-base-low: $side !important;
  --background-surface-high: $raised !important;
  --background-surface-higher: $hi !important;
  --background-surface-highest: $hi !important;
  --chat-background-default: $bg !important;
  --bg-base-primary: $bg !important;
  --bg-base-secondary: $side !important;
  --bg-base-tertiary: $lowest !important;
  --bg-overlay-chat: $bg !important;
  --bg-overlay-app-frame: $lowest !important;

  /* surfaces (older names, still used in places) */
  --background-primary: $bg !important;
  --background-secondary: $side !important;
  --background-secondary-alt: $raised !important;
  --background-tertiary: $lowest !important;
  --background-floating: $raised !important;
  --background-accent: $hi !important;
  --channeltextarea-background: $raised !important;
  --input-background: $lowest !important;
  --deprecated-card-bg: $raised !important;
  --deprecated-store-bg: $bg !important;

  /* hover / selected rows */
  --background-modifier-hover: ${acc}1a !important;
  --background-modifier-active: ${acc}26 !important;
  --background-modifier-selected: ${acc}33 !important;
  --background-modifier-accent: $border !important;
  --border-subtle: $border !important;
  --border-strong: $border !important;

  /* text */
  --text-default: $text !important;
  --text-normal: $text !important;
  --text-strong: $text !important;
  --header-primary: $text !important;
  --header-secondary: $muted !important;
  --text-muted: $muted !important;
  --text-subtle: $faint !important;
  --text-primary: $text !important;
  --text-secondary: $muted !important;
  --text-tertiary: $faint !important;
  --text-feedback-neutral: $text !important;
  --interactive-text-default: $muted !important;
  --interactive-text-hover: $text !important;
  --interactive-text-active: $text !important;
  --interactive-icon-default: $muted !important;
  --interactive-icon-hover: $text !important;
  --interactive-icon-active: $text !important;
  --header-tertiary: $muted !important;
  --channel-icon: $muted !important;
  --channels-default: $muted !important;
  --text-brand: $acc !important;
  --channels-default: $muted !important;
  --interactive-normal: $muted !important;
  --interactive-hover: $text !important;
  --interactive-active: $text !important;
  --interactive-muted: $faint !important;
  --text-link: $acc !important;
  --mention-foreground: $acc !important;
  --mention-background: $mention !important;

  /* accent (buttons, switches, sliders, radio dots): the text color of the theme */
  --brand-experiment: $blue !important;
  --brand-experiment-560: $blueHi !important;
  --brand-experiment-600: $blueLo !important;
  --brand-360: $blue !important;
  --brand-400: $blue !important;
  --brand-500: $blue !important;
  --brand-530: $blueHi !important;
  --brand-560: $blueHi !important;
  --brand-600: $blueLo !important;
  --brand-630: $blueLo !important;
  --bg-brand: $blue !important;
  --bg-brand-hover: $blueHi !important;
  --border-brand: $blue !important;
  --text-brand: $blue !important;
  --button-filled-brand-background: $blue !important;
  --button-filled-brand-background-hover: $blueHi !important;
  --button-filled-brand-background-active: $blueLo !important;
  --button-filled-brand-text: $bg !important;
  --button-filled-brand-border: $blue !important;
  --button-outline-brand-border: $blue !important;
  --button-outline-brand-text: $blue !important;
  --button-secondary-background: $raised !important;
  --control-brand-foreground: $blue !important;
  --control-brand-foreground-new: $blue !important;
  --control-connected-foreground: $blue !important;
  --interactive-text-brand: $blue !important;
  --radio-border-selected: $blue !important;
  --slider-fill: $blue !important;
  --white: $accTxt !important;

  /* scrollbars */
  --scrollbar-thin-thumb: ${acc}66 !important;
  --scrollbar-thin-track: transparent !important;
  --scrollbar-auto-thumb: ${acc}66 !important;
  --scrollbar-auto-track: transparent !important;

  /* warnings */
  --status-danger: $red !important;
  --button-danger-background: $red !important;
}
/* the voice / stream stage is painted black by Discord */
[class*="callContainer"], [class*="gridContainer"] { background-color: $bg !important; }
::selection { background: ${acc}66; }
/* blue buttons, sliders, radio dots and switches that still use Discord's own blue */
button[class*="colorBrand"], [class*="lookFilled"][class*="colorBrand"] {
  background-color: $blue !important;
  color: $bg !important;
}
[class*="barFill"], [class*="grabber"][class*="active"], [class*="bar_"][class*="fill"] { background-color: $blue !important; }
[class*="radioIconForeground"], [class*="radioBar"][class*="selected"] [class*="radioIcon"] { color: $blue !important; fill: $blue !important; }
[class*="checked"][class*="switch"], [class*="container"][class*="checked"] { background-color: $blue !important; }
/* hover: the button turns to the theme hover color with the normal text color */
button[class*="colorBrand"]:hover, [class*="lookFilled"][class*="colorBrand"]:hover,
[class*="controlButton"]:hover, [class*="buttonWrapper"] button:hover, [class*="actionButtons"] button:hover {
  background-color: $blueHi !important;
  color: $text !important;
}
button[class*="colorBrand"]:hover *, [class*="controlButton"]:hover *, [class*="actionButtons"] button:hover * { color: $text !important; fill: $text !important; }
/* disconnect / danger buttons stay red */
html body [aria-label="Disconnect"], html body [aria-label="Leave Call"], html body [aria-label="Leave Voice Channel"], html body [aria-label*="Disconnect"],
html body button[class*="colorRed"], html body button[class*="colorDanger"], html body [class*="lookFilled"][class*="colorRed"], html body [class*="lookFilled"][class*="colorDanger"] {
  background-color: $red !important;
  color: $bg !important;
}
/* notification badges (unread counts, mentions) use the second color of the theme */
[class*="numberBadge"], [class*="lowerBadge"], [class*="unreadMentionsBar"], [class*="mentionsBadge"], [class*="badge_"] {
  background-color: $notif !important;
  color: $bg !important;
}
[class*="numberBadge"] *, [class*="mentionsBadge"] * { color: $bg !important; }
/* channel, server and member names */
[class*="channelName"], [class*="name_"], [class*="username"], [class*="title_"], [class*="headerText"], [class*="guildName"] {
  color: $text !important;
}
"@

    $dirs = @()
    if (Test-Path (Join-Path $env:APPDATA "Vencord")) { $dirs += (Join-Path $env:APPDATA "Vencord\themes") }
    if (Test-Path (Join-Path $env:APPDATA "vesktop")) { $dirs += (Join-Path $env:APPDATA "vesktop\themes") }
    if ($dirs.Count -eq 0) { Log "Discord: no Vencord or Vesktop folder in $env:APPDATA"; return }
    foreach ($d in $dirs) {
        if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
        [System.IO.File]::WriteAllText((Join-Path $d "yasb.theme.css"), $css, $utf8)
    }
}

# ---------------------------------------------------------------- RustCord
# RustCord uses the file Apply-Discord writes (%AppData%\Vencord\themes\yasb.theme.css). Load that file once in
# RustCord > Settings > Themes. The restart below is only there in case RustCord does not re-read the file by itself.
function Apply-RustCord($theme) {
    if (-not $RustCordRestart) { return }
    $p = Get-Process -Name "rustcord" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $p -or -not $p.Path) { return }
    $exe = $p.Path
    Stop-Process -Name "rustcord" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    Start-Process -FilePath $exe
}

# ---------------------------------------------------------------- Kairos (instant replay)
# Kairos keeps its colours in %AppData%\Kairos\settings.json:  "appearance": { "theme", "first", "second" }
# first = accent, second = background. Kairos reads the file when it starts, so quit Kairos from its tray icon
# and open it again to see the change. Close the Kairos settings window before you switch, or it can write its old colours back.
function Apply-Kairos($theme) {
    $file = Join-Path $env:APPDATA "Kairos\settings.json"
    if (-not (Test-Path -LiteralPath $file)) { Log "Kairos: $file not found"; return }
    $t = [System.IO.File]::ReadAllText($file, $utf8)
    if ($t.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
    if (-not (Test-Path -LiteralPath "$file.yasb.bak")) { Copy-Item -LiteralPath $file "$file.yasb.bak" }

    $obj = '"appearance": {' + $nl + '    "theme": "custom",' + $nl + '    "first": "' + $theme.C.accent + '",' + $nl + '    "second": "' + $theme.C.background + '"' + $nl + '  }'
    $m = [regex]::Match($t, '(?i)"appearance"\s*:\s*\{[^{}]*\}')
    if ($m.Success) {
        $new = $t.Substring(0, $m.Index) + $obj + $t.Substring($m.Index + $m.Length)
    }
    else {
        $r = [regex]::Match($t, '\{')
        if (-not $r.Success) { Log "Kairos: settings.json is not JSON, left alone"; return }
        $new = $t.Substring(0, $r.Index + 1) + $nl + '  ' + $obj + ',' + $t.Substring($r.Index + 1)
    }
    if ($new -ne $t) { [System.IO.File]::WriteAllText($file, $new, $utf8) }
}

# ---------------------------------------------------------------- OpenMouse Desktop
# OpenMouse reads CSS themes from %AppData%\openmouse\themes\<id>.css and the chosen one from "custom_theme" in
# %AppData%\openmouse\settings.json. We write themes\yasb.css, set custom_theme to "yasb" and clear the "accent"
# override (otherwise it beats the theme accent). Close OpenMouse before you switch (it writes settings.json when it
# closes and would put the old values back), then open it again.
function Apply-OpenMouse($theme) {
    $c    = $theme.C
    $mode = "dark"
    if ((Luma $c.background) -ge 128) { $mode = "light" }
    $css = @"
/* @name: YASB
 * @author: switch-theme.ps1
 * @version: 1.0.0
 * @description: Follows the YASB theme ($($theme.Name)). Rewritten on every switch, do not edit.
 * @mode: $mode
 */
:root {
  --bg: $($c.background);
  --sidebar: $($c.background);
  --muted: $($c.background2);
  --border: $($c.border);
  --fg: $($c.text);
  --muted-fg: $($c.subtext);
  --accent: $($c.accent);
  --accent-fg: $($c.accentText);
  --danger: $($c.accent);
}
"@
    $dir = Join-Path $env:APPDATA "openmouse"
    $themeDir = Join-Path $dir "themes"
    if (-not (Test-Path -LiteralPath $themeDir)) { New-Item -ItemType Directory -Path $themeDir -Force | Out-Null }
    [System.IO.File]::WriteAllText((Join-Path $themeDir "yasb.css"), $css, $utf8)

    $file = Join-Path $dir "settings.json"
    if (-not (Test-Path -LiteralPath $file)) {
        [System.IO.File]::WriteAllText($file, "{`n  `"custom_theme`": `"yasb`"`n}`n", $utf8)
        return
    }
    if (Get-Process -Name "openmouse*" -ErrorAction SilentlyContinue) { Log "OpenMouse is running: close it and switch again, or it will keep its old colors" }
    $t = [System.IO.File]::ReadAllText($file, $utf8)
    if (-not (Test-Path -LiteralPath "$file.yasb.bak")) { Copy-Item -LiteralPath $file "$file.yasb.bak" }
    if ($t.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
    $ct = '"custom_theme": "yasb"'
    if ($t -match '"custom_theme"\s*:\s*(null|"[^"]*")') {
        $t = [regex]::Replace($t, '"custom_theme"\s*:\s*(null|"[^"]*")', $ct)
    } else {
        $i = $t.IndexOf('{')
        if ($i -lt 0) { throw "settings.json has no { in it" }
        $t = $t.Substring(0, $i + 1) + $nl + '  ' + $ct + ',' + $t.Substring($i + 1)
    }
    $t = [regex]::Replace($t, '"accent"\s*:\s*(null|\[[^\]]*\])', '"accent": null')
    [System.IO.File]::WriteAllText($file, $t, $utf8)
}

# ---------------------------------------------------------------- Nilesoft Shell (context menu)
# Rewrites <Nilesoft Shell>\imports\theme.nss with the theme colors (your first theme.nss is saved as theme.nss.yasb.bak).
# Nilesoft Shell normally lives in C:\Program Files, where a normal user cannot write. Fix it once (admin PowerShell):
#   icacls "C:\Program Files\Nilesoft Shell\imports" /grant "$env:USERNAME:(OI)(CI)M"
# Shell reloads its config by itself; if the menu keeps the old colors, Shift+right-click the taskbar > Shell > Exit Explorer.
function Find-NilesoftImports {
    if ($NilesoftDir) { $d = $NilesoftDir; if (Test-Path -LiteralPath (Join-Path $d "imports")) { $d = Join-Path $d "imports" }; if (Test-Path -LiteralPath $d) { return $d } }
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA, (Join-Path $env:LOCALAPPDATA "Programs"), (Join-Path $env:USERPROFILE "scoop\apps\nilesoft-shell\current")) | Where-Object { $_ }
    foreach ($r in $roots) {
        foreach ($n in @("Nilesoft Shell", "")) {
            $d = if ($n) { Join-Path $r (Join-Path $n "imports") } else { Join-Path $r "imports" }
            if ((Test-Path -LiteralPath (Join-Path $d "theme.nss")) -or (Test-Path -LiteralPath (Join-Path $d "..\shell.nss"))) { return $d }
        }
    }
    return $null
}
function Apply-Nilesoft($theme) {
    $c = $theme.C
    $dir = Find-NilesoftImports
    if (-not $dir) { Log "Nilesoft Shell: imports folder not found (set `$NilesoftDir at the top of the script)"; return }
    $nss = @"
// Written by switch-theme.ps1 (theme: $($theme.Name)). Rewritten on every switch, do not edit.
theme
{
	name = "modern"

	view = view.small

	background
	{
		color = $($c.background)
		opacity = 100
		// effect = 2
	}

	item
	{
		opacity = 100
		radius = 15
		prefix = 1

		text
		{
			normal = $($c.text)
			select = $($c.text)
			normal-disabled = $($c.subtext)
			select-disabled = $($c.subtext)
		}

		back
		{
			select = $($c.hover)
			select-disabled = $($c.hover)
		}
	}

	font
	{
		size = 20
		name = "GoMono Nerd Font"
		weight = 1
		italic = 0
	}

	border
	{
		enabled = true
		size = 1
		color = $($c.border)
		opacity = 100
		radius = 15
	}

	shadow
	{
		enabled = true
		size = 5
		opacity = 5
		color = #11111b
	}

	separator
	{
		size = 1
		color = $($c.background)
	}

	symbol
	{
		normal = $($c.text)
		select = $($c.text)
		normal-disabled = $($c.subtext)
		select-disabled = $($c.subtext)
	}

	image
	{
		enabled = false
		color = [$($c.text), $($c.text), $($c.text)]
	}
}
"@
    $file = Join-Path $dir "theme.nss"
    try {
        if ((Test-Path -LiteralPath $file) -and -not (Test-Path -LiteralPath "$file.yasb.bak")) { Copy-Item -LiteralPath $file "$file.yasb.bak" }
        [System.IO.File]::WriteAllText($file, $nss, $utf8)
    } catch [System.UnauthorizedAccessException] {
        Log "Nilesoft Shell: no permission to write $file. Run once in an ADMIN PowerShell:  icacls `"$dir`" /grant `"$env:USERNAME`:(OI)(CI)M"
    }
}

# ---------------------------------------------------------------- Windhawk mods (taskbar / notification center / start menu stylers)
# Windhawk keeps each mod's settings in the registry: HKLM\SOFTWARE\Windhawk\Engine\Mods\<mod-id>\Settings.
# The colors are chosen by the NAME of the setting (Text, SubText, BG, BG2, Border, accent, TextFillColorPrimary, ...), so a
# text color can never end up as a background. The name list is $byName below; "switch-theme.ps1 windhawk" prints every
# color setting if you add a mod. Colors with transparency (#aarrggbb) and settings with names not in the list are left alone.
# Writing to HKLM needs admin rights: run ONCE in an admin PowerShell:
#   $k='HKLM:\SOFTWARE\Windhawk\Engine\Mods'; $a=Get-Acl $k; $r=New-Object Security.AccessControl.RegistryAccessRule($env:USERNAME,'FullControl','ContainerInherit,ObjectInherit','None','Allow'); $a.AddAccessRule($r); Set-Acl $k $a
# Changed mods are told to reload through SettingsChangeTime, so the Start menu is not force-closed.
# The taskbar styler lives inside Explorer: if its colors need an Explorer restart, set $RestartExplorerForWindhawk = $true at the top. "switch-theme.ps1 windhawk" prints every color setting (for troubleshooting).
function Apply-Windhawk($theme) {
    $c  = $theme.C
    $bg = [string]$c.background
    if ((Luma $bg) -lt 140) { $deep = Mix $bg '#000000' 0.2 } else { $deep = Mix $bg '#000000' 0.06 }
    $sub = Ensure-Contrast ([string]$c.subtext) $bg 3.5 ([string]$c.text)
    $mid = Mix $bg ([string]$c.background2) 0.35
    $ctl = Mix $bg ([string]$c.background2) 0.45
    # setting name -> color of the new theme
    $byName = @{
        'bg' = $bg; 'mbg' = $bg; 'CommonBgBrush' = $bg
        'bgDark' = $deep
        'BG2' = $mid
        'Text' = [string]$c.text; 'Text2' = [string]$c.text; 'TextFillColorPrimary' = [string]$c.text
        'SubText' = $sub
        'Border' = [string]$c.border; 'bb' = [string]$c.border; 'BorderBrush' = [string]$c.border; 'DividerStrokeColorDefault' = [string]$c.border
        'accent' = [string]$c.accent; 'AccentFillColorDefault' = [string]$c.accent; 'SystemAccentColor' = [string]$c.accent
        'SolidBackgroundFillColorBase' = $deep
        'SolidBackgroundFillColorSecondary' = $bg; 'SolidBackgroundFillColorTertiary' = $bg
        'LayerFillColorDefault' = $bg; 'CardBackgroundFillColorDefault' = $bg
        'ControlFillColorDefault' = $ctl
    }
    $base = "HKLM:\SOFTWARE\Windhawk\Engine\Mods"
    if (-not (Test-Path -LiteralPath $base)) { Log "Windhawk: registry key not found ($base). Is Windhawk installed in portable mode?"; return }
    $changed = 0
    $orig = [ordered]@{}
    $skipped = @()
    foreach ($mod in @(Get-ChildItem -LiteralPath $base -ErrorAction SilentlyContinue)) {
        $sk = Join-Path $mod.PSPath "Settings"
        if (-not (Test-Path -LiteralPath $sk)) { continue }
        $key = Get-Item -LiteralPath $sk
        $before = $changed
        foreach ($name in @($key.GetValueNames())) {
            $v = $key.GetValue($name)
            if ($v -isnot [string]) { continue }
            # only plain "Name = #rrggbb" settings
            $m = [regex]::Match($v, '^(\s*([A-Za-z][A-Za-z0-9_]*)\s*:?=\s*)#[0-9a-fA-F]{6}(\s*)$')
            if (-not $m.Success) { continue }
            $prop = $m.Groups[2].Value
            if ($mod.PSChildName -eq 'windows-11-settings-styler' -and $prop -eq 'SolidBackgroundFillColorBase') { $col = $bg }
            elseif ($byName.ContainsKey($prop)) { $col = [string]$byName[$prop] }
            else { $skipped += "$($mod.PSChildName): $prop"; continue }
            $new = $m.Groups[1].Value + $col + $m.Groups[3].Value
            if ($new -cne $v) {
                $orig["$($mod.PSChildName)|$name"] = $v
                try { Set-ItemProperty -LiteralPath $sk -Name $name -Value $new -ErrorAction Stop; $changed++ }
                catch {
                    # no permission yet: ask for admin ONCE (a Windows prompt appears), give your user access, then try again
                    if ($script:WindhawkElevTried) { Log "Windhawk: no permission to write $sk"; return }
                    $script:WindhawkElevTried = $true
                    $cmd = "`$k='HKLM:\SOFTWARE\Windhawk\Engine\Mods'; `$a=Get-Acl `$k; `$r=New-Object Security.AccessControl.RegistryAccessRule('$env:USERNAME','FullControl','ContainerInherit,ObjectInherit','None','Allow'); `$a.AddAccessRule(`$r); Set-Acl `$k `$a"
                    try { Start-Process -FilePath powershell.exe -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $cmd }
                    catch { Log "Windhawk: admin permission was not given"; return }
                    try { Set-ItemProperty -LiteralPath $sk -Name $name -Value $new -ErrorAction Stop; $changed++ }
                    catch { Log "Windhawk: still no permission to write $sk"; return }
                }
            }
        }
        if ($changed -gt $before) {
            # tells Windhawk to reload this mod's settings, so no process has to be closed
            $stamp = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            try { Set-ItemProperty -LiteralPath $mod.PSPath -Name SettingsChangeTime -Value $stamp -Type DWord -ErrorAction Stop }
            catch { Log "Windhawk: could not signal $($mod.PSChildName): $_" }
        }
    }
    # one-time copy of the colors as they were before this script touched them
    $bak = Join-Path $PSScriptRoot "windhawk-backup.json"
    if ($orig.Count -gt 0 -and -not (Test-Path -LiteralPath $bak)) {
        try { [System.IO.File]::WriteAllText($bak, ($orig | ConvertTo-Json), $utf8) } catch { }
    }
    if ($skipped.Count -gt 0) { Log ("Windhawk: left alone (name not in the list): " + (($skipped | Select-Object -Unique) -join ', ')) }
    $script:WindhawkChanged = $changed
    Log "Windhawk: $changed color setting(s) updated"
}

# Optional Explorer restart, only if $RestartExplorerForWindhawk is $true.
function Restart-ShellForWindhawk {
    if (-not $script:WindhawkChanged -or $script:WindhawkChanged -lt 1) { return }
    if (-not $RestartExplorerForWindhawk) { return }
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    # Windows starts Explorer again by itself; if it has not after ~5 seconds, start it
    for ($i = 0; $i -lt 10; $i++) {
        Start-Sleep -Milliseconds 500
        if (Get-Process -Name explorer -ErrorAction SilentlyContinue) { break }
    }
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
}

# ---------------------------------------------------------------- Telegram Desktop
# Every switch rewrites  <this folder>\telegram\yasb.tdesktop-theme  (all the colors + a solid chat background).
# Telegram reads a theme file again each time it starts, so:
#   ONE-TIME setup: run  switch-theme.ps1 telegram  (or double-click telegram\yasb.tdesktop-theme). Telegram shows a theme
#   preview: "Apply this theme", then "Keep changes". Other ways: Settings > Chat Settings > the three dots > "Create new theme" >
#   "Import existing theme" (pick telegram\yasb.tdesktop-palette), or Settings > Chat background > "Choose from file".
#   After that, a theme switch only rewrites the file; Telegram shows the new colors the next time it starts.
#   $TelegramRestart = $true lets the script close Telegram and open it again for you (it ends a running call).
function OnColor([string]$hex) {
    if ((Luma $hex) -gt 150) { return '#000000' }
    return '#ffffff'
}

# fg if it is readable on bg (contrast >= min), else the fallback, else black/white
function Ensure-Contrast([string]$fg, [string]$bg, [double]$min, [string]$fallback) {
    if ((Contrast $fg $bg) -ge $min) { return $fg }
    if ((Contrast $fallback $bg) -ge $min) { return $fallback }
    return (OnColor $bg)
}

# switch-theme.ps1 telegram : hands the theme file to Telegram, which shows its theme preview. Click "Apply this theme", then "Keep changes".
function Open-TelegramTheme {
    $file = Join-Path $PSScriptRoot "telegram\yasb.tdesktop-theme"
    if (-not (Test-Path -LiteralPath $file)) { Apply-Telegram $themes[(Get-CurrentIndex)] }
    try { Start-Process -FilePath $file }
    catch {
        $exe = (Get-Process -Name Telegram -ErrorAction SilentlyContinue | Select-Object -First 1).Path
        if (-not $exe) { $exe = Join-Path $env:APPDATA "Telegram Desktop\Telegram.exe" }
        Start-Process -FilePath $exe -ArgumentList '--', $file
    }
}

function Apply-Telegram($theme) {
    $c  = $theme.C
    $bg = [string]$c.background
    $tx = [string]$c.text
    $acc = [string]$c.accent
    $dark = ((Luma $bg) -lt 140)
    if ($dark) { $toward = '#000000' } else { $toward = '#ffffff' }

    $sub  = Ensure-Contrast ([string]$c.subtext) $bg 3.5 (Mix $tx $bg 0.3)
    $accT = Ensure-Contrast $acc $bg 3.0 $tx                                   # accent used as text / icon color
    $acTx = Ensure-Contrast ([string]$c.accentText) $acc 4.5 (OnColor $acc)    # text on an accent-filled button
    # red for errors / "delete": the theme's flash color when it is really red, else a normal red
    $red = [string]$c.redFlash
    $rgb = Hex2Rgb $red
    if (-not (($rgb[0] -gt $rgb[1] + 30) -and ($rgb[0] -gt $rgb[2] + 30))) {
        if ($dark) { $red = '#f2676d' } else { $red = '#c62828' }
    }
    $red = Ensure-Contrast $red $bg 3.0 $tx
    if ($dark) { $green = '#7bc862' } else { $green = '#2e7d32' }

    $chat  = Mix $bg $toward 0.25                 # chat area
    $inBg  = Mix $bg $tx 0.10                     # incoming bubble
    $outBg = Mix $bg $acc 0.35                    # outgoing bubble
    $outTx = Ensure-Contrast $tx $outBg 4.5 (OnColor $outBg)
    $svc   = Mix $chat $tx 0.14                   # date pills
    $muted = Mix $bg $tx 0.35                     # muted-chat badge
    $vals = @{
        bg = $bg; tx = $tx; sub = $sub; acc = $acc; accT = $accT; acTx = $acTx; red = $red; green = $green
        over = (Mix $bg $tx 0.08); ripple = (Mix $bg $tx 0.16); line = (Mix $bg $tx 0.14)
        input = (Mix $bg $tx 0.07); inBorder = (Mix $bg $tx 0.35); disabled = (Mix $sub $bg 0.5)
        accOver = (Mix $acc $acTx 0.15); accRip = (Mix $acc $acTx 0.3)
        redBg = (Mix $bg $red 0.12); redRip = (Mix $bg $red 0.22)
        sb = (Mix $bg $tx 0.30); sbOver = (Mix $bg $tx 0.45); sbBg = (Mix $bg $tx 0.06); sbBgOver = (Mix $bg $tx 0.10)
        chat = $chat; inBg = $inBg; inSel = (Mix $inBg $acc 0.25); outBg = $outBg; outSel = (Mix $outBg $acc 0.25)
        outTx = $outTx; outSub = (Ensure-Contrast (Mix $outTx $outBg 0.35) $outBg 3.5 $outTx)
        inAcc = (Ensure-Contrast $acc $inBg 3.0 $tx); outAcc = (Ensure-Contrast $acc $outBg 3.0 $outTx)
        wfIn = (Mix $inBg $tx 0.30); wfOut = (Mix $outBg $outTx 0.30)
        svc = $svc; svcSel = (Mix $svc $acc 0.3); muted = $muted; mutedFg = (OnColor $muted)
        seen = (Ensure-Contrast $acc $outBg 3.0 $outTx); fillBg = $chat
    }
    $tpl = @'
// YASB theme - written by switch-theme.ps1 on every switch (do not edit)
windowBg: {bg};
windowFg: {tx};
windowBgOver: {over};
windowBgRipple: {ripple};
windowFgOver: {tx};
windowBgActive: {acc};
windowFgActive: {acTx};
windowActiveTextFg: {accT};
windowShadowFg: #000000;
windowShadowFgFallback: #000000;
windowSubTextFg: {sub};
windowSubTextFgOver: {sub};
windowBoldFg: {tx};
windowBoldFgOver: {tx};
shadowFg: #00000018;
slideFadeOutBg: #00000040;
slideFadeOutShadowFg: #000000;
imageBg: #000000;
imageBgTransparent: #ffffff;
activeButtonBg: {acc};
activeButtonBgOver: {accOver};
activeButtonBgRipple: {accRip};
activeButtonFg: {acTx};
activeButtonFgOver: {acTx};
activeButtonSecondaryFg: {acTx};
activeButtonSecondaryFgOver: {acTx};
activeLineFg: {accT};
activeLineFgError: {red};
lightButtonBg: {bg};
lightButtonBgOver: {over};
lightButtonBgRipple: {ripple};
lightButtonFg: {accT};
lightButtonFgOver: {accT};
attentionButtonFg: {red};
attentionButtonFgOver: {red};
attentionButtonBgOver: {redBg};
attentionButtonBgRipple: {redRip};
outlineButtonBg: {bg};
outlineButtonBgOver: {over};
outlineButtonBgRipple: {ripple};
outlineButtonOutlineFg: {accT};
menuBg: {bg};
menuBgOver: {over};
menuBgRipple: {ripple};
menuIconFg: {sub};
menuIconFgOver: {tx};
menuSubmenuArrowFg: {sub};
menuFgDisabled: {disabled};
menuSeparatorFg: {line};
scrollBarBg: {sb};
scrollBarBgOver: {sbOver};
scrollBg: {sbBg};
scrollBgOver: {sbBgOver};
smallCloseIconFg: {sub};
smallCloseIconFgOver: {tx};
radialFg: {accT};
radialBg: {line};
placeholderFg: {sub};
placeholderFgActive: {disabled};
inputBorderFg: {inBorder};
filterInputBorderFg: {accT};
filterInputInactiveBg: {input};
checkboxFg: {inBorder};
sliderBgInactive: {line};
sliderBgActive: {accT};
tooltipBg: {inBg};
tooltipFg: {tx};
tooltipBorderFg: {line};
toastBg: {inBg};
toastFg: {tx};
titleBg: {bg};
titleBgActive: {bg};
titleShadow: {line};
titleFg: {sub};
titleFgActive: {tx};
titleButtonBg: {bg};
titleButtonFg: {sub};
titleButtonBgOver: {over};
titleButtonFgOver: {tx};
titleButtonBgActive: {bg};
titleButtonFgActive: {sub};
titleButtonBgActiveOver: {over};
titleButtonFgActiveOver: {tx};
titleButtonCloseBg: {bg};
titleButtonCloseFg: {sub};
titleButtonCloseBgOver: {red};
titleButtonCloseFgOver: #ffffff;
titleButtonCloseBgActive: {bg};
titleButtonCloseFgActive: {sub};
titleButtonCloseBgActiveOver: {red};
titleButtonCloseFgActiveOver: #ffffff;
trayCounterBg: {red};
trayCounterBgMute: {muted};
trayCounterFg: #ffffff;
layerBg: #00000080;
cancelIconFg: {sub};
cancelIconFgOver: {tx};
boxBg: {bg};
boxTextFg: {tx};
boxTextFgGood: {green};
boxTextFgError: {red};
boxTitleFg: {tx};
boxTitleAdditionalFg: {sub};
boxTitleCloseFg: {sub};
boxTitleCloseFgOver: {tx};
boxSearchBg: {input};
boxSearchCancelIconFg: {sub};
boxSearchCancelIconFgOver: {tx};
membersAboutLimitFg: {sub};
contactsBg: {bg};
contactsBgOver: {over};
contactsNameFg: {tx};
contactsStatusFg: {sub};
contactsStatusFgOver: {sub};
contactsStatusFgOnline: {accT};
dialogsBg: {bg};
dialogsNameFg: {tx};
dialogsChatIconFg: {sub};
dialogsDateFg: {sub};
dialogsTextFg: {sub};
dialogsTextFgService: {accT};
dialogsDraftFg: {red};
dialogsVerifiedIconBg: {acc};
dialogsVerifiedIconFg: {acTx};
dialogsSendingIconFg: {sub};
dialogsSentIconFg: {accT};
dialogsUnreadBg: {acc};
dialogsUnreadBgMuted: {muted};
dialogsUnreadFg: {acTx};
dialogsBgOver: {over};
dialogsNameFgOver: {tx};
dialogsChatIconFgOver: {sub};
dialogsDateFgOver: {sub};
dialogsTextFgOver: {sub};
dialogsTextFgServiceOver: {accT};
dialogsDraftFgOver: {red};
dialogsVerifiedIconBgOver: {acc};
dialogsVerifiedIconFgOver: {acTx};
dialogsSendingIconFgOver: {sub};
dialogsSentIconFgOver: {accT};
dialogsUnreadBgOver: {acc};
dialogsUnreadBgMutedOver: {muted};
dialogsUnreadFgOver: {acTx};
dialogsBgActive: {acc};
dialogsNameFgActive: {acTx};
dialogsChatIconFgActive: {acTx};
dialogsDateFgActive: {acTx};
dialogsTextFgActive: {acTx};
dialogsTextFgServiceActive: {acTx};
dialogsDraftFgActive: {acTx};
dialogsVerifiedIconBgActive: {acTx};
dialogsVerifiedIconFgActive: {acc};
dialogsSendingIconFgActive: {acTx};
dialogsSentIconFgActive: {acTx};
dialogsUnreadBgActive: {acTx};
dialogsUnreadBgMutedActive: {acTx};
dialogsUnreadFgActive: {acc};
dialogsForwardBg: {acc};
dialogsForwardFg: {acTx};
dialogsMenuIconFg: {sub};
dialogsMenuIconFgOver: {tx};
searchedBarBg: {input};
searchedBarFg: {sub};
topBarBg: {bg};
mainMenuBg: {bg};
mainMenuCoverBg: {acc};
mainMenuCoverFg: {acTx};
emojiPanBg: {bg};
emojiPanCategories: {input};
emojiPanHeaderBg: {bg};
emojiPanHeaderFg: {sub};
stickerPreviewBg: #000000b0;
historyTextInFg: {tx};
historyTextOutFg: {outTx};
historyCaptionInFg: {tx};
historyCaptionOutFg: {outTx};
msgInBg: {inBg};
msgInBgSelected: {inSel};
msgOutBg: {outBg};
msgOutBgSelected: {outSel};
msgInShadow: #00000020;
msgInShadowSelected: #00000020;
msgOutShadow: #00000020;
msgOutShadowSelected: #00000020;
msgSelectOverlay: {acc}33;
msgStickerOverlay: {acc}66;
msgInServiceFg: {inAcc};
msgInServiceFgSelected: {inAcc};
msgOutServiceFg: {outAcc};
msgOutServiceFgSelected: {outAcc};
msgServiceFg: {tx};
msgServiceBg: {svc};
msgServiceBgSelected: {svcSel};
msgDateImgFg: #ffffff;
msgDateImgBg: #00000060;
msgDateImgBgOver: #00000080;
msgDateImgBgSelected: #00000080;
msgInDateFg: {sub};
msgInDateFgSelected: {sub};
msgOutDateFg: {outSub};
msgOutDateFgSelected: {outSub};
msgInReplyBarColor: {inAcc};
msgInReplyBarSelColor: {inAcc};
msgOutReplyBarColor: {outAcc};
msgOutReplyBarSelColor: {outAcc};
msgImgReplyBarColor: #ffffff;
msgInMonoFg: {inAcc};
msgOutMonoFg: {outAcc};
msgWaveformInActive: {inAcc};
msgWaveformInActiveSelected: {inAcc};
msgWaveformInInactive: {wfIn};
msgWaveformInInactiveSelected: {wfIn};
msgWaveformOutActive: {outAcc};
msgWaveformOutActiveSelected: {outAcc};
msgWaveformOutInactive: {wfOut};
msgWaveformOutInactiveSelected: {wfOut};
msgFileInBg: {inAcc};
msgFileInBgOver: {inAcc};
msgFileInBgSelected: {inAcc};
msgFileOutBg: {outAcc};
msgFileOutBgOver: {outAcc};
msgFileOutBgSelected: {outAcc};
historyFileNameInFg: {tx};
historyFileNameOutFg: {outTx};
historyFileInIconFg: {inBg};
historyFileInIconFgSelected: {inSel};
historyFileInRadialFg: {inBg};
historyFileInRadialFgSelected: {inSel};
historyFileOutIconFg: {outBg};
historyFileOutIconFgSelected: {outSel};
historyFileOutRadialFg: {outBg};
historyFileOutRadialFgSelected: {outSel};
historyOutIconFg: {outAcc};
historyOutIconFgSelected: {outAcc};
historySendingOutIconFg: {outSub};
historySendingInIconFg: {sub};
mediaInFg: {sub};
mediaInFgSelected: {sub};
mediaOutFg: {outSub};
mediaOutFgSelected: {outSub};
historyComposeAreaBg: {bg};
historyComposeAreaFg: {tx};
historyComposeAreaFgService: {sub};
historyComposeIconFg: {sub};
historyComposeIconFgOver: {accT};
historyComposeButtonBg: {bg};
historyComposeButtonBgOver: {over};
historyComposeButtonBgRipple: {ripple};
historySendIconFg: {accT};
historySendIconFgOver: {accT};
historyReplyBg: {bg};
historyReplyIconFg: {accT};
historyReplyCancelFg: {sub};
historyReplyCancelFgOver: {tx};
historyPinnedBg: {bg};
historyForwardChooseBg: #00000060;
historyForwardChooseFg: #ffffff;
historyScrollBarBg: {sb};
historyScrollBarBgOver: {sbOver};
historyScrollBg: {sbBg};
historyScrollBgOver: {sbBgOver};
historyToDownBg: {bg};
historyToDownBgOver: {over};
historyToDownBgRipple: {ripple};
historyToDownFg: {sub};
historyToDownFgOver: {accT};
historyToDownShadow: #00000040;
historyUnreadBarBg: {svc};
historyUnreadBarBorder: {line};
historyUnreadBarFg: {accT};
historyPeerUserpicFg: #ffffff;
introBg: {bg};
introTitleFg: {tx};
introDescriptionFg: {sub};
introErrorFg: {red};
introCoverTopBg: {acc};
introCoverBottomBg: {accOver};
notificationBg: {bg};
profileVerifiedCheckBg: {acc};
profileVerifiedCheckFg: {acTx};
profileAdminStartFg: {accT};
profileStatusFgOver: {sub};
reportSpamBg: {bg};
reportSpamFg: {red};
mediaPlayerBg: {bg};
mediaPlayerActiveFg: {accT};
mediaPlayerInactiveFg: {line};
mediaPlayerDisabledFg: {sub};
'@
    # names of other people in groups: eight hues, light on dark themes and dark on light ones
    $hues = 355, 28, 275, 125, 185, 215, 320, 48
    if ($dark) { $nameL = 0.72 } else { $nameL = 0.34 }
    for ($i = 0; $i -lt 8; $i++) {
        $n = $i + 1
        $vals["peer$n"] = Hsl2Hex $hues[$i] 0.55 $nameL
        $vals["user$n"] = Hsl2Hex $hues[$i] 0.50 0.45
        $tpl += "`nhistoryPeer${n}NameFg: {peer$n};`nhistoryPeer${n}UserpicBg: {user$n};"
    }
    $text = [regex]::Replace($tpl, '\{(\w+)\}', {
        param($m)
        $k = $m.Groups[1].Value
        if ($vals.ContainsKey($k)) { return [string]$vals[$k] }
        throw "unknown placeholder $k"
    })

    $dir = Join-Path $PSScriptRoot "telegram"
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $file = Join-Path $dir "yasb.tdesktop-theme"
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.IO.Compression
    # a small solid-color picture, tiled: the chat area gets the theme color instead of Telegram's default wallpaper
    $bmp = New-Object System.Drawing.Bitmap 16, 16
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    $gfx.Clear([System.Drawing.ColorTranslator]::FromHtml($chat))
    $gfx.Dispose()
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $png = $ms.ToArray()
    $ms.Dispose()
    $colors = $utf8.GetBytes($text)

    if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force }
    $fs  = [System.IO.File]::Open($file, [System.IO.FileMode]::CreateNew)
    $zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
    $e1 = $zip.CreateEntry('colors.tdesktop-theme')
    $s1 = $e1.Open(); $s1.Write($colors, 0, $colors.Length); $s1.Dispose()
    $e2 = $zip.CreateEntry('tiled.png')
    $s2 = $e2.Open(); $s2.Write($png, 0, $png.Length); $s2.Dispose()
    $zip.Dispose()
    $fs.Dispose()
    # the same colors as plain text, for the import dialogs that want a text file instead of a zip
    [System.IO.File]::WriteAllText((Join-Path $dir "yasb-colors.tdesktop-theme"), $text, $utf8)
    [System.IO.File]::WriteAllText((Join-Path $dir "yasb.tdesktop-palette"), $text, $utf8)
    Log "Telegram: theme file written: $file"

    if ($TelegramRestart) {
        $p = Get-Process -Name Telegram -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($p) {
            $exe = $p.Path
            Stop-Process -Name Telegram -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            if ($exe -and (Test-Path -LiteralPath $exe)) { Start-Process -FilePath $exe -ArgumentList '-startintray' }
        }
    }
}

# ---------------------------------------------------------------- Steam (SpaceTheme through Millennium)
# SpaceTheme takes its colors from CSS variables in its src\css\root.css (--st-accent-1, --st-background, --st-color-1 ... 6).
# Every switch rewrites those values in root.css, and also in Millennium's own saved settings if you ever changed
# the colors in Steam > Millennium > Themes > Edit (those saved values win over root.css, so they are updated too).
# Millennium reads the colors when Steam starts: restart Steam to see a change ($SteamRestart = $true does it for you).
# The green / red / yellow / blue status colors of SpaceTheme are left alone on purpose.
function Find-SteamDir {
    if ($SteamDir -and (Test-Path -LiteralPath $SteamDir)) { return $SteamDir }
    try {
        $p = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath
        if ($p) { $p = $p -replace '/', '\'; if (Test-Path -LiteralPath $p) { return $p } }
    } catch { }
    foreach ($p in @("${env:ProgramFiles(x86)}\Steam", "$env:ProgramFiles\Steam")) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }
    return $null
}

function Find-SpaceTheme([string]$steam) {
    if ($SpaceThemeDir -and (Test-Path -LiteralPath $SpaceThemeDir)) { return $SpaceThemeDir }
    foreach ($r in @('millennium\themes', 'steamui\skins', 'ext\themes')) {
        $base = Join-Path $steam $r
        if (-not (Test-Path -LiteralPath $base)) { continue }
        foreach ($d in @(Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue)) {
            $sj = Join-Path $d.FullName 'skin.json'
            $isSpace = ($d.Name -match 'space')
            if (-not $isSpace -and (Test-Path -LiteralPath $sj)) {
                $isSpace = ([System.IO.File]::ReadAllText($sj, $utf8) -match '"name"\s*:\s*"SpaceTheme')
            }
            if ($isSpace) { return $d.FullName }
        }
    }
    return $null
}

function Get-SteamRootCss([string]$themeDir) {
    $rel = 'src\css\root.css'
    $sj = Join-Path $themeDir 'skin.json'
    if (Test-Path -LiteralPath $sj) {
        try {
            $j = [System.IO.File]::ReadAllText($sj, $utf8) | ConvertFrom-Json
            if ($j.RootColors) { $rel = ([string]$j.RootColors) -replace '/', '\' }
        } catch { }
    }
    return (Join-Path $themeDir $rel)
}

function RgbStr([string]$hex) { return ((Hex2Rgb $hex) -join ', ') }

# SpaceTheme is a dark skin with light text, so a light theme gets a dark version of its own colors
# Text colour is chosen against the panel it sits on, so labels always contrast (light on dark, dark on light).
function Pick-SteamText([string]$panel) {
    if ((Luma $panel) -lt 140) { return '#e6e8e0' }
    return '#1b1f23'
}

function Get-SteamPalette($theme) {
    $c     = $theme.C
    $page  = [string]$c.background
    $panel = Mix $page ([string]$c.text) 0.08
    $lift  = Mix $page ([string]$c.text) 0.16
    $txt   = Pick-SteamText $panel
    $acc   = Ensure-Contrast ([string]$c.accent) $panel 3.0 $txt
    $p = [ordered]@{}
    $p['--st-accent-1']   = RgbStr $acc
    $p['--st-accent-2']   = RgbStr (Mix $acc '#ffffff' 0.18)
    $p['--st-background'] = RgbStr $page
    $p['--st-color-1']    = RgbStr $panel   # surface (cards, main area), not text
    $p['--st-color-2']    = RgbStr $panel
    $p['--st-color-3']    = RgbStr $lift
    $p['--st-color-4']    = RgbStr $lift
    $p['--st-color-5']    = RgbStr (Mix $lift $acc 0.3)
    $p['--st-color-6']    = RgbStr $txt
    return $p
}

# SpaceTheme hard-codes its text colours (white, greys, black, rgba(255,255,255,x)) all over its css files, so the --st-* variables
# never reach them. Every switch goes through EVERY .css file of the theme, starting again from the untouched original
# (kept as <file>.yasb.bak), and recolours only "color:" values that are white / grey / black (not background, border ...):
#   bright (white, light grey)  -> the theme's text colour
#   mid grey                    -> a softer version of it
#   dark / black                -> the theme's text colour, but only when it would be hard to read on the panel
# Transparency is kept (rgba(255,255,255,.5) becomes the text colour at 50%). Coloured text (green, red, blue...) is left alone.
function Update-SteamOptionsText($dir, $theme) {
    $c     = $theme.C
    $page  = [string]$c.background
    $panel = Mix $page ([string]$c.text) 0.08
    $fallb = Pick-SteamText $panel
    $main  = Ensure-Contrast ([string]$c.text) $panel 4.5 $fallb
    $muted = Mix $main $panel 0.35
    if ((Contrast $muted $panel) -lt 3.0) { $muted = $main }
    $mainRgb = @(Hex2Rgb $main)
    $mutedRgb = @(Hex2Rgb $muted)

    $re = '(?i)(?<![\w-])(color\s*:\s*)(#[0-9a-f]{3,8}|white|black|rgba?\([^()]*\))(?=\s*(?:;|!|\}|$))'
    $files = @(Get-ChildItem -LiteralPath $dir -Recurse -Filter *.css -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne 'root.css' -and $_.Length -lt 3MB -and $_.FullName -notmatch '\\(node_modules|\.git)\\' })
    $changed = 0
    foreach ($fi in $files) {
        $f = $fi.FullName
        $bak = "$f.yasb.bak"
        if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $f $bak }
        $orig = [System.IO.File]::ReadAllText($bak, $utf8)
        $new = [regex]::Replace($orig, $re, {
            param($m)
            $v = $m.Groups[2].Value.Trim().ToLower()
            $a = $null
            if ($v -eq 'white') { $r = 255; $g = 255; $b = 255 }
            elseif ($v -eq 'black') { $r = 0; $g = 0; $b = 0 }
            elseif ($v.StartsWith('#')) {
                $h = $v.Substring(1)
                if ($h.Length -eq 3 -or $h.Length -eq 4) { $h = (($h.ToCharArray() | ForEach-Object { "$_$_" }) -join '') }
                if ($h.Length -ne 6 -and $h.Length -ne 8) { return $m.Value }
                $r = [Convert]::ToInt32($h.Substring(0, 2), 16)
                $g = [Convert]::ToInt32($h.Substring(2, 2), 16)
                $b = [Convert]::ToInt32($h.Substring(4, 2), 16)
                if ($h.Length -eq 8) { $a = [Math]::Round([Convert]::ToInt32($h.Substring(6, 2), 16) / 255, 2) }
            }
            else {
                $nums = @([regex]::Matches($v, '\d+(?:\.\d+)?') | ForEach-Object { [double]$_.Value })
                if ($nums.Count -lt 3) { return $m.Value }
                $r = [int]$nums[0]; $g = [int]$nums[1]; $b = [int]$nums[2]
                if ($nums.Count -ge 4) { $a = $nums[3] }
            }
            # only white / grey / black text is recoloured, coloured text stays
            $mx = [Math]::Max($r, [Math]::Max($g, $b)); $mn = [Math]::Min($r, [Math]::Min($g, $b))
            if (($mx - $mn) -gt 30) { return $m.Value }
            $lum = ($r + $g + $b) / 3
            if ($lum -ge 200) { $rgb = $mainRgb }
            elseif ($lum -ge 110) { $rgb = $mutedRgb }
            else {
                $own = ('#{0:x2}{1:x2}{2:x2}' -f $r, $g, $b)
                if ((Contrast $own $panel) -ge 3.0) { return $m.Value }
                $rgb = $mainRgb
            }
            if ($null -ne $a) { return ($m.Groups[1].Value + 'rgba(' + ($rgb -join ', ') + ', ' + $a + ')') }
            return ($m.Groups[1].Value + ('#{0:x2}{1:x2}{2:x2}' -f $rgb[0], $rgb[1], $rgb[2]))
        })
        $cur = [System.IO.File]::ReadAllText($f, $utf8)
        if ($new -ne $cur) { [System.IO.File]::WriteAllText($f, $new, $utf8); $changed++ }
    }
    Log "Steam: text colours $main / $muted written to $changed of $($files.Count) css files"
}

function Apply-Steam($theme) {
    $steam = Find-SteamDir
    if (-not $steam) { Log "Steam: folder not found (set `$SteamDir at the top of the script)"; return }
    $dir = Find-SpaceTheme $steam
    if (-not $dir) { Log "Steam: SpaceTheme folder not found under $steam (set `$SpaceThemeDir at the top of the script)"; return }
    $pal = Get-SteamPalette $theme

    # with a restart wanted, close Steam first: Millennium could write its old settings back while it is running
    $exe = $null
    if ($SteamRestart) {
        $sp = Get-Process -Name steam -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($sp -and $sp.Path) {
            $exe = $sp.Path
            Start-Process -FilePath $exe -ArgumentList '-shutdown'
            for ($i = 0; $i -lt 40; $i++) {
                Start-Sleep -Milliseconds 500
                if (-not (Get-Process -Name steam, steamwebhelper -ErrorAction SilentlyContinue)) { break }
            }
        }
    }

    # 1) the theme's own root.css
    $file = Get-SteamRootCss $dir
    if (Test-Path -LiteralPath $file) {
        $t = [System.IO.File]::ReadAllText($file, $utf8)
        if (-not (Test-Path -LiteralPath "$file.yasb.bak")) { Copy-Item -LiteralPath $file "$file.yasb.bak" }
        $new = $t
        $missing = @()
        foreach ($k in $pal.Keys) {
            $val = [string]$pal[$k]
            $re = '(?m)(' + [regex]::Escape($k) + '\s*:\s*)[^;\r\n]*(;)'
            if ([regex]::IsMatch($new, $re)) {
                $new = [regex]::Replace($new, $re, { param($m) $m.Groups[1].Value + $val + $m.Groups[2].Value })
            }
            else { $missing += $k }
        }
        if ($missing.Count -gt 0) { Log ("Steam: not found in root.css: " + ($missing -join ', ')) }
        if ($new -ne $t) { [System.IO.File]::WriteAllText($file, $new, $utf8) }
    }
    else { Log "Steam: $file not found" }
    Update-SteamOptionsText $dir $theme

    # 2) Millennium's saved settings (only exist if you changed the colors in the Millennium theme editor)
    foreach ($root in @((Join-Path $steam 'ext'), (Join-Path $steam 'millennium'), (Join-Path $env:APPDATA 'millennium'), (Join-Path $env:LOCALAPPDATA 'millennium'))) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $jsons = @(Get-ChildItem -LiteralPath $root -Filter *.json -File -Recurse -Depth 2 -ErrorAction SilentlyContinue |
            Where-Object { $_.Length -lt 4MB -and $_.FullName -notmatch '\\(themes|plugins|skins|node_modules)\\' })
        foreach ($f in $jsons) {
            try {
                $t = [System.IO.File]::ReadAllText($f.FullName, $utf8)
                if ($t -notmatch '"--st-accent-1"') { continue }
                $new = $t
                foreach ($k in $pal.Keys) {
                    $val = [string]$pal[$k]
                    $re = '("' + [regex]::Escape($k) + '"\s*:\s*")[^"]*(")'
                    $new = [regex]::Replace($new, $re, { param($m) $m.Groups[1].Value + $val + $m.Groups[2].Value })
                }
                if ($new -ne $t) {
                    if (-not (Test-Path -LiteralPath "$($f.FullName).yasb.bak")) { Copy-Item -LiteralPath $f.FullName "$($f.FullName).yasb.bak" }
                    [System.IO.File]::WriteAllText($f.FullName, $new, $utf8)
                    Log "Steam: updated saved Millennium colors in $($f.FullName)"
                }
            } catch { Log "Steam: could not edit $($f.FullName): $_" }
        }
    }

    if ($exe -and (Test-Path -LiteralPath $exe)) { Start-Process -FilePath $exe }
}

# ---------------------------------------------------------------- Windows app mode (light / dark)
# Apps set to "Use system setting" (Task Manager, Settings, Explorer...) follow this. A theme with a light background
# (brightness >= 140) turns light mode on, any other turns dark mode on. Writes HKCU only, no admin needed.
function Apply-AppMode($theme) {
    $light = ((Luma ([string]$theme.C.background)) -ge 140)
    if ($light) { $val = 1 } else { $val = 0 }
    $k = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
    if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force | Out-Null }
    $names = @('AppsUseLightTheme')
    if ($AppModeAlsoSystem) { $names += 'SystemUsesLightTheme' }
    $changed = $false
    foreach ($n in $names) {
        $cur = (Get-ItemProperty -LiteralPath $k -Name $n -ErrorAction SilentlyContinue).$n
        if ($cur -ne $val) { $changed = $true }
        Set-ItemProperty -LiteralPath $k -Name $n -Value $val -Type DWord
    }
    if (-not $changed) { return }
    # tell running apps the mode changed
    if (-not ('YasbWin.Native' -as [type])) {
        Add-Type -Namespace YasbWin -Name Native -MemberDefinition '[DllImport("user32.dll", SetLastError=true, CharSet=CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);'
    }
    $res = [UIntPtr]::Zero
    [void][YasbWin.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 3000, [ref]$res)
}

# ---------------------------------------------------------------- Wallpaper
# Pictures live in  $WallpaperRoot\<folder from $WallpaperFolders>\
function Get-WallpaperDir($theme) {
    $slug = ($theme.Name.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
    $names = @()
    if ($WallpaperFolders.ContainsKey($theme.Name)) { $names += $WallpaperFolders[$theme.Name] }
    $names += $theme.Name
    $names += $slug
    foreach ($n in $names) {
        $d = Join-Path $WallpaperRoot $n
        if (Test-Path -LiteralPath $d) { return (Find-ImageDir $d) }
    }
    return $null
}

# the pictures may sit in a sub-folder (for example a cloned repo's Wallpapers folder): use that one
function Find-ImageDir([string]$base) {
    if (@(Get-WallpaperImages $base).Count -gt 0) { return $base }
    $sub = Get-ChildItem -LiteralPath $base -Directory -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\\.git(\\|$)' -and @(Get-WallpaperImages $_.FullName).Count -gt 0 } |
        Select-Object -First 1
    if ($sub) { return $sub.FullName }
    return $base
}

function Get-WallpaperImages([string]$dir) {
    return @(Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|bmp)$' })
}

function Apply-Wallpaper($theme) {
    $dir = Get-WallpaperDir $theme
    if (-not $dir) { Log "Wallpaper: no folder for '$($theme.Name)' in $WallpaperRoot"; return }
    $imgs = @(Get-WallpaperImages $dir)
    if ($imgs.Count -eq 0) { Log "Wallpaper: folder is empty: $dir"; return }

    # a different picture than the one showing now, when the folder has more than one
    $current = ""
    try { $current = (Get-ItemProperty 'HKCU:\Control Panel\Desktop').WallPaper } catch { }
    $pool = @($imgs | Where-Object { $_.FullName -ne $current })
    if ($pool.Count -eq 0) { $pool = $imgs }
    $pick = $pool | Get-Random

    if (-not ('YasbWallpaper.Native' -as [type])) {
        Add-Type -Namespace YasbWallpaper -Name Native -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);'
    }
    # 20 = set the wallpaper, 3 = save it and tell Windows
    if (-not [YasbWallpaper.Native]::SystemParametersInfo(20, 0, $pick.FullName, 3)) { throw "Windows would not set $($pick.FullName)" }
}

# the YASB wallpaper widget (config.yaml: image_path) opens the same folder.
# config.yaml points ONCE at the junction "<WallpaperRoot>\_current". On every switch this script only re-points that
# junction at the theme's folder, so config.yaml is not rewritten and YASB does not do a full reload.
function Apply-WallpaperGallery($theme) {
    $dir = Get-WallpaperDir $theme
    $cfg = Join-Path $PSScriptRoot "config.yaml"
    if (-not $dir -or -not (Test-Path -LiteralPath $cfg)) { return }

    $link = Join-Path $WallpaperRoot "_current"
    if (Test-Path -LiteralPath $link) {
        $item = Get-Item -LiteralPath $link -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { [System.IO.Directory]::Delete($link, $false) }
        else { Log "Wallpaper gallery: $link is a real folder, not a junction. Rename or delete it."; return }
    }
    New-Item -ItemType Junction -Path $link -Target $dir | Out-Null

    # only touches config.yaml the first time (and only if image_path is not already the junction)
    $text = [System.IO.File]::ReadAllText($cfg, $utf8)
    $yamlPath = $link.Replace('\', '\\').Replace('$', '$$')
    $new = [regex]::Replace($text, '(?m)^([ \t]*image_path:[ \t]*)"[^"\r\n]*"', ('${1}"' + $yamlPath + '"'))
    if ($new -ne $text) { [System.IO.File]::WriteAllText($cfg, $new, $utf8) }
}

# ---------------------------------------------------------------- report (switch-theme.ps1 check)
function Show-Check {
    $r = @()
    $dir = $ZenProfileDir
    if (-not $dir) { $dir = Get-ZenProfileDir }
    $r += "Zen profile used by script: $dir"
    $r += "All Zen profiles:"
    $r += @(Get-ChildItem (Join-Path $env:APPDATA "zen\Profiles") -Directory -ErrorAction SilentlyContinue | ForEach-Object { "  " + $_.Name })
    if ($dir -and (Test-Path -LiteralPath $dir)) {
        $r += "Stylesheet setting in prefs.js:"
        $r += @(Select-String -LiteralPath (Join-Path $dir "prefs.js") -Pattern "legacyUserProfileCustomizations" -ErrorAction SilentlyContinue | ForEach-Object { "  " + $_.Line })
        $r += "userChrome.css (first lines):"
        $r += @(Get-Content -LiteralPath (Join-Path $dir "chrome\userChrome.css") -TotalCount 5 -ErrorAction SilentlyContinue)
        $css = Get-Item -LiteralPath (Join-Path $dir "chrome\zen-theme.css") -ErrorAction SilentlyContinue
        if ($css) { $r += "zen-theme.css written: $($css.LastWriteTime)" } else { $r += "zen-theme.css: MISSING" }
        $mods = Join-Path $dir "zen-themes.json"
        if (Test-Path -LiteralPath $mods) {
            $r += "Zen mods:"
            $j = Get-Content -LiteralPath $mods -Raw | ConvertFrom-Json
            $r += @($j.PSObject.Properties | ForEach-Object { "  $($_.Value.name) enabled=$($_.Value.enabled)" })
        }
    }
    $zen = Get-Process zen -ErrorAction SilentlyContinue | Sort-Object StartTime | Select-Object -First 1
    if ($zen) { $r += "Zen running since: $($zen.StartTime)" } else { $r += "Zen is not running" }
    $cur = $themes[(Get-CurrentIndex)]
    $r += "Current theme: $($cur.Name)"
    $wd = Get-WallpaperDir $cur
    if ($wd) { $r += "Wallpaper folder: $wd ($(@(Get-WallpaperImages $wd).Count) pictures)" }
    else { $r += "Wallpaper folder: NOT FOUND (looked in $WallpaperRoot)" }
    $r += "Spicetify: $(Find-Spicetify)"
    $dv = Join-Path $env:APPDATA "Vencord\themes\yasb.theme.css"
    if (Test-Path -LiteralPath $dv) { $r += "Discord theme file written: $((Get-Item -LiteralPath $dv).LastWriteTime)" } else { $r += "Discord theme file: MISSING ($dv)" }
    $om = Join-Path $env:APPDATA "openmouse\themes\yasb.css"
    if (Test-Path -LiteralPath $om) { $r += "OpenMouse theme file written: $((Get-Item -LiteralPath $om).LastWriteTime)" } else { $r += "OpenMouse theme file: MISSING ($om)" }
    $r += @(Select-String -LiteralPath (Join-Path $env:APPDATA "openmouse\settings.json") -Pattern "custom_theme" -ErrorAction SilentlyContinue | ForEach-Object { "  OpenMouse settings: " + $_.Line.Trim() })
    $nd = Find-NilesoftImports
    if ($nd) { $r += "Nilesoft Shell imports: $nd (theme.nss written: $((Get-Item -LiteralPath (Join-Path $nd 'theme.nss') -ErrorAction SilentlyContinue).LastWriteTime))" } else { $r += "Nilesoft Shell: NOT FOUND" }
    $tg = Join-Path $PSScriptRoot "telegram\yasb.tdesktop-theme"
    if (Test-Path -LiteralPath $tg) { $r += "Telegram theme file written: $((Get-Item -LiteralPath $tg).LastWriteTime) ($tg)" } else { $r += "Telegram theme file: MISSING ($tg)" }
    $r += "Telegram running: $([bool](Get-Process -Name Telegram -ErrorAction SilentlyContinue))"
    $sd = Find-SteamDir
    if ($sd) {
        $st = Find-SpaceTheme $sd
        if ($st) {
            $rc = Get-SteamRootCss $st
            $r += "Steam: $sd  SpaceTheme: $st"
            if (Test-Path -LiteralPath $rc) { $r += "SpaceTheme root.css written: $((Get-Item -LiteralPath $rc).LastWriteTime) ($rc)" } else { $r += "SpaceTheme root.css: MISSING ($rc)" }
        } else { $r += "Steam: $sd  SpaceTheme folder: NOT FOUND" }
    } else { $r += "Steam: folder NOT FOUND" }
    $r += "Steam running: $([bool](Get-Process -Name steam -ErrorAction SilentlyContinue))"
    $r += "Log:"
    $r += @(Get-Content $logPath -Tail 5 -ErrorAction SilentlyContinue)
    $r
    $r | Set-Clipboard
    "(copied to clipboard)"
}

# ---------------------------------------------------------------- Windhawk dump (switch-theme.ps1 windhawk)
function Show-Windhawk {
    $r = @()
    $base = "HKLM:\SOFTWARE\Windhawk\Engine\Mods"
    if (-not (Test-Path -LiteralPath $base)) { "Windhawk registry key not found: $base"; return }
    foreach ($mod in @(Get-ChildItem -LiteralPath $base -ErrorAction SilentlyContinue)) {
        $sk = Join-Path $mod.PSPath "Settings"
        if (-not (Test-Path -LiteralPath $sk)) { continue }
        $key = Get-Item -LiteralPath $sk
        foreach ($name in $key.GetValueNames()) {
            $v = $key.GetValue($name)
            if ($v -is [string] -and $v -match '#[0-9a-fA-F]{6}') {
                $r += ("{0} | {1} = {2}" -f $mod.PSChildName, $name, ($v -replace "\r?\n", ' / '))
            }
        }
    }
    $r
    $r | Set-Clipboard
    "(copied to clipboard)"
}

# ---------------------------------------------------------------- apply everything
function Apply-Theme([int]$idx) {
    $theme = $themes[$idx]
    try { Apply-Yasb $theme }   catch { Log "YASB styles.css: $_" }
    $script:PrevThemeName = ""
    if (Test-Path -LiteralPath $statePath) { $script:PrevThemeName = (Get-Content -LiteralPath $statePath -Raw -ErrorAction SilentlyContinue).Trim() }
    [System.IO.File]::WriteAllText($statePath, $theme.Name)
    if ($SyncWallpaper) { try { Apply-Wallpaper $theme } catch { Log "Wallpaper: $_" } }
    if ($SyncTerminal) { try { Apply-Terminal $theme } catch { Log "Windows Terminal: $_" } }
    if ($SyncZen)      { try { Apply-Zen $theme }      catch { Log "Zen: $_" } }
    if ($SyncZed)      { try { Apply-Zed $theme }      catch { Log "Zed: $_" } }
    if ($SyncSpotify)  { try { Apply-Spotify $theme }  catch { Log "Spotify: $_" } }
    if ($SyncDiscord)  { try { Apply-Discord $theme }  catch { Log "Discord: $_" } }
    if ($SyncRustCord) { try { Apply-RustCord $theme } catch { Log "RustCord: $_" } }
    if ($SyncKairos)   { try { Apply-Kairos $theme }   catch { Log "Kairos: $_" } }
    $script:WindhawkChanged = 0
    if ($SyncWindhawk) { try { Apply-Windhawk $theme } catch { Log "Windhawk: $_" } }
    if ($SyncAppMode)  { try { Apply-AppMode $theme }  catch { Log "App mode: $_" } }
    if ($SyncTelegram) { try { Apply-Telegram $theme } catch { Log "Telegram: $_" } }
    if ($SyncSteam)    { try { Apply-Steam $theme }    catch { Log "Steam: $_" } }
    if ($SyncNilesoft) { try { Apply-Nilesoft $theme } catch { Log "Nilesoft Shell: $_" } }
    if ($SyncOpenMouse) {
        # OpenMouse writes its old settings back when it closes, so close it first and open it again afterwards
        $omExe = $null
        if ($OpenMouseRestart) {
            $omp = Get-Process -Name "openmouse*" -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($omp -and $omp.Path) { $omExe = $omp.Path; Stop-Process -Name "openmouse*" -Force -ErrorAction SilentlyContinue; Start-Sleep -Milliseconds 800 }
        }
        try { Apply-OpenMouse $theme } catch { Log "OpenMouse: $_" }
        if ($omExe -and (Test-Path -LiteralPath $omExe)) { Start-Process -FilePath $omExe }
    }
    if ($SyncGlazeWM)  { try { Apply-Glaze $theme }    catch { Log "GlazeWM: $_" } }
    if ($SyncKomorebi) { try { Apply-Komorebi $theme } catch { Log "komorebi: $_" } }
    if ($SyncGallery)   { try { Apply-WallpaperGallery $theme } catch { Log "Wallpaper gallery: $_" } }
    # last: restarting Explorer takes the taskbar away for a moment, so everything else is already done
    try { Restart-ShellForWindhawk } catch { Log "Explorer restart: $_" }
    Log "Applied: $($theme.Name)"
}

# ---------------------------------------------------------------- picker window
# A rounded card list on the LEFT of the screen, right under the bar. Every row previews its own theme
# (its background, text, and a few of its colors). Mouse or keyboard: Up / Down / Enter / Esc.
function Set-DoubleBuffered($ctl) {
    $prop = $ctl.GetType().GetProperty('DoubleBuffered', [System.Reflection.BindingFlags]'Instance,NonPublic')
    if ($prop) { $prop.SetValue($ctl, $true, $null) }
}

function Col([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }

function New-RoundPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc(($x + $w - $d), $y, $d, $d, 270, 90)
    $p.AddArc(($x + $w - $d), ($y + $h - $d), $d, $d, 0, 90)
    $p.AddArc($x, ($y + $h - $d), $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function Draw-List($ctl, $e) {
    $g = $e.Graphics
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $rowH = $script:rowH
    $w    = $ctl.ClientSize.Width

    $font = New-Object System.Drawing.Font("Segoe UI Semibold", 10)
    $sym  = New-Object System.Drawing.Font("Segoe UI Symbol", 11, [System.Drawing.FontStyle]::Bold)
    $sf   = New-Object System.Drawing.StringFormat
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $sf.FormatFlags   = [System.Drawing.StringFormatFlags]::NoWrap
    $sf.Trimming      = [System.Drawing.StringTrimming]::EllipsisCharacter

    for ($i = 0; $i -lt $script:themes.Count; $i++) {
        $c  = $script:themes[$i].C
        $y  = $i * $rowH + 3
        $rw = $w - 20
        $rh = $rowH - 6

        # card
        $path = New-RoundPath 10 $y $rw $rh 10
        $bg   = New-Object System.Drawing.SolidBrush (Col $c.background)
        $g.FillPath($bg, $path)
        if ($i -eq $script:hoverIndex)        { $pen = New-Object System.Drawing.Pen ((Col $c.accent), 2) }
        elseif ($i -eq $script:currentIndex)  { $pen = New-Object System.Drawing.Pen ((Col $c.accent), 1) }
        else                                  { $pen = New-Object System.Drawing.Pen ((Col $c.border), 1) }
        $g.DrawPath($pen, $path)

        # four color dots (accent, text, second background, highlight)
        $sx = 24
        $sy = $y + [int](($rh - 14) / 2)
        $dotPen = New-Object System.Drawing.Pen ((Col $c.background), 2)
        foreach ($n in 'accent', 'text', 'background2', 'redFlash') {
            $db = New-Object System.Drawing.SolidBrush (Col $c[$n])
            $g.FillEllipse($db, $sx, $sy, 14, 14)
            $g.DrawEllipse($dotPen, $sx, $sy, 14, 14)
            $db.Dispose()
            $sx += 12
        }

        # name (in the theme's own text color)
        $tb   = New-Object System.Drawing.SolidBrush (Col $c.text)
        $rect = New-Object System.Drawing.RectangleF(86, $y, ($rw - 86 - 26), $rh)
        $g.DrawString($script:themes[$i].Name, $font, $tb, $rect, $sf)

        # check mark on the theme that is active now
        if ($i -eq $script:currentIndex) {
            $ab = New-Object System.Drawing.SolidBrush (Col $c.accent)
            $g.DrawString([string][char]0x2713, $sym, $ab, [single]($rw - 6), [single]($y + ($rh - 20) / 2))
            $ab.Dispose()
        }

        $tb.Dispose(); $bg.Dispose(); $pen.Dispose(); $dotPen.Dispose(); $path.Dispose()
    }
    $font.Dispose(); $sym.Dispose(); $sf.Dispose()
}

function Show-Picker {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()

    if (-not ('YasbDwm.Native' -as [type])) {
        Add-Type -Namespace YasbDwm -Name Native -MemberDefinition '[DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int val, int size);'
    }

    $script:currentIndex = Get-CurrentIndex
    $script:hoverIndex   = $script:currentIndex
    $script:pickerResult = -1
    $script:pickerShown  = $false
    $script:rowH         = 40
    $pc  = $themes[$script:currentIndex].C
    $pbg = Mix $pc.background $pc.text 0.05      # panel color: the current background, a touch lighter/darker

    $W       = 330
    $headerH = 62

    # left side of the screen where the mouse is, just under the bar
    $pos = [System.Windows.Forms.Cursor]::Position
    $wa  = [System.Windows.Forms.Screen]::FromPoint($pos).WorkingArea
    $listH   = ($script:rowH * $themes.Count) + 6
    $maxVis  = $wa.Height - 16 - $headerH - 14
    $visH    = [Math]::Min($listH, $maxVis)
    $H       = $headerH + $visH + 12

    $form = New-Object System.Windows.Forms.Form
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
    $form.StartPosition   = [System.Windows.Forms.FormStartPosition]::Manual
    $form.ShowInTaskbar   = $false
    $form.TopMost         = $true
    $form.KeyPreview      = $true
    $form.BackColor       = Col $pc.border
    $form.Padding         = New-Object System.Windows.Forms.Padding(1)
    $form.ClientSize      = New-Object System.Drawing.Size($W, $H)
    $form.Location        = New-Object System.Drawing.Point(($wa.Left + 8), ($wa.Top + 6))

    $content = New-Object System.Windows.Forms.Panel
    $content.Dock      = [System.Windows.Forms.DockStyle]::Fill
    $content.BackColor = Col $pbg
    $form.Controls.Add($content)

    $title = New-Object System.Windows.Forms.Label
    $title.Text      = "Themes"
    $title.Font      = New-Object System.Drawing.Font("Segoe UI Semibold", 13)
    $title.ForeColor = Col $pc.text
    $title.BackColor = Col $pbg
    $title.AutoSize  = $true
    $title.Location  = New-Object System.Drawing.Point(18, 11)
    $content.Controls.Add($title)

    $sub = New-Object System.Windows.Forms.Label
    $sub.Text      = "Now: " + $themes[$script:currentIndex].Name
    $sub.Font      = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $sub.ForeColor = Col $pc.subtext
    $sub.BackColor = Col $pbg
    $sub.AutoSize  = $true
    $sub.Location  = New-Object System.Drawing.Point(19, 37)
    $content.Controls.Add($sub)

    $hint = New-Object System.Windows.Forms.Label
    $hint.Text      = "Esc to close"
    $hint.Font      = New-Object System.Drawing.Font("Segoe UI", 8)
    $hint.ForeColor = Col $pc.subtext
    $hint.BackColor = Col $pbg
    $hint.AutoSize  = $true
    $hint.Location  = New-Object System.Drawing.Point(($W - 90), 18)
    $content.Controls.Add($hint)

    $scroll = New-Object System.Windows.Forms.Panel
    $scroll.Location   = New-Object System.Drawing.Point(0, $headerH)
    $scroll.Size       = New-Object System.Drawing.Size(($W - 2), $visH)
    $scroll.BackColor  = Col $pbg
    $scroll.AutoScroll = $true
    $content.Controls.Add($scroll)

    $listW = $W - 2
    if ($listH -gt $visH) { $listW = $W - 2 - [System.Windows.Forms.SystemInformation]::VerticalScrollBarWidth }
    $list = New-Object System.Windows.Forms.Panel
    $list.Location  = New-Object System.Drawing.Point(0, 0)
    $list.Size      = New-Object System.Drawing.Size($listW, $listH)
    $list.BackColor = Col $pbg
    $list.Cursor    = [System.Windows.Forms.Cursors]::Hand
    Set-DoubleBuffered $list
    $list.Add_Paint({ param($s, $e) Draw-List $s $e })
    $list.Add_MouseMove({
        param($s, $e)
        $i = [int][Math]::Floor($e.Y / $script:rowH)
        if ($i -ge 0 -and $i -lt $script:themes.Count -and $i -ne $script:hoverIndex) {
            $script:hoverIndex = $i
            $s.Invalidate()
        }
    })
    $list.Add_MouseClick({
        param($s, $e)
        $i = [int][Math]::Floor($e.Y / $script:rowH)
        if ($i -ge 0 -and $i -lt $script:themes.Count) {
            $script:pickerResult = $i
            $s.FindForm().Close()
        }
    })
    $scroll.Controls.Add($list)
    $script:pickerList = $list

    $form.Add_Shown({
        param($s, $e)
        # rounded corners + border color on Windows 11 (silently ignored on older Windows)
        try {
            $v = 2
            $hr = [YasbDwm.Native]::DwmSetWindowAttribute($s.Handle, 33, [ref]$v, 4)
            $rgb = Hex2Rgb $script:themes[$script:currentIndex].C.border
            $bc = $rgb[0] + ($rgb[1] * 256) + ($rgb[2] * 65536)
            [void][YasbDwm.Native]::DwmSetWindowAttribute($s.Handle, 34, [ref]$bc, 4)
            if ($hr -ne 0) {
                $path = New-RoundPath 0 0 $s.Width $s.Height 14
                $s.Region = New-Object System.Drawing.Region($path)
            }
        } catch { }
        $s.Activate()
        $script:pickerShown = $true
    })
    $form.Add_Deactivate({ param($s, $e) if ($script:pickerShown) { $s.Close() } })
    $form.Add_KeyDown({
        param($s, $e)
        $k = $e.KeyCode
        if ($k -eq [System.Windows.Forms.Keys]::Escape) { $s.Close() }
        elseif ($k -eq [System.Windows.Forms.Keys]::Down) {
            $script:hoverIndex = [Math]::Min($script:themes.Count - 1, $script:hoverIndex + 1)
            $script:pickerList.Invalidate(); $e.Handled = $true
        }
        elseif ($k -eq [System.Windows.Forms.Keys]::Up) {
            $script:hoverIndex = [Math]::Max(0, $script:hoverIndex - 1)
            $script:pickerList.Invalidate(); $e.Handled = $true
        }
        elseif ($k -eq [System.Windows.Forms.Keys]::Return) {
            $script:pickerResult = $script:hoverIndex
            $s.Close()
        }
    })

    [void]$form.ShowDialog()
    $form.Dispose()
}

# ---------------------------------------------------------------- main
try {
    if ($Action -eq 'list') {
        $themes | ForEach-Object { $_.Name }
        exit 0
    }

    if ($Action -eq 'borders') {
        # re-send the current theme's border colors, for example after komorebi starts
        Apply-Komorebi $themes[(Get-CurrentIndex)]
        exit 0
    }

    if ($Action -eq 'check') {
        Show-Check
        exit 0
    }

    if ($Action -eq 'telegram') {
        Open-TelegramTheme
        exit 0
    }

    if ($Action -eq 'windhawk') {
        Show-Windhawk
        exit 0
    }

    $current = Get-CurrentIndex
    $target  = -1

    if ($Action -eq 'pick') {
        Show-Picker | Out-Null
        $target = $script:pickerResult
        if ($target -lt 0) { exit 0 }
    }
    elseif ($Action -eq 'next') {
        $target = ($current + 1) % $themes.Count
    }
    elseif ($Action -eq 'prev') {
        $target = ($current - 1 + $themes.Count) % $themes.Count
    }
    elseif ($Action -eq 'random') {
        do { $target = Get-Random -Maximum $themes.Count } while ($target -eq $current -and $themes.Count -gt 1)
    }
    else {
        for ($i = 0; $i -lt $themes.Count; $i++) {
            if ($themes[$i].Name -like "*$Action*") { $target = $i; break }
        }
        if ($target -lt 0) {
            Log "No theme matching '$Action'. Run with 'list' to see the names."
            exit 1
        }
    }

    Apply-Theme $target
}
catch {
    Log "ERROR: $_"
    exit 1
}
