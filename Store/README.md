# Órbita Glass Dark for KDE Store

The Store edition uses Breeze widgets with the Órbita color scheme. The included Aurora splash, Plasma style, Aurorae decoration, task switcher, Órbita Libre icons, Glass Divider and Marea desktop do not require Union or a background service. Union controls, the other three wallpapers, application blur and session customizations are separate from this edition.

## Release candidate 1.0.0-rc.2

See the [user guide](INSTALL.md) and [component license map](CREDITS.md). Run these commands from a clean checkout on Bazzite with Python 3 and the Breeze Dark color scheme. Use a new output directory.

    python3 Store/build.py rc /tmp/orbita-rc2
    (cd /tmp/orbita-rc2 && sha256sum -c *.sha256)

The global archive contains its own installation guide, credits, Aurora notices and license texts. The six component archives alongside it are separate uploads. KDE fetches the six required dependencies by ID from products.json. The Union Application Style and Apps preview stay optional.

## Prepare the release

Run `python3 Store/build.py components /tmp/orbita-components` from the project root. Use a new output directory. This needs the system Breeze Dark color scheme and Python 3. Review licensing and credits before distributing.

| Archive | Store component | Product key |
| --- | --- | --- |
| plasma-themes.tar.gz | Plasma Style | plasma-themes |
| colorschemes.tar.gz | Color Scheme | colorschemes |
| aurorae.tar.gz | Aurorae Window Decoration | aurorae |
| kwinswitcher.tar.gz | Plasma 6 Task Switcher | kwinswitcher |
| Orbita-Glass-Divider-0.2.1.plasmoid | Optional Plasma 6 Widget | plasmoids |
| wallpaper.tar.gz | Marea wallpaper package | wallpaper |

Keep the published IDs in products.json in sync with the component listings. The existing Órbita Libre product is 2384935. Verify each product offers the intended archive as its default download. After the live candidate test passes, run `python3 Store/build.py release /tmp/orbita-release` to build the global archive with KPackage dependencies. Upload only the global archive under Global Themes (Plasma 6). Never upload TEST-ONLY.tar.gz. Do a final online test through Get New Global Themes with all live IDs before announcing the release.

## Isolated test

On Bazzite with rootless Podman configured, run `bash Store/tests/run.sh`. This creates a temporary remapped user, virtual Wayland compositor and temporary home. It uses the real KDE downloader for Órbita Libre. A test-only KPackage resolver supplies the other five required packages locally and the test installs Glass Divider separately using the installed provider types and archive destinations. The test applies both modes, returns to Breeze Dark, removes the global package, restores the saved layout with Plasma stopped and starts Plasma again. No local test can verify unpublished Store listings or their server-side file selection.

Run `bash Store/tests/run.sh --live` to build the release candidate and resolve all six required dependencies through KDE in an empty profile. This mode uses no local dependency handler. The global archive itself is local until the final Store listing is available.
