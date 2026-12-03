using AppImageDownloader.Core;
using AppImageDownloader.Windows;

namespace AppImageDownloader {
    public class Application : Adw.Application {
        private MainWindow? main_window;

        public Application() {
            Object(
                application_id: APPLICATION_ID,
                flags: ApplicationFlags.DEFAULT_FLAGS
            );
        }

        protected override void startup() {
            base.startup();
            var display = Gdk.Display.get_default();
            if (display != null) {
                Gtk.IconTheme.get_for_display(display)
                    .add_resource_path("/com/github/AppImageDownloader/icons");
            }
        }

        protected override void activate() {
            if (main_window == null) {
                main_window = new MainWindow(this);
            }
            main_window.present();
        }
    }
}
