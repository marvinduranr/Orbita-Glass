# Órbita Glass Dark for KWin

This Aurorae decoration adds rounded upper corners, a centered title and circular controls to windows decorated by KWin. The optional [Dolphin bridge](../Dolphin/) handles the lower corners in Dolphin Glass.

## Standalone use

You can use this decoration with another global theme, color scheme or icon set. Only Aurorae is required. The decoration does not enable application blur. Keep both metadata files in the theme directory so the Window Decorations picker can discover it.

## Install

From the repository root, run these commands for a first installation.

```sh
mkdir -p ~/.local/share/aurorae/themes
cp -R KWin/OrbitaGlassDark ~/.local/share/aurorae/themes/
```

Open Window Decorations in System Settings, select Órbita Glass Dark and click Apply. The selection affects all windows that use KWin decorations. To revert, select your previous decoration.

## Development

Run `python3 KWin/build.py` to regenerate the theme and validate its SVG files.
