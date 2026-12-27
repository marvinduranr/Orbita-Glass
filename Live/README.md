# Live global theme integration

Build with GCC C++20 and Qt 6 Widgets, Quick, QuickWidgets and QML development headers on x86-64 Bazzite. Set QT_INCLUDE if the Qt include root differs. Run ./build.sh then ./install.sh after installing the global theme. This installs the desktop integration, divider widget, stylesheet and user service, then restarts Plasma Shell. Requires systemd user services and the Qt D-Bus command line tool.

The managed desktop entries load the library into Dolphin and System Settings only. Reopen old instances once after installation. The library reserves an alpha channel at startup and watches kdeglobals for changes to KDE/LookAndFeelPackage. It restores the prior stylesheet, masks, Quick clear colors and QML bindings when switching away. Direct binary launches and existing processes that predate installation bypass the library.

The motion service discovers panels containing the Glass Divider. It only enables the dividers, Kickoff scaling and task highlights for Órbita. The clock preference is saved on entry and restored on exit. The desktop layout and pinned applications stay in place.

Application Style reloads widget previews after palette and style changes. The selected tile follows external theme changes when no edits or removals are pending. Some Qt Quick controls can retain their initial styling until the application restarts. Recheck internal item names and Qt compatibility after Plasma upgrades.

The [session integration](../Session/README.md) styles the native lock and exit views while the global theme is selected. Read the upgrade and removal notes before deployment.

## Desktop effects

Live loads Órbita Glass Motion for the global theme and releases it on theme exit. The helper requests KWin blur for normal Dolphin and System Settings windows during interactive moves and resizes, including a 700 ms settling interval. It leaves Wobbly Windows and other user effects unchanged. An explicit setting for the helper in KWin takes priority over automatic management.

Keep Blur enabled for glass surfaces. If using Translucency, set moving window opacity to 100% to avoid fading the entire window, including text. Large deformations can expose a narrow unblurred edge because the blur region follows the window frame. Custom spring durations and third-party effects may require separate testing.
