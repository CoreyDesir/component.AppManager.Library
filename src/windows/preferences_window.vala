using AppImageDownloader.Core;

namespace AppImageDownloader.Windows {
    public class PreferencesWindow : Adw.PreferencesWindow {
        private Adw.ActionRow directory_row;
        private Adw.SwitchRow executable_row;
        private Adw.SwitchRow open_folder_row;

        public PreferencesWindow(Gtk.Window parent) {
            Object(
                transient_for: parent,
                modal: true,
                title: "Preferences",
                destroy_with_parent: true
            );
            var settings = AppSettings.get_default();

            var page = new Adw.PreferencesPage();
            page.title = "Downloads";
            page.icon_name = "folder-download-symbolic";

            var group = new Adw.PreferencesGroup();
            group.title = "Save location";
            group.description = "AppImages are saved as files. They are not installed into the system package database.";

            directory_row = new Adw.ActionRow();
            directory_row.title = "Download folder";
            directory_row.subtitle = AppSettings.display_path(settings.get_download_directory());
            var choose = new Gtk.Button.with_label("Choose");
            choose.valign = Gtk.Align.CENTER;
            choose.clicked.connect(on_choose_directory);
            directory_row.add_suffix(choose);
            directory_row.activatable_widget = choose;
            group.add(directory_row);

            executable_row = new Adw.SwitchRow();
            executable_row.title = "Mark files executable";
            executable_row.subtitle = "Sets the executable bit so the AppImage can be started from the file manager.";
            executable_row.active = settings.get_make_executable();
            executable_row.notify["active"].connect(() => {
                AppSettings.get_default().set_make_executable(executable_row.active);
            });
            group.add(executable_row);

            open_folder_row = new Adw.SwitchRow();
            open_folder_row.title = "Open folder after download";
            open_folder_row.active = settings.get_open_folder_after_download();
            open_folder_row.notify["active"].connect(() => {
                AppSettings.get_default().set_open_folder_after_download(open_folder_row.active);
            });
            group.add(open_folder_row);

            page.add(group);

            var search_group = new Adw.PreferencesGroup();
            search_group.title = "Search";
            search_group.description = "Recent searches stay on this computer. They are not sent to a catalog.";

            var history_row = new Adw.ActionRow();
            history_row.title = "Search history";
            history_row.subtitle = "Up to 20 recent searches.";
            var clear_history = new Gtk.Button.with_label("Clear");
            clear_history.valign = Gtk.Align.CENTER;
            clear_history.clicked.connect(() => {
                AppSettings.get_default().clear_search_history();
            });
            history_row.add_suffix(clear_history);
            history_row.activatable_widget = clear_history;
            search_group.add(history_row);

            page.add(search_group);
            add(page);
        }

        private void on_choose_directory() {
            var dialog = new Gtk.FileDialog();
            dialog.title = "Download folder";
            dialog.modal = true;
            var current = File.new_for_path(AppSettings.get_default().get_download_directory());
            if (current.query_exists()) {
                dialog.initial_folder = current;
            }
            dialog.select_folder.begin(this, null, (obj, res) => {
                try {
                    var folder = dialog.select_folder.end(res);
                    if (folder != null && folder.get_path() != null) {
                        AppSettings.get_default().set_download_directory(folder.get_path());
                        directory_row.subtitle = AppSettings.display_path(folder.get_path());
                    }
                } catch (Error e) {
                    if (!(e is IOError.CANCELLED)) {
                        warning("Could not choose a download folder: %s", e.message);
                    }
                }
            });
        }
    }
}
