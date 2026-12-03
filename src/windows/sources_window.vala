using AppImageDownloader.Core;

namespace AppImageDownloader.Windows {
    public class SourcesWindow : Adw.Window {
        public SourcesWindow(Gtk.Window parent) {
            Object(
                transient_for: parent,
                modal: true,
                title: "Catalog sources",
                default_width: 640,
                default_height: 560,
                destroy_with_parent: true
            );

            var toolbar = new Adw.ToolbarView();
            content = toolbar;
            var header = new Adw.HeaderBar();
            header.title_widget = new Adw.WindowTitle(
                "Catalog sources",
                "Repositories from the AppManager downloader note"
            );
            toolbar.add_top_bar(header);

            var page = new Adw.PreferencesPage();
            toolbar.content = page;

            var searched = new Adw.PreferencesGroup();
            searched.title = "Searched in the app";
            searched.description = "These catalogs are queried when you search or browse.";

            var linked = new Adw.PreferencesGroup();
            linked.title = "Open in the browser";
            linked.description = "These pages are part of the same note and do not publish a catalog this app can search.";

            foreach (var link in ReferenceLinks.all()) {
                var row = new Adw.ActionRow();
                row.title = link.title;
                row.subtitle = link.blurb;
                var button = new Gtk.Button.with_label("Open");
                button.valign = Gtk.Align.CENTER;
                button.add_css_class("flat");
                var url = link.url;
                button.clicked.connect(() => open_url(url));
                row.add_suffix(button);
                row.activatable_widget = button;
                if (link.searched) {
                    searched.add(row);
                } else {
                    linked.add(row);
                }
            }

            page.add(searched);
            page.add(linked);
        }

        private void open_url(string url) {
            try {
                AppInfo.launch_default_for_uri(url, null);
            } catch (Error e) {
                warning("Could not open %s: %s", url, e.message);
            }
        }
    }
}
