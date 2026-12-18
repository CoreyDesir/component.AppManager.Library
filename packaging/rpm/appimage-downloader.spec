Name:           appimage-downloader
Version:        2026.12.18
Release:        1%{?dist}
Summary:        Browse, search, and download AppImages

License:        GPL-3.0-or-later
URL:            https://github.com/CoreyDesir/component.AppManager.Library
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  meson >= 0.64.0
BuildRequires:  ninja-build
BuildRequires:  vala
BuildRequires:  gcc
BuildRequires:  pkgconfig(gtk4)
BuildRequires:  pkgconfig(libadwaita-1) >= 1.5
BuildRequires:  pkgconfig(gio-2.0) >= 2.74
BuildRequires:  pkgconfig(glib-2.0) >= 2.74
BuildRequires:  pkgconfig(json-glib-1.0)
BuildRequires:  pkgconfig(gee-0.8)
BuildRequires:  desktop-file-utils
BuildRequires:  glib2-devel

Requires:       curl
Requires:       xdg-utils
Requires:       hicolor-icon-theme
Recommends:     fuse-libs

%description
AppImage Downloader is a small GTK 4 and Libadwaita application for browsing
and searching public AppImage catalogs (AppImage Catalog, AppImageHub, AM,
Portable Linux Apps, Anylinux, Zap, and AppHub), resolving the newest release
for your CPU architecture, and saving a ready-to-run .AppImage into
~/Applications without touching the system package database.

%prep
%autosetup -n %{name}-%{version}

%build
%meson
%meson_build

%install
%meson_install

%check
%{_vpath_builddir}/src/appimage-downloader --version

%files
%doc README.md
%{_bindir}/appimage-downloader
%{_datadir}/applications/com.github.AppImageDownloader.desktop
%{_datadir}/metainfo/com.github.AppImageDownloader.metainfo.xml
%{_datadir}/glib-2.0/schemas/com.github.AppImageDownloader.gschema.xml
%{_datadir}/icons/hicolor/scalable/apps/com.github.AppImageDownloader.svg

%post
/usr/bin/glib-compile-schemas %{_datadir}/glib-2.0/schemas &>/dev/null || :
/usr/bin/update-desktop-database -q %{_datadir}/applications &>/dev/null || :

%postun
/usr/bin/glib-compile-schemas %{_datadir}/glib-2.0/schemas &>/dev/null || :
/usr/bin/update-desktop-database -q %{_datadir}/applications &>/dev/null || :

%changelog
* Fri Dec 18 2026 Corey Stedman <cordesir@gmail.com> - 2026.12.18-1
- Initial RPM package for AppImage Downloader 2026.12.18
