# Órbita Glass

A dark Plasma desktop style by MarvinNation, developed on Bazzite with KDE Plasma 6. The first prototype brings midnight blue, mint and lavender to the panel and native Kickoff launcher.

## Try Glass Dark 0.1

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
