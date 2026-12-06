# yasb-theme-switcher

A PowerShell script that switches themes for [YASB](https://github.com/amnweb/yasb) and other apps at the same time. Pick a theme and the bar, terminal, browser, editor, Discord, Spotify, Steam and wallpaper all change together.

I only wrote the switcher script. The themes, CSS and skins in the screenshots were made by other people (see Credits).

## Screenshots

![Terminal setup](1.png)

![Night blue](2.png)

![Theme picker](3.png)

![Sage green](4.png)

## Setup

**1. Install YASB**

Get it from [github.com/amnweb/yasb](https://github.com/amnweb/yasb) and make sure the bar works.

**2. Download this repo**

Click **Code > Download ZIP** at the top of this page and unzip it, or run:

```powershell
git clone https://github.com/attrkk/yasb-theme-switcher.git
```

**3. Copy the script into your YASB folder**

Copy `switch-theme.ps1` into your YASB config folder, next to `styles.css`. For example: `C:\Users\<you>\.config\yasb`

**4. Check your `styles.css`**

Your `styles.css` needs these 10 color variables inside `:root`, and the rest of the file should use them (like `var(--background)`):

```css
--background  --background2  --accent  --text  --accentText
--hover  --mutedBG  --border  --redFlash  --subtext
```

On the first run the script finds them and makes a backup called `styles.css.bak`.

**5. Run it**

```powershell
powershell -ExecutionPolicy Bypass -File switch-theme.ps1 pick
```

A picker window opens. Choose a theme and the bar changes.

**6. Add a button to the bar (optional)**

In your YASB `config.yaml`, add this widget, then add `theme_switcher` to the bar's widget list:

```yaml
theme_switcher:
  type: "yasb.custom.CustomWidget"
  options:
    label: "<span>\uf1fc</span>"
    class_name: "theme-widget"
    callbacks:
      on_left: 'exec powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\Users\<you>\.config\yasb\switch-theme.ps1 pick'
      on_middle: 'exec powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\Users\<you>\.config\yasb\switch-theme.ps1 random'
      on_right: 'exec powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\Users\<you>\.config\yasb\switch-theme.ps1 prev'
```

Left click opens the picker, middle click picks a random theme, right click goes back one.

## Commands

```powershell
.\switch-theme.ps1 pick     # open the theme picker
.\switch-theme.ps1 next     # next theme
.\switch-theme.ps1 prev     # previous theme
.\switch-theme.ps1 random   # random theme
.\switch-theme.ps1 tokyo    # first theme with "tokyo" in the name
.\switch-theme.ps1 list     # print all theme names
.\switch-theme.ps1 check    # troubleshooting report
```

If something doesn't change, read `switch-theme.log` next to the script.

## Other apps

The script can also change these. You need the app installed, and for some of them its theme too:

- Windows Terminal
- Zen Browser
- Zed
- Spotify (through Spicetify)
- Discord and RustCord (through Vencord / Vesktop)
- Steam (SpaceTheme through Millennium)
- Windhawk, Nilesoft Shell, Telegram
- Kairos, OpenMouse Desktop
- komorebi window borders
- Wallpaper

Anything not installed gets skipped. To turn one off, set its `$Sync...` switch to `$false` at the top of `switch-theme.ps1`.

## Palettes

Your Lie In April, Sousou no Frieren, Tokyo Night, Gruvbox Material, Everforest Dark, Everforest Dark Soft, Kanagawa, Monochrome, Monochrome Light, Hokusai x Miku

These palettes are based on existing themes. I didn't make them.

## Wallpapers

Wallpapers go in `C:\Users\<you>\Wallpapers\Theme`, one folder per theme. A random picture from the folder is set every time you switch. Wallpapers are not included in this repo.

| Theme | Folder |
| --- | --- |
| Your Lie In April | `your-lie-in-april` |
| Sousou no Frieren | `Sousou-no-Frieren-theme` |
| Tokyo Night | `Win11TokyoNight` |
| Gruvbox Material | `Material theme` |
| Everforest Dark / Soft | `EverforestDarkSoft` |
| Kanagawa | `KanagawaWin11` |
| Monochrome / Light | `MonochromeWin11` |
| Hokusai x Miku | `Katsushika-Hokusai-x-Miku-theme` |

You can change the folder names in `$WallpaperFolders` at the top of the script.

## Adding a palette

Each palette is one line in the table near the top of `switch-theme.ps1`:

```
Name|background|background2|accent|text|accentText|hover|mutedBG|border|redFlash|subtext
```

For example:

```
Nord|#2e3440|#3b4252|#88c0d0|#eceff4|#2e3440|#4c566a|#3b4252|#434c5e|#bf616a|#d8dee9
```

Add a line, save, and it shows up in the picker.

## Credits

- [YASB](https://github.com/amnweb/yasb) by amnweb
- [Spicetify](https://spicetify.app) for Spotify
- [Vencord](https://vencord.dev) and Vesktop for Discord
- [Millennium](https://steambrew.app) and the SpaceTheme skin for Steam
- The palettes, app themes and wallpapers belong to their original creators

## License

MIT, for the switcher script only.
