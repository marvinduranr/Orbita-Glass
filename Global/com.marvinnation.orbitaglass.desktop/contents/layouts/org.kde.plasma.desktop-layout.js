// Executed by Plasma only when the user explicitly applies the desktop layout.
(function () {
    const panel = new Panel();
    panel.location = "bottom";
    panel.alignment = "center";
    panel.height = 56;
    panel.floating = true;
    panel.lengthMode = "fit";
    panel.opacity = "translucent";

    function general(widget, key, value) {
        widget.currentConfigGroup = ["General"];
        widget.writeConfig(key, value);
    }
    function divider(primary) {
        const id = "com.marvinnation.glassdivider";
        if (knownWidgetTypes.indexOf(id) < 0) {
            const spacer = panel.addWidget("org.kde.plasma.panelspacer");
            general(spacer, "expanding", false);
            general(spacer, "length", 23);
            return;
        }
        const item = panel.addWidget(id);
        general(item, "primaryDivider", primary);
        general(item, "glassEnabled", true);
    }
    general(panel.addWidget("org.kde.plasma.kickoff"), "icon", "start-here-kde");
    panel.addWidget("org.kde.plasma.pager");
    divider(true);
    const pins = ["preferred://browser", "preferred://filemanager"];
    for (const app of ["org.kde.konsole.desktop", "systemsettings.desktop"]) {
        if (applicationExists(app)) pins.push("applications:" + app);
    }
    general(panel.addWidget("org.kde.plasma.icontasks"), "launchers", pins);
    divider(false);
    panel.addWidget("org.kde.plasma.marginsseparator");
    panel.addWidget("org.kde.plasma.systemtray");
    const clock = panel.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("autoFontAndSize", false);
    clock.writeConfig("fontSize", 13);
    panel.addWidget("org.kde.plasma.showdesktop");

    const file = "/wallpapers/OrbitaGlassMarea/contents/images/3840x2160.png";
    const wallpaper = [userDataPath("data"), "/usr/local/share", "/usr/share"]
        .map(function (root) { return root + file; })
        .find(function (path) { return fileExists(path); });
    if (wallpaper) {
        for (const desktop of desktopsForActivity(currentActivity())) {
            desktop.wallpaperPlugin = "org.kde.image";
            desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
            desktop.writeConfig("Image", "file://" + wallpaper);
        }
    }
})();
