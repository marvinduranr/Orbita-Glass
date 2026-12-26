# Órbita Glass Dark for KDE Union

Personal Plasma 6.8 prototype. Requires KDE Union, the installed Breeze Union style and Breeze Dark color scheme, and the Órbita global theme. Run bash install.sh from this directory after installing the updated System Settings bridge. The builder uses the local Breeze files and preserves their notices. Install only the generated Union style and color scheme. Never distribute the test profile.

The installer backs up KDE settings under ~/.local/share/orbita-glass and sets the Union package ID in the per-user KDE defaults. The look-and-feel preset selects Union and OrbitaGlassDark. An explicit style override takes priority. Restart applications to reload controls and bridges. Only the Dolphin and System Settings bridges request compositor blur.

To switch back manually, select Oxygen under Application Style and Breeze Dark under Colors. The preset continues to reference Union until its previous defaults file is restored.
