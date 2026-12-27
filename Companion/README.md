# Órbita Glass Dark — Apps 0.1.0

Preview for Bazzite 45 x86-64 with Plasma 6.8, Qt 6.12, KDE Union, the Breeze Union resources, Python 3 and native Dolphin and System Settings. Keep the KWin Blur effect enabled. This is a desktop integration for those two applications. It does not add blur to Flatpaks, other applications or launches made directly from the terminal.

## Download and install

1. Install the **Órbita Glass Dark Global Theme** for your user first. The installer requires its Store edition with Breeze controls. Installing just the Plasma Style is insufficient. If the global listing is not yet available, wait for it before installing this preview.
2. Download [Orbita-Glass-Apps-0.1.0.tar.gz](https://github.com/marvinduranr/Orbita-Glass/releases/download/apps-v0.1.0/Orbita-Glass-Apps-0.1.0.tar.gz) and the matching [.sha256](https://github.com/marvinduranr/Orbita-Glass/releases/download/apps-v0.1.0/Orbita-Glass-Apps-0.1.0.tar.gz.sha256) from [GitHub Releases](https://github.com/marvinduranr/Orbita-Glass/releases/tag/apps-v0.1.0). Choose the named asset. GitHub's source archives omit the compiled library.
3. In Dolphin, open the download folder and press F4. Verify the archive and extract it.

```sh
sha256sum -c Orbita-Glass-Apps-0.1.0.tar.gz.sha256 && tar -xzf Orbita-Glass-Apps-0.1.0.tar.gz
cd Orbita-Glass-Apps-0.1.0
python3 setup.py check
```

4. Review the code and continue only if verification and checks passed. Run as your regular desktop user.

```sh
python3 setup.py install
```

5. In System Settings → Global Theme, choose **Órbita Glass Dark — Apps**. Select **Appearance settings** only to keep your panels and widgets. If you already use another Union style, also select **Órbita Glass Dark — Apps** under Application Style. Save your work, sign out and sign back in once.
6. Open Dolphin and System Settings normally from the application menu. Switch to Breeze Dark to turn off glass. Select the Apps theme again to bring it back.

## What changes

The installer adds a separate copy of the Store theme, a Union style based on your system's Breeze resources, and per-user desktop entries that load the included native library into Dolphin and System Settings. An empty Union preference receives a default. Existing user launchers block installation to prevent overwrites. No login service or system files are installed. This preview does not include the optional motion and session helpers. Update the Apps copy by removing and reinstalling it after Store theme updates. Check compatibility again after Qt or Plasma upgrades.

## Removal and recovery

Keep the extracted folder. Select Breeze Dark first. If System Settings fails to open, run `/usr/bin/systemsettings` from Konsole to bypass the integration. From the extracted folder run the following command, then sign out and back in.

```sh
python3 setup.py uninstall
```

Removal checks installed files for edits and preserves the original Store edition. If you manually changed Application Style, reselect your preferred style. A previous development installation of Live has separate launchers and services. Do not install this preview over it.

## Source and licensing

MarvinNation, with AI assistance. Original code is MIT licensed and original styling artwork is CC BY 4.0. The installer keeps the local Breeze Union authors and BSD-2-Clause notice. The Store theme and its dependencies retain their own terms. Run `bash build.sh` inside this extracted package to rebuild the library with GCC C++20 and Qt 6 development headers. The repository build command is `bash Companion/build.sh /path/to/output`.
