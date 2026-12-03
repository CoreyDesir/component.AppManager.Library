using AppImageDownloader.Core;

namespace AppImageDownloader.Windows {
    public class AboutWindow : Object {
        public static void present(Gtk.Window parent) {
            var about = new Adw.AboutDialog();
            about.application_name = APPLICATION_NAME;
            about.application_icon = APPLICATION_ID;
            about.version = APPLICATION_VERSION;
            about.comments = "Browse, search, and download AppImages from public catalogs.";
            about.developer_name = "AppImage Downloader";
            about.license_type = Gtk.License.GPL_3_0;
            about.website = "https://appimage.org/";
            about.copyright = "Modeled on the ApkManager Get APKs window.";

            string[] credits = {};
            foreach (var link in ReferenceLinks.all()) {
                if (link.searched) {
                    credits += "%s %s".printf(link.title, link.url);
                    about.add_link(link.title, link.url);
                }
            }
            about.add_credit_section("Catalogs", credits);
            about.add_credit_section("Application", {
                "ApkManager, whose store window this application follows"
            });
            about.debug_info = "Version: %s\nArchitecture: %s\nDownload folder: %s\n".printf(
                APPLICATION_VERSION,
                HostInfo.arch(),
                AppSettings.get_default().get_download_directory()
            );
            about.debug_info_filename = "appimage-downloader-debug.txt";
            about.present(parent);
        }
    }
}
