# System Settings — Órbita Glass
Experimental x86-64 Bazzite preview for Qt 6.12 and KDE Frameworks 6. Run ./install.sh to compile the optional bridge with GCC and add a separate application launcher. Close existing System Settings windows first. The new launcher opens Colors. To test a different module, run ./try.sh kcm_icons after building.

The bridge requests KWin blur and uses the existing KDE pages, actions and scheme previews. Module backgrounds and native selection colors can vary. This uses Qt binary interfaces and internal QML item names. Rebuild after upgrades. Close Settings and run `/usr/bin/systemsettings` directly if a module renders incorrectly. Changes applied in either launcher affect your actual KDE preferences.

The Settings bridge uses Qt Quick software rendering inside this process so the widget gradient remains visible behind embedded pages. KWin still handles compositor blur. The surface rules in surfaces.js are embedded at build time with Python 3 and track page changes. Individual module controls and previews retain their own colors. Graphics-intensive pages may render more slowly.

The main window paints its gradient directly. Do not pass an application-wide Qt stylesheet to System Settings. It can interfere with Application Style previews.
