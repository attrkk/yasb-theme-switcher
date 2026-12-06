# yasb-theme-switcher

PowerShell theme switcher for [YASB](https://github.com/amnweb/yasb) that syncs color palettes and wallpapers across Windows Terminal, Zen Browser, Zed, Spotify, Discord, Steam, Windhawk, Nilesoft Shell, Telegram, and more.

One command changes the palette and wallpaper everywhere at once.

## Screenshots

| | |
| --- | --- |
| ![Theme 1](docs/screenshots/.docs/screenshots/1.png) | ![Theme 2](docs/screenshots/.docs/screenshots/2.png) |
| ![Theme 3](docs/screenshots/.docs/screenshots/3.png) | ![Theme 4](docs/screenshots/.docs/screenshots/4.png) |

## Themes

My Theme, Your Lie In April, Sousou no Frieren, Tokyo Night, Gruvbox Material, Everforest Dark, Everforest Dark Soft, Kanagawa, Monochrome, Monochrome Light, Hokusai x Miku

## Supported apps

| App | What gets themed |
| --- | --- |
| YASB | Bar colors (`styles.css`, `yasb_colors.css`) |
| Windows Terminal | Color scheme |
| Zen Browser | Browser theme |
| Zed | Editor theme |
| Spotify | Colors |
| Discord | Colors |
| Steam | Colors |
| Windhawk | Mods and borders |
| Nilesoft Shell | Context menu colors |
| Telegram | Colors |
| Wallpaper | Changed with each theme |

## Requirements

- Windows 11
- PowerShell 7+
- [YASB](https://github.com/amnweb/yasb)
- The apps above (any that aren't installed should be skipped)

## Install

```powershell
git clone https://github.com/attrkk/yasb-theme-switcher.git
cd yasb-theme-switcher
```

Copy `switch-theme.ps1` into your YASB config folder, for example `C:\Users\<you>\.config\yasb`.

## Usage

```powershell
# open the theme picker
.\switch-theme.ps1 -Action pick

# next / previous / random theme
.\switch-theme.ps1 -Action next
.\switch-theme.ps1 -Action prev
.\switch-theme.ps1 -Action random
```

## License

MIT
