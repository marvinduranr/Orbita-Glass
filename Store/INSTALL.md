# Installing and removing Órbita Glass Dark 1.0.0 RC2

This release candidate targets KDE Plasma 6 on Linux. Testing uses Bazzite with Plasma 6.8. You need Breeze, Aurorae, KPackage 6 and network access to KDE Store. Keep KWin Blur enabled for translucent panels. The global archive requests six required downloads listed in CREDITS.md. The optional Union style and Apps preview are separate.

## Optional panel dividers

Glass Divider is optional. Install it before selecting the desktop layout for two lavender divider lines. Otherwise Plasma uses two fixed 23 px panel spacers. You can replace them manually later in Edit Mode without resetting your layout. Appearance-only installation leaves your own panel untouched.

If the [widget listing](https://www.opendesktop.org/p/2385475/) has no download, use the repository source. Open a terminal at the repository root and run the following as your desktop user.

    kpackagetool6 -t Plasma/Applet -i ./com.marvinnation.glassdivider

## Before applying

Record your current global theme. **Appearance settings** keeps the existing panel and desktop layout. **Desktop and window layout** replaces desktops, panels and widgets with the Órbita layout, including the 56 px panel and Marea wallpaper. Back up before choosing this option. Switching themes alone cannot recover a replaced layout.

For a layout backup, download [layout.py](https://github.com/marvinduranr/Orbita-Glass/blob/main/Store/layout.py) using Download raw file or use the copy in the repository. Open a terminal in the folder containing layout.py. Choose a new backup directory and keep it after installation.

    python3 layout.py backup "$HOME/Orbita-before"

This saves the Plasma desktop and panel configuration and the previous theme ID. Keep your original wallpaper files and any separate widget packages. Recovery requires Python 3, systemd user services and Qt 6 D-Bus tools.

## Install the candidate

Open a terminal in the download folder with both the archive and its matching checksum. Run as your desktop user without sudo. Use the named release asset, not GitHub's source archive.

    sha256sum -c Orbita-Glass-Dark-1.0.0-rc.2.tar.gz.sha256 && kpackagetool6 -t Plasma/LookAndFeel -i ./Orbita-Glass-Dark-1.0.0-rc.2.tar.gz

If a previous build already uses the same ID, switch away and remove it using its original installation method first. If KDE reports a missing dependency, stop before applying. Check the corresponding component in Plasma's Get New dialog. A browser download alone does not confirm that KDE can install the package. Some components may remain installed after an interrupted attempt.

After successful installation, open System Settings → Colors & Themes → Global Theme, select Órbita Glass Dark and choose the options described above. Leave layout unchecked if unsure. The Store edition uses Breeze controls. Check the panel and test Alt+Tab. Once the stable version is published, users can instead install it through Get New Global Themes.

## Optional application styling

For rounded controls, download [orbitaglassdark.unionstyle](https://www.opendesktop.org/p/2385478/) and use Application Style → Install From File. Keep the file intact, select Órbita Glass Dark and click Apply.

For glass in native Dolphin and System Settings, follow the [Apps preview guide](https://github.com/marvinduranr/Orbita-Glass/releases/tag/apps-v0.1.0). It includes its own Union style and requires the base theme. It is intended for Bazzite 45 x86-64 with KDE Union. The development Live installer is a separate workflow.

## Remove and restore

1. If you installed Apps, switch to Breeze Dark and follow its removal guide first. Select a different application style before removing a standalone Union style.
2. Apply the global theme recorded before installation with **Appearance settings only**.
3. If you replaced the layout, save your work and restore a trusted backup from this machine. From the folder containing layout.py run the command below. It restarts Plasma Shell, replaces subsequent layout edits and saves a safety copy under `$XDG_STATE_HOME/orbita-glass` (normally `~/.local/state/orbita-glass`). Skip this step if you kept your layout.

       python3 layout.py restore "$HOME/Orbita-before"

4. For the candidate installed using KPackage, run the following command. For a Store installation use the installed items in Get New Global Themes instead.

       kpackagetool6 -t Plasma/LookAndFeel -r com.marvinnation.orbitaglass.desktop

5. Separately installed components remain available. Remove unwanted ones through their own Get New dialogs only after detaching them from active layouts and themes. Keep anything shared with other themes.
