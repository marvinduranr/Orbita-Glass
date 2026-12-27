# Órbita Glass Dark for KDE Store

The Store edition uses Breeze widgets with the Órbita color scheme. The included Aurora splash, Plasma style, Aurorae decoration, task switcher, Órbita Libre icons, Glass Divider and Marea desktop do not require Union or a background service. Union controls, the other three wallpapers, application blur and session customizations are separate from this edition.

## Prepare the release

Run `python3 Store/build.py components /tmp/orbita-components` from the project root. Use a new output directory. This needs the system Breeze Dark color scheme and Python 3. Review licensing and credits before distributing.

| Archive | Store component | Product key |
| --- | --- | --- |
| plasma-themes.tar.gz | Plasma Style | plasma-themes |
| colorschemes.tar.gz | Color Scheme | colorschemes |
| aurorae.tar.gz | Aurorae Window Decoration | aurorae |
| kwinswitcher.tar.gz | Plasma 6 Task Switcher | kwinswitcher |
| plasmoids.tar.gz | Plasma 6 Widget | plasmoids |
| wallpaper.tar.gz | Marea wallpaper package | wallpaper |

Publish one product per component. Put its numeric product ID in products.json. The existing Órbita Libre product is 2384935. Verify each product offers the intended archive as its default download. Run `python3 Store/build.py release /tmp/orbita-release` to build the global archive with KPackage dependencies. Upload only the global archive under Global Themes (Plasma 6). Never upload TEST-ONLY.tar.gz. Do a final online test through Get New Global Themes with all live IDs before announcing the release.

## Install and remove

Once published, install from System Settings → Global Theme → Get New. Allow dependency downloads. Appearance settings keeps your current layout. Desktop and window layout replaces panels and widgets. To recover your existing layout later, save it before applying the full layout.

Optional backup from the repository:

    python3 Store/layout.py backup "$HOME/Orbita-before"

To uninstall, first select your previous global theme with appearance only. If you replaced the desktop layout, restore your own trusted backup from this computer. This replaces the Plasma panel and desktop configuration, including later edits, and restarts Plasma Shell. The utility keeps a safety copy under XDG_STATE_HOME/orbita-glass. It does not restore unrelated preferences or deleted wallpaper files.

    python3 Store/layout.py restore "$HOME/Orbita-before"

Remove Órbita Glass Dark from the installed items in Get New Global Themes. KDE manages the global package. Independently installed dependencies remain available to other themes. Remove unwanted components through their own Get New sections only after switching away from them and removing any references in the layout. These steps apply to the Store edition. They do not uninstall the separate Live service or the local installer.

## Isolated test

On Bazzite with rootless Podman configured, run `bash Store/tests/run.sh`. This creates a temporary remapped user, virtual Wayland compositor and temporary home. It uses the real KDE downloader for Órbita Libre. A test-only KPackage resolver supplies the other six packages locally using the installed provider types and archive destinations. The test applies both modes, returns to Breeze Dark, removes the global package, restores the saved layout with Plasma stopped and starts Plasma again. No local test can verify unpublished Store listings or their server-side file selection.

Run `bash Store/tests/run.sh --live` to build the release candidate and resolve all seven dependencies through KDE in an empty profile. This mode uses no local dependency handler. The global archive itself is local until the final Store listing is available.
