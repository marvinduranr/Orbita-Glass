# Órbita Glass Dark — personal global theme
This local preset combines the OrbitaGlassDark desktop style, its Aurorae decoration and the Orbita-Libre-4.5 personal icon theme. Install these three dependencies first. The preview is a design mockup. The preset leaves wallpaper, layouts and application launchers alone. Select it under Global Theme in System Settings.

The optional integration below connects Dolphin and System Settings to their regular menu entries. Native application blur requires code that a Plasma look-and-feel package cannot load.

## Application integration

After installing the Dolphin and System Settings bridges, run `python3 integrate.py` to register the original KDE desktop IDs locally. This preserves the distribution files. The helper checks the active global theme each time an application starts. It forwards arguments to the stock executable when another theme is active. Close and reopen existing instances after switching. Direct executable calls and D-Bus activation bypass desktop entries. Run the integration again after distribution desktop file changes.

The personal setup includes a copy of the installed Aurora splash for future theme switches. The standalone preview entries are hidden from menus.

## Optional motion compatibility

The user units orbita-motion.path and orbita-motion.service run motion.sh to pause Wobbly Windows when the Glass Plasma style is active. They are separate from the theme installer.
