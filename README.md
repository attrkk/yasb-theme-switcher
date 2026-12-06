# yasb-theme-switcher

PowerShell theme switcher for [YASB](https://github.com/amnweb/yasb) that syncs color palettes and wallpapers across Windows Terminal, Zen Browser, Zed, Spotify, Discord, Steam, Windhawk, Nilesoft Shell, Telegram, and more.

One command changes the palette and wallpaper everywhere at once.

> **Note:** This repo only contains the theme **switcher script**. The color palettes, app themes and CSS you see in the screenshots (Discord, Spotify, Steam, Zen, etc.) are not mine. They belong to their original creators, and you need to install them yourself.

## Screenshots

![Terminal setup](1.png)

![Night blue theme](2.png)

![Theme picker](3.png)

![Sage green theme](4.png)

## Included palettes

These are color palettes based on existing themes. I did not make them. All credit goes to the original creators (see Credits).

Your Lie In April, Sousou no Frieren, Tokyo Night, Gruvbox Material, Everforest Dark, Everforest Dark Soft, Kanagawa, Monochrome, Monochrome Light, Hokusai x Miku, Kirakira

The script also has an empty "My Theme" slot you can edit with your own colors.

## Supported apps

| App | What gets themed |
| --- | --- |
| YASB | Bar colors (`styles.css`, `yasb_colors.css`) |
| Windows Terminal | Color scheme, tab bar and window frame |
| Zen Browser | Browser theme |
| Zed | Editor theme |
| Spotify | Colors (through Spicetify) |
| Discord | Colors (through Vencord / Vesktop) |
| RustCord | Colors (uses the Discord theme file) |
| Steam | Colors (SpaceTheme skin through Millennium) |
| Windhawk | Mods and borders |
| Nilesoft Shell | Context menu colors |
| Telegram | Colors |
| Kairos | Colors |
| OpenMouse Desktop | Colors |
| komorebi | Window border colors |
| Windows apps | Light/dark mode (off by default) |
| Wallpaper | Changed with each theme |

Each app can be turned on or off with the `$Sync...` switches at the top of `switch-theme.ps1`.

## Requirements

- Windows 11
- PowerShell 7+
- [YASB](https://github.com/amnweb/yasb)
- The apps above (any that aren't installed should be skipped)
- The app themes themselves (see Credits)

## Install

```powershell
git clone https://github.com/attrkk/yasb-theme-switcher.git
cd yasb-theme-switcher
```

Copy `switch-theme.ps1` into your YASB config folder, next to `styles.css`, for example `C:\Users\<you>\.config\yasb`.

## Usage

```powershell
# open the theme picker
.\switch-theme.ps1 pick

# next / previous / random theme
.\switch-theme.ps1 next
.\switch-theme.ps1 prev
.\switch-theme.ps1 random

# pick a theme by name (first theme whose name contains the text)
.\switch-theme.ps1 tokyo

# print all theme names
.\switch-theme.ps1 list
```

Other commands:

| Command | What it does |
| --- | --- |
| `borders` | Re-send the current komorebi border colors (after komorebi restarts) |
| `check` | Troubleshooting report, also copied to the clipboard |
| `telegram` | Open the Telegram theme file in Telegram (first-time setup) |
| `windhawk` | Print every Windhawk color setting |

If something doesn't change, read `switch-theme.log` in the same folder as the script.

## Wallpapers

Put your wallpapers in `C:\Users\<you>\Wallpapers\Theme`, with one folder per theme. A random picture from the theme's folder is set each time you switch.

| Theme | Folder name |
| --- | --- |
| Your Lie In April | `your-lie-in-april` |
| Sousou no Frieren | `Sousou-no-Frieren-theme` |
| Tokyo Night | `Win11TokyoNight` |
| Gruvbox Material | `Material theme` |
| Everforest Dark | `EverforestDarkSoft` |
| Everforest Dark Soft | `EverforestDarkSoft` |
| Kanagawa | `KanagawaWin11` |
| Monochrome | `MonochromeWin11` |
| Monochrome Light | `MonochromeWin11` |
| Hokusai x Miku | `Katsushika-Hokusai-x-Miku-theme` |
| Kirakira | `Kirakira` |

The `_current` folder is managed by the script. YASB's wallpaper gallery reads from it, so don't put your own pictures there.

The wallpapers are not included in this repo and are not mine. Use your own, and change the folder names in `$WallpaperFolders` at the top of `switch-theme.ps1` if you like.

## Adding a theme

Themes are one line each in the table near the top of `switch-theme.ps1`:

```
Name|background|background2|accent|text|accentText|hover|mutedBG|border|redFlash|subtext
```

For example:

```
Nord|#2e3440|#3b4252|#88c0d0|#eceff4|#2e3440|#4c566a|#3b4252|#434c5e|#bf616a|#d8dee9
```

Add one more line, save, and the new theme shows up in the picker. To give it its own wallpaper folder, add a line to `$WallpaperFolders`.

## Credits

I only made the switcher script. Everything it controls was made by others:

- [YASB](https://github.com/amnweb/yasb) by amnweb (the bar)
- [Spicetify](https://spicetify.app) for Spotify
- [Vencord](https://vencord.dev) / Vesktop for Discord
- [Millennium](https://steambrew.app) with the SpaceTheme skin for Steam
- Color palettes: Tokyo Night (enkia), Gruvbox Material and Everforest (sainnhe), Kanagawa (rebelot), and the other themes by their original creators
- Wallpapers belong to their original artists

## License

MIT (this license covers the switcher script only, not the third-party themes or wallpapers)
