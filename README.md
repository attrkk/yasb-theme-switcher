# yasb-theme-switcher

A PowerShell script that switches themes for [YASB](https://github.com/amnweb/yasb) and other apps at the same time. Pick a theme and the bar, terminal, browser, editor, Discord, Spotify, Steam and wallpaper all change together.

I only wrote the switcher script. The themes, CSS and skins in the screenshots were made by other people (see Credits).

About 70% of the script was written with Claude (an AI assistant). I tested it and set it up on my own PC.

## Screenshots

![Terminal setup](1.png)

![Night blue](2.png)

![Theme picker](3.png)

![Sage green](4.png)

## How to use it

1. Install [YASB](https://github.com/amnweb/yasb).
2. Download `switch-theme.ps1` from this page (click the file, then the download button).
3. Put it in your YASB config folder, next to `styles.css`. For example `C:\Users\<you>\.config\yasb`.
4. Make sure your `styles.css` has these color variables inside `:root`: `--background`, `--background2`, `--accent`, `--text`, `--accentText`, `--hover`, `--mutedBG`, `--border`, `--redFlash`, `--subtext`.
5. Run this in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File switch-theme.ps1 pick
```

A picker opens. Choose a theme and everything changes.

## Commands

```powershell
.\switch-theme.ps1 pick      # open the picker
.\switch-theme.ps1 next      # next theme
.\switch-theme.ps1 prev      # previous theme
.\switch-theme.ps1 random    # random theme
.\switch-theme.ps1 list      # show all theme names
```

## Apps

It can also change Windows Terminal, Zen Browser, Zed, Spotify (Spicetify), Discord (Vencord / Vesktop), Steam (SpaceTheme), Windhawk, Nilesoft Shell, Telegram, OpenMouse, komorebi borders and the wallpaper. Anything you don't have installed gets skipped.

## Wallpapers

Put wallpapers in `C:\Users\<you>\Wallpapers\Theme`, one folder per theme. A random picture from the folder is set when you switch. The folder names are listed in `$WallpaperFolders` at the top of the script. Wallpapers are not included in this repo.

## Adding a palette

Each palette is one line in the table near the top of `switch-theme.ps1`:

```
Name|background|background2|accent|text|accentText|hover|mutedBG|border|redFlash|subtext
```

For example:

```
Nord|#2e3440|#3b4252|#88c0d0|#eceff4|#2e3440|#4c566a|#3b4252|#434c5e|#bf616a|#d8dee9
```

## Credits

- [YASB](https://github.com/amnweb/yasb) by amnweb
- [Spicetify](https://spicetify.app), [Vencord](https://vencord.dev) and [Millennium](https://steambrew.app)
- The palettes, app themes and wallpapers belong to their original creators

## License

MIT, for the switcher script only.
