# Órbita Glass

A dark Plasma desktop style by MarvinNation, developed on Bazzite with KDE Plasma 6. The first prototype brings midnight blue, mint and lavender to the panel and native Kickoff launcher.

## Try Glass Dark 0.3

Install Nordic-darker first for the same fallback artwork used during development. From the repository root, run these commands for a first installation.

```sh
mkdir -p ~/.local/share/plasma/desktoptheme
cp -R OrbitaGlassDark ~/.local/share/plasma/desktoptheme/
plasma-apply-desktoptheme OrbitaGlassDark
```

The style also affects other Plasma popups. For the development layout, enable a floating, translucent panel, center it, set its height to 56 and choose Fit Content. Resize Kickoff to approximately 780 × 628. These layout preferences are separate from the theme.

To switch back, select your previous Plasma Style in System Settings. Panel geometry and launcher size can be adjusted independently.

## Design reference

The mockup below shows the intended direction. The prototype uses native Kickoff layout and your existing icons. Application window styling is outside this version.

![Dark launcher and floating panel concept](Launcher-Dark.png)

## Development

Run `python3 build.py` to regenerate the tracked theme files and validate the SVG structure. Review changes with `git diff` before committing.

## Optional panel dividers (0.2)

Install with `kpackagetool6 -t Plasma/Applet -i ./com.marvinnation.glassdivider` and add one Órbita Glass Divider on each side of the task manager. The widget also scales the native Kickoff avatar and launcher icon on this panel. This experimental feature depends on Plasma 6.8 internal QML items and may stop working after a Plasma update. Remove both dividers and restart Plasma to restore native sizing.

The style uses 69% opacity for standard surfaces and 59% for translucent surfaces. KWin controls blur intensity globally. The theme does not change KWin settings on installation.

For a smaller two-line clock, disable automatic font sizing in Digital Clock settings and choose 13 pt. This is a local preference.

## Dolphin preview

[Build and launch Dolphin with native KWin blur](Dolphin/README.md). This optional experiment runs independently of the Plasma style.

## KWin window decoration

[Install Órbita Glass Dark for Aurorae](KWin/README.md) to match the Dolphin preview.

## System Settings and global theme

[System Settings](SystemSettings/README.md) and [the personal global theme](Global/README.md) include the optional KDE menu integration. Application Style remains a design concept.
