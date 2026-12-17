namespace AppImageDownloader.Core {
    public class ReferenceLink : Object {
        public string title { get; construct; }
        public string url { get; construct; }
        public string blurb { get; construct; }
        public bool searched { get; construct; }

        public ReferenceLink(string title, string url, string blurb, bool searched) {
            Object(title: title, url: url, blurb: blurb, searched: searched);
        }
    }

    public class ReferenceLinks : Object {
        // The idea note lists storefronts, package managers, and submission pages.
        // `searched` marks the ones this app queries. The others are opened in the browser.
        public static ReferenceLink[] all() {
            return {
                new ReferenceLink(
                    "AppImage Catalog",
                    "https://appimage.github.io/",
                    "Official catalog. Searched from feed.json.",
                    true
                ),
                new ReferenceLink(
                    "AppImageHub",
                    "https://www.appimagehub.com/",
                    "OCS store. Searched through api.appimagehub.com.",
                    true
                ),
                new ReferenceLink(
                    "AM",
                    "https://github.com/ivan-hc/AM",
                    "AppImage package manager. Searched from its architecture AppImage list.",
                    true
                ),
                new ReferenceLink(
                    "Portable Linux Apps",
                    "https://portable-linux-apps.github.io/en/apps.html",
                    "Public catalog of the AM database. Searched from apps.json.",
                    true
                ),
                new ReferenceLink(
                    "Anylinux AppImages",
                    "https://pkgforge-dev.github.io/Anylinux-AppImages/",
                    "pkgforge AppImages. Searched from the Anylinux metadata catalog.",
                    true
                ),
                new ReferenceLink(
                    "Anylinux metadata",
                    "https://pkgforge-dev.github.io/Anylinux-Metadata/",
                    "AppStream catalog used to browse Anylinux downloads.",
                    true
                ),
                new ReferenceLink(
                    "Zap",
                    "https://github.com/srevinsaju/zap",
                    "AppImage package manager. Searched from the get-appimage index.",
                    true
                ),
                new ReferenceLink(
                    "AppHub",
                    "https://xlc-dev.github.io/apphub/",
                    "Static AppImage store. Searched from the AppHub API, then downloaded from each release.",
                    true
                ),
                new ReferenceLink(
                    "Anylinux repository",
                    "https://github.com/pkgforge-dev/Anylinux-AppImages",
                    "Source repository for the Anylinux AppImage builds.",
                    false
                ),
                new ReferenceLink(
                    "AppImage catalog repository",
                    "https://github.com/AppImage/appimage.github.io",
                    "Data files behind appimage.github.io.",
                    false
                ),
                new ReferenceLink(
                    "AppImagePool",
                    "https://github.com/prateekmedia/appimagepool",
                    "Another AppImageHub client. This app talks to that catalog directly.",
                    false
                ),
                new ReferenceLink(
                    "FUSE",
                    "https://github.com/AppImage/appimagekit/wiki/fuse",
                    "Many AppImages need FUSE in order to run.",
                    false
                ),
                new ReferenceLink(
                    "ArtCraft apps",
                    "https://getartcraft.com/apps",
                    "Listed in the idea note. No stable catalog API, so it stays a link.",
                    false
                ),
                new ReferenceLink(
                    "storytold",
                    "https://github.com/storytold",
                    "Listed in the idea note.",
                    false
                ),
                new ReferenceLink(
                    "Submit an AppImage",
                    "https://github.com/AppImage/appimage.github.io#how-to-submit-appimages-to-the-catalog",
                    "How to add an application to the official catalog.",
                    false
                ),
                new ReferenceLink(
                    "New catalog data file",
                    "https://github.com/AppImage/appimage.github.io/new/master/data",
                    "GitHub form for a new catalog entry.",
                    false
                ),
                new ReferenceLink(
                    "AppManager",
                    "https://github.com/kem-a/AppManager",
                    "Referenced by the idea note and by ApkManager.",
                    false
                )
            };
        }
    }
}
