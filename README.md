<div align="center">

<img src="data/icons/com.github.AppImageDownloader.svg" width="128" alt="AppImage Downloader icon">

# AppImage Downloader

**Search public AppImage catalogs, pick a release, and save a ready-to-run file.**

A small GTK 4 and Libadwaita application for browsing portable Linux apps without installing them into the system package database.

[![Version](https://img.shields.io/badge/version-2026.12.18-7aa2ff?style=for-the-badge)](data/com.github.AppImageDownloader.metainfo.xml)
[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-2f71f9?style=for-the-badge)](#license)
[![Language](https://img.shields.io/badge/written%20in-Vala-7c3aed?style=for-the-badge)](https://vala.dev/)
[![UI](https://img.shields.io/badge/UI-GTK%204%20%2B%20Libadwaita-34d399?style=for-the-badge)](https://gnome.pages.gitlab.gnome.org/libadwaita/)
[![Author](https://img.shields.io/badge/author-Corey%20Stedman-111827?style=for-the-badge&logo=github)](https://github.com/CoreyDesir)

By **Corey Stedman** ([@CoreyDesir](https://github.com/CoreyDesir) on GitHub)

</div>

> [!TIP]
> Open the window with no arguments, or stay in the terminal with `--search`, `--browse`, and `--resolve`.

---

## What it does

AppImage Downloader is a storefront for files that stay files. Search or browse a catalog, resolve the newest downloadable AppImage, and write it into `~/Applications` (or any folder you choose). After a download finishes you can open that folder or launch the file from the window.

| | |
| --- | --- |
| 🔎 **Search** | Match on name, slug, summary, categories, and GitHub repository. |
| 📚 **Browse** | Sample a catalog when you do not have a name in mind. |
| 🎯 **Filter** | One source, or every source at once. |
| ⬇️ **Download** | Resolve a direct `.AppImage` URL, including GitHub release assets. |
| ▶️ **Run** | Start a file you just saved, once it is marked executable. |
| 🗂️ **Keep it local** | Downloads are not registered with the system package manager. |

Catalog listings are cached for **12 hours**. Use **Reload** in the window, or `--refresh` on the command line, when you want a fresh copy.

> [!NOTE]
> Many AppImages need [FUSE](https://github.com/AppImage/appimagekit/wiki/fuse) before they will start. This app downloads the file and sets the executable bit. It does not install FUSE for you.

---

## Catalogs

Results can come from one source or from all of them. The command-line id is what you pass to `--source`.

| Catalog | `--source` | What is queried |
| --- | :---: | --- |
| 🟦 **AppImage Catalog** | `catalog` | [appimage.github.io](https://appimage.github.io/) `feed.json` |
| 🟪 **AppImageHub** | `hub` | [api.appimagehub.com](https://www.appimagehub.com/) OCS content API |
| 🟩 **AM** | `am` | [ivan-hc/AM](https://github.com/ivan-hc/AM) architecture AppImage list |
| 🟧 **Portable Linux Apps** | `pla` | [portable-linux-apps.github.io](https://portable-linux-apps.github.io/en/apps.html) `apps.json` |
| 🟥 **Anylinux** | `anylinux` | [Anylinux metadata](https://pkgforge-dev.github.io/Anylinux-Metadata/) catalog |
| 🟨 **Zap** | `zap` | [get-appimage](https://github.com/srevinsaju/zap) index |
| 🩵 **AppHub** | `apphub` | [AppHub API](https://xlc-dev.github.io/apphub/), then each project's release |

`all` is the default and queries every catalog above.

AM publishes a separate list per CPU family. The app asks `uname -m` and requests **aarch64**, **i686**, or **x86_64**. Anything else uses the x86_64 list, which AM treats as the default.

---

## Window

The main window is an Adwaita application titled **AppImage Downloader**.

1. Type a name and press **Search**, or press **Browse** to sample the selected source.
2. Narrow the list with **Show**: all sources, or a single catalog.
3. Select a row and press **Download**. Double-clicking a row starts the same download.
4. A progress bar pulses while the release URL is resolved and the file is written.
5. A banner names the saved path and offers **Open folder**. **Run** launches that file.

The header menu opens three dialogs:

- **Preferences** chooses the download folder, whether new files are marked executable (`0755` by default), and whether the folder opens when a download finishes.
- **Catalog sources** lists the stores this app searches, plus related project pages that open in the browser.
- **About** shows the version, architecture, download folder, and links to the catalogs.

The default folder is `~/Applications`. An empty GSettings value means that default. `~` in a custom path is expanded to your home directory.

---

## Command line

```text
appimage-downloader [OPTION...]
```

With no options, the window opens.

| Option | Effect |
| --- | --- |
| `--search TERM` | Print matching listings. |
| `--browse` | Print a sample from the catalogs. |
| `--source ID` | `catalog`, `hub`, `am`, `pla`, `anylinux`, `zap`, `apphub`, or `all`. |
| `--resolve` | Also print a download URL for the first listing. |
| `--refresh` | Ignore cached catalogs. |
| `--version` | Print the version. |
| `--help` | Show this help. |

Each listing is one tab-separated line: source, title, then a short summary. A resolved download looks like this:

```text
download	Inkscape	https://example.com/Inkscape.AppImage
```

```bash
appimage-downloader --search inkscape
appimage-downloader --browse --source catalog
appimage-downloader --search firefox --source zap --resolve --refresh
```

---

## Build

You need Meson 0.64 or newer, a Vala compiler, and the GNOME libraries below.

| Package | Minimum |
| --- | --- |
| `meson` | 0.64.0 |
| `vala` | GLib target 2.74 |
| `gtk4` | GTK 4 |
| `libadwaita-1` | 1.5 |
| `glib-2.0` / `gio-2.0` | 2.74 |
| `json-glib-1.0` | |
| `gee-0.8` | |
| `glib-compile-schemas` | used at build time |

Fedora example:

```bash
sudo dnf install meson vala gcc pkgconf gtk4-devel libadwaita-devel json-glib-devel libgee-devel
```

### User install (no root required)

Installing into `$HOME/.local` requires no `sudo` and installs the binary, desktop launcher, icon, metainfo, and compiled GSettings schema under your home directory.

First-time setup:

```bash
cd ~/Workspace/Components/component.AppManager.Library
meson setup build/meson --prefix=$HOME/.local
meson compile -C build/meson
meson install -C build/meson
update-desktop-database ~/.local/share/applications
```

Rebuild and run:

```bash
cd ~/Workspace/Components/component.AppManager.Library
meson compile -C build/meson && meson install -C build/meson
export PATH="$HOME/.local/bin:$PATH"
appimage-downloader
```

### Usage

```bash
export PATH="$HOME/.local/bin:$PATH"
appimage-downloader                              # Launch GUI
appimage-downloader --search inkscape            # Search catalogs
appimage-downloader --browse --source catalog    # Browse a catalog
appimage-downloader --version
```

### System-wide build (`/usr/local`)

`meson compile` and `meson install` only work after `meson setup` has created the `build` directory. That setup writes `build.ninja` and `meson-info/` into the folder. If `build` is missing, Meson reports that the current directory is not a build directory. Configure it first, then compile and install:

```bash
meson setup build && meson compile -C build && meson install -C build
```

The same steps one at a time:

```bash
meson setup build
meson compile -C build
meson install -C build
```

The default install prefix is `/usr/local`. The install step may need `sudo` if that directory is not writable:

```bash
meson setup build && meson compile -C build && sudo meson install -C build
```

`meson install` copies the binary, desktop file, icon, metainfo, and GSettings schema, then compiles schemas and updates the desktop database. The application id is `com.github.AppImageDownloader`.

Run the built binary without installing:

```bash
./build/src/appimage-downloader
```

---

## Distribution packages

Build standalone **deb**, **rpm**, **Flatpak**, **Snap**, and **AppImage** packages from the repository root (modeled on [`Applications/ApkManager`](https://github.com/GreenfireInc/ApkManager)):

```bash
chmod +x scripts/build-packages.sh packaging/make-dist.sh packaging/appimage/build-appimage.sh
./scripts/build-packages.sh deb        # Debian / Ubuntu / Mint (.deb)
./scripts/build-packages.sh rpm        # Fedora / RHEL / openSUSE (.rpm + .src.rpm)
./scripts/build-packages.sh flatpak    # Flatpak bundle (.flatpak)
./scripts/build-packages.sh snap       # Snap package (.snap)
./scripts/build-packages.sh appimage   # Portable AppImage (.AppImage)
./scripts/build-packages.sh all        # Build every format supported on this host
```

All built artifacts are written to `dist/`. See [`docs/deployment/20261218.deployment.appimagedownloader.standalone-packaging.gemini-4-argon.md`](docs/deployment/20261218.deployment.appimagedownloader.standalone-packaging.gemini-4-argon.md) for the complete packaging manifests, spec files, and recipes.

### Debian (`.deb`)

```bash
# Host dependencies
sudo apt install build-essential debhelper meson ninja-build valac pkg-config \
  libgtk-4-dev libadwaita-1-dev libglib2.0-dev libjson-glib-dev libgee-0.8-dev \
  curl desktop-file-utils libglib2.0-bin devscripts

# Build & install
./scripts/build-packages.sh deb
sudo apt install ./dist/appimage-downloader_2026.12.18-1_amd64.deb
```

### RPM (`.rpm`)

```bash
# Host dependencies (Fedora)
sudo dnf install rpm-build meson ninja-build vala gcc pkgconf-pkg-config \
  gtk4-devel libadwaita-devel glib2-devel json-glib-devel libgee-devel \
  curl desktop-file-utils

# Build & install
./scripts/build-packages.sh rpm
sudo dnf install ./dist/appimage-downloader-2026.12.18-1.*.x86_64.rpm
```

### Flatpak (`.flatpak`)

```bash
# Host dependencies
sudo dnf install flatpak flatpak-builder   # or: sudo apt install flatpak flatpak-builder
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Build, install & run
./scripts/build-packages.sh flatpak
flatpak install --user dist/com.github.AppImageDownloader-2026.12.18.flatpak
flatpak run com.github.AppImageDownloader
```

### Snap (`.snap`)

```bash
# Host dependencies
sudo snap install snapcraft --classic

# Build, install & run
./scripts/build-packages.sh snap
sudo snap install --dangerous dist/appimage-downloader_2026.12.18_amd64.snap
appimage-downloader
```

### AppImage (`.AppImage`)

```bash
# Install linuxdeploy, linuxdeploy-plugin-gtk.sh, and appimagetool into ~/.local/bin
chmod +x scripts/install-appimage-tools.sh
./scripts/install-appimage-tools.sh
export PATH="$HOME/.local/bin:$PATH"

# Build & run
./scripts/build-packages.sh appimage
chmod +x dist/AppImageDownloader-2026.12.18-x86_64.AppImage
./dist/AppImageDownloader-2026.12.18-x86_64.AppImage
```

---

## Preferences

Stored in the `com.github.AppImageDownloader` schema:

| Key | Default | Meaning |
| --- | --- | --- |
| `download-directory` | empty → `~/Applications` | Folder where AppImages are saved. |
| `make-executable` | `true` | Set the executable bit after a successful download. |
| `open-folder-after-download` | `false` | Open the folder when a download finishes. |

The folder is created if it does not exist. A download is written to a `.part` file and moved into place only after the transfer completes, so a cancelled download does not leave a half-written AppImage at the final name.

---

## Layout

```text
src/
  main.vala                 window or command line
  cli.vala                  --search, --browse, --resolve
  application.vala
  core/                     catalogs, cache, settings, release URLs
  windows/                  main window, preferences, sources, about
  utils/                    HTTP client and text helpers
data/
  desktop entry, metainfo, icon, GSettings schema
```

---

## Inspired by ApkManager

AppImage Downloader was modeled on [**ApkManager**](https://github.com/GreenfireInc/ApkManager) (`git@github.com:GreenfireInc/ApkManager.git` / `https://github.com/GreenfireInc/ApkManager.git`), a native GTK 4 and Libadwaita desktop application for inspecting, decoding, and downloading Android APK files on Linux.

In ApkManager, the **Get APKs** window (`src/windows/get_apks_window.vala`) lets you search and download APK packages across multiple public repositories (F-Droid, IzzyOnDroid, Aptoide, OpenAPK, APKMirror, and Uptodown) from a single unified interface. AppImage Downloader takes that multi-repository store window and turns it into a standalone application aimed at portable Linux `.AppImage` bundles instead of `.apk` packages.

### How they are similar

| Area | ApkManager (`Get APKs`) | AppImage Downloader |
| --- | --- | --- |
| **Stack & language** | Vala, Meson, GTK 4, Libadwaita, JSON-GLib, libgee | Same Vala + Meson + GTK 4 / Libadwaita stack |
| **Project layout** | `meson.build`, `data/` (desktop entry, metainfo, GSettings schema, icons), and `src/` split into `core/`, `utils/`, and `windows/` | Same directory and module structure (`src/core/`, `src/utils/`, `src/windows/`, `data/`) |
| **Multi-source storefront** | Queries multiple Android APK stores at once or filters to a single store | Queries seven AppImage catalogs (`catalog`, `hub`, `am`, `pla`, `anylinux`, `zap`, `apphub`) at once or filters to one |
| **Direct artifact resolution** | Resolves store listings to direct `.apk` download URLs and saves them locally | Resolves catalog listings, AM scripts, and GitHub releases to direct `.AppImage` URLs for the host CPU architecture |
| **Local, rootless workflow** | Installs both the app itself (`--prefix=$HOME/.local`) and downloaded packages in user space without root | Installs into `$HOME/.local` without `sudo` and saves portable `.AppImage` files into `~/Applications` (marked `0755`) without touching the system package manager |
| **Settings & dialogs** | GSettings-backed Preferences, repository/source references, and Adwaita About dialog | GSettings-backed Preferences (`com.github.AppImageDownloader`), Catalog sources dialog, and Adwaita About dialog crediting ApkManager |

---

## Integration into AppManager (`toContribute/toContribute.kem-a.AppManager`)

This project was built as a self-contained component to be integrated into [**AppManager**](https://github.com/kem-a/AppManager) (`toContribute/toContribute.kem-a.AppManager`), bringing built-in catalog browsing, search, and one-click AppImage acquisition directly into AppManager alongside its existing drag-and-drop and `appimg://` installation flows.

Both projects share the exact same **Vala + Meson + GTK 4 + Libadwaita + JSON-GLib + libgee** stack and `src/{core,utils,windows}/` directory layout, so the modules map cleanly into AppManager's tree.

### Where each piece fits in `toContribute/toContribute.kem-a.AppManager`

| Component in `component.AppManager.Library` | Target location in `toContribute.kem-a.AppManager` | How it integrates |
| --- | --- | --- |
| `src/core/catalog_entry.vala`<br>`src/core/catalog_browser.vala`<br>`src/core/catalog_cache.vala`<br>`src/core/json_fields.vala`<br>`src/core/release_resolver.vala`<br>`src/core/reference_links.vala` | `src/core/` (added to `core_sources` in `meson.build` under `namespace AppManager.Core`) | Provides multi-catalog querying (`catalog`, `hub`, `am`, `pla`, `anylinux`, `zap`, `apphub`), 12-hour JSON caching in `~/.cache/app-manager/`, and architecture-aware direct `.AppImage` URL resolution. Can reuse AppManager's `TlsSession` / `libsoup-3.0` session and optional GitHub token from `src/core/token_store.vala` (`GitHubClient`) to avoid GitHub API rate limits. |
| `src/windows/main_window.vala`<br>`src/windows/sources_window.vala` | `src/windows/get_appimages_window.vala` (or pushed as an `Adw.NavigationPage` inside `MainWindow.navigation_view`, registered in `src/meson.build` `app_ui_sources`) | Opens as a **Get AppImages** / **Browse Catalogs** view from `src/windows/main_window.vala`—accessible via the header bar, the primary menu (`build_menu_model()` alongside `Install AppImage…` and `Import AppImages…`), and the empty-state page (`empty_state_page`). |
| Download → Install handoff (`ReleaseResolver.download_entry`) | `src/core/installer.vala` (`Installer.install`) & `src/windows/drop_window.vala` / `src/core/appimg_link.vala` | Instead of only saving the `.AppImage` and setting `0755`, a completed download in AppManager hands the resolved `.AppImage` (or its URL/checksum, matching `AppimgLink`) directly to `Installer.install()`—or opens `DropWindow`—so AppManager extracts the desktop entry and icon, applies AppHub sandbox policies (`AppHubPolicy`), records the update source in `InstallationRegistry`, and tracks the app for background/zsync updates. |
| `data/com.github.AppImageDownloader.gschema.xml` (`search-history`, catalog cache preferences) | `data/com.github.AppManager.gschema.xml` & `src/windows/preferences_window.vala` | Merges the `search-history` (`aa{sv}`) key and catalog settings into AppManager's existing GSettings schema and Preferences dialog. |
| `src/cli.vala` (`--search`, `--browse`, `--source`, `--resolve`, `--refresh`) | `src/main.vala` & `src/application.vala` CLI flag handling | Extends `app-manager` CLI flags alongside `app-manager install`, `update`, and `--update-check` so users can search catalogs and resolve/install AppImages from the terminal. |

### End-to-end flow inside AppManager

1. **Discover:** User clicks **Get AppImages…** in AppManager's main window or menu, searches or browses across the seven catalogs, and picks an application.
2. **Resolve:** `ReleaseResolver` resolves the listing to the latest architecture-matching `.AppImage` asset (using AppManager's stored GitHub token from `TokenStore` when querying GitHub releases).
3. **Install & Sandbox:** The downloaded file is passed into `Installer.install()`, which places it in `~/Applications`, wires up `~/.local/share/applications` desktop entries and icons, applies any matching AppHub sandbox template, and registers the release source in `InstallationRegistry` so AppManager's updater can keep it up to date.

---

## Author

**Corey Stedman**

- GitHub: [@CoreyDesir](https://github.com/CoreyDesir) — [github.com/CoreyDesir](https://github.com/CoreyDesir)
- This project: [CoreyDesir/component.AppManager.Library](https://github.com/CoreyDesir/component.AppManager.Library)

---

## License

GPL-3.0-or-later. See the `license` field in `meson.build` and the AppStream metainfo in `data/com.github.AppImageDownloader.metainfo.xml`.
