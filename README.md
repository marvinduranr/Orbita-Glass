# Órbita Glass Dark

A Plasma 6 desktop theme by MarvinNation, tested on Bazzite with Plasma 6.8. It combines midnight blue surfaces, lavender controls and mint progress bars.
[View the six components in Plasma](Store/screenshots/)


[Download the standalone Application Style for KDE Union](https://github.com/marvinduranr/Orbita-Glass/releases/download/union-v0.1.0/orbitaglassdark.unionstyle) · [Install From File instructions](ApplicationStyle/README.md)

## KDE Store edition and optional app glass

The Store edition uses Breeze application controls. For the Union application style and glass in native Dolphin and System Settings, install the Store global theme first, then [download the Apps preview](https://github.com/marvinduranr/Orbita-Glass/releases/tag/apps-v0.1.0) and follow the [installation and removal guide](Companion/README.md). The preview targets Bazzite 45 x86-64. Choose **Órbita Glass Dark — Apps** with **Appearance settings** only to keep your panels. Do not combine this add-on with the development Live installer.

## Local development install

For KDE Store packaging, installation, and removal, see the [Store guide](Store/README.md). The following steps are for the full local edition.

1. Install [Órbita Libre](https://www.opendesktop.org/p/2384935/) using the public theme ID `Orbita-Libre`.
2. Check that KDE Union, the Breeze Union style, Breeze Dark colors, Aurorae, Python 3 and kwriteconfig6 are available.
3. Run `./install.sh` from this repository.
4. Select **Órbita Glass Dark** under System Settings → Global Theme. Select **Appearance settings** alone to keep your existing layout. Selecting **Desktop and window layout** replaces desktops, panels and widgets with the [official layout](Global/README.md).

The installer writes to the current user's data directories and sets the Union style ID in KDE defaults. It does not install compiled code or restart the desktop.

## Individual components

- [Official wallpaper collection](Wallpapers/README.md)

- **Plasma Style** — Copy `OrbitaGlassDark` to `~/.local/share/plasma/desktoptheme/`. Standard Breeze artwork fills any gaps. Select the style in Plasma Style.
- [Application Style and Colors](ApplicationStyle/README.md)
- [Window Decorations](KWin/README.md)
- [Window Switcher](Switcher/README.md) — Alt+Tab previews for KWin.
- [Global Theme](Global/README.md)
- **Glass Divider** — Install with `kpackagetool6 -t Plasma/Applet -i ./com.marvinnation.glassdivider`. Place it on a horizontal panel between groups of widgets.

## Optional Live integration

[Live](Live/README.md) provides application blur and dynamic switching on supported x86-64 desktops. It manages only panels where you have placed a Glass Divider. On those panels it adds Kickoff and task highlights while the theme is active. Órbita Glass Motion keeps blur during interactive moves and resizes in Dolphin and System Settings while respecting the Wobbly Windows setting.

The [Dolphin](Dolphin/) and [Settings](SystemSettings/) preview launchers are separate development tools. They are not required for Live.

## Development

Run `python3 build.py` to regenerate the Plasma style and check SVG IDs. Review generated changes before publishing.

![Design concept for the dark launcher and floating panel](Launcher-Dark.png)
