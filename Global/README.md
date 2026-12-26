# Órbita Glass Dark — personal global theme
This local preset combines the OrbitaGlassDark desktop style, its Aurorae decoration and the Orbita-Libre-4.5 personal icon theme. Install these three dependencies first. The preview is a design mockup. The preset leaves wallpaper, layouts and application launchers alone. Select it under Global Theme in System Settings.

Install the companion ApplicationStyle package for KDE Union controls and the OrbitaGlassDark color scheme. Dolphin and System Settings use local desktop integration for blur.

## Application integration

After installing the Dolphin and System Settings bridges, run `python3 integrate.py` to register the original KDE desktop IDs locally. This preserves the distribution files. The helper checks the active global theme each time an application starts. It forwards arguments to the stock executable when another theme is active. Close and reopen existing instances after switching. Direct executable calls and D-Bus activation bypass desktop entries. Run the integration again after distribution desktop file changes.

The personal setup includes a copy of the installed Aurora splash for future theme switches. The standalone preview entries are hidden from menus.

## Optional panel height

The existing orbita-motion.path user service can restore the height of a specific bottom panel after Plasma style changes. Set the numeric Id and Height under [Panel] in ~/.config/orbitaglassrc to opt in. Remove these keys to stop restoring the preference. Other panels are left alone.
