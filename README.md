<div align="center">

<img src="data/icons/com.github.AppImageDownloader.svg" width="128" alt="AppImage Downloader icon">

# AppImage Downloader

**Search public AppImage catalogs, pick a release, and save a ready-to-run file.**

A small GTK 4 and Libadwaita application for browsing portable Linux apps without installing them into the system package database.

[![Version](https://img.shields.io/badge/version-0.1.0-7aa2ff?style=for-the-badge)](data/com.github.AppImageDownloader.metainfo.xml)
[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-2f71f9?style=for-the-badge)](#license)
[![Language](https://img.shields.io/badge/written%20in-Vala-7c3aed?style=for-the-badge)](https://vala.dev/)
[![UI](https://img.shields.io/badge/UI-GTK%204%20%2B%20Libadwaita-34d399?style=for-the-badge)](https://gnome.pages.gitlab.gnome.org/libadwaita/)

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

## License

GPL-3.0-or-later. See the `license` field in `meson.build` and the AppStream metainfo in `data/com.github.AppImageDownloader.metainfo.xml`.
