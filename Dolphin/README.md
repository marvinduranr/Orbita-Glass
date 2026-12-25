# Dolphin — Órbita Glass
Experimental local preview for x86-64 Bazzite, Qt 6 and KDE Frameworks 6.

Run ./build.sh and ./try.sh. Run ./install.sh to add a separate application launcher. Use ORBITA_OPAQUE=1 ./try.sh for the original opaque version. The stock Dolphin launcher stays available. Both launchers use your Dolphin preferences.

The small C bridge uses Qt 6 binary symbols in the launched process to enable an alpha channel and request compositor blur through KWindowEffects. Rebuild after library updates. KWin controls blur strength and title bar decorations. The preview PNG shows client content before desktop compositing.

The preview requests a navy title bar through the KDE application palette. The window decoration controls the final title appearance and outer corners. Toolbar labels follow your Dolphin settings.

Floating windows use a 16 px lower corner radius. The bridge clips both the background and the blur region. Maximized and full-screen windows use the full surface.
