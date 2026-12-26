# Session surfaces for Órbita Glass Dark

The optional Live installer includes this integration for Plasma 6.8. The user service checks the global theme and the configured shell on each activation. No desktop layout or panel configuration is installed by this module.

With the standard Plasma desktop selected, a managed link in the user plasma/shells directory exposes a local copy of the installed shell under its original ID. The builder inserts decorative QML in the native lock screen and exit views. Authentication, session actions and countdowns stay under KDE control. Layout migration scripts are excluded to avoid running them twice under different paths. Other themes remove the managed link. Existing third-party local packages are left alone.

The link shadows the system shell while active. After a Plasma update, run `systemctl --user start orbita-motion.service` to refresh the generated copy before testing. Switch to Breeze before major upgrades so Plasma can run distribution layout migrations. Test in a disposable session before distributing. Do not package the generated copy.

For recovery or removal, switch away from Órbita and run `python3 ~/.local/share/orbita-glass/Session/sync.py --disable` before removing the Live files. This detaches only the managed link. An active watcher will reapply the integration when Órbita is selected.

For independent preview builds, use `python3 Session/build.py /path/to/empty-directory`. This produces a separate test package with its own ID. Do not select that ID as the desktop shell.
