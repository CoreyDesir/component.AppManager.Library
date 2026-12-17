using AppImageDownloader.Core;
using AppImageDownloader.Utils;

namespace AppImageDownloader.Windows {
    public class MainWindow : Adw.ApplicationWindow {
        private CatalogBrowser browser = new CatalogBrowser();
        private Gtk.SearchEntry search_entry;
        private Gtk.Button search_button;
        private Gtk.Button browse_button;
        private Gtk.Spinner search_spinner;
        private Gtk.DropDown source_filter;
        private Gtk.Label status_label;
        private Gtk.Label folder_label;
        private Gtk.ListBox results_list;
        private Gtk.ProgressBar download_progress;
        private Gtk.Button download_button;
        private Gtk.Button run_button;
        private Gtk.Button cancel_button;
        private Adw.Banner saved_banner;
        private Gee.ArrayList<CatalogEntry> results = new Gee.ArrayList<CatalogEntry>();
        private Gee.HashMap<string, string> saved_files = new Gee.HashMap<string, string>();
        private CatalogEntry? selected_entry;
        private string? saved_path;
        private Cancellable? search_cancellable;
        private Cancellable? download_cancellable;
        private bool populating = false;
        private bool has_last_query = false;
        private bool last_was_browse = false;
        private string last_query = "";
        private IconQueue icon_queue = new IconQueue();

        public MainWindow(Adw.Application app) {
            Object(application: app, title: APPLICATION_NAME, default_width: 860, default_height: 640);
            build_ui();
            close_request.connect(() => {
                if (search_cancellable != null) {
                    search_cancellable.cancel();
                }
                if (download_cancellable != null) {
                    download_cancellable.cancel();
                }
                return false;
            });
        }

        private void build_ui() {
            var toolbar = new Adw.ToolbarView();
            content = toolbar;

            var header = new Adw.HeaderBar();
            header.title_widget = new Adw.WindowTitle(
                APPLICATION_NAME,
                "AppImage Catalog, AppImageHub, AM, Portable Linux Apps, Anylinux, and Zap"
            );
            toolbar.add_top_bar(header);

            var refresh = new Gtk.Button.from_icon_name("view-refresh-symbolic");
            refresh.tooltip_text = "Reload the last search";
            refresh.clicked.connect(on_refresh_clicked);
            header.pack_start(refresh);

            var menu_button = new Gtk.MenuButton();
            menu_button.icon_name = "open-menu-symbolic";
            menu_button.tooltip_text = "Menu";
            menu_button.add_css_class("flat");
            var menu = new Menu();
            menu.append("Preferences", "win.preferences");
            menu.append("Catalog sources", "win.sources");
            menu.append("About AppImage Downloader", "win.about");
            menu.append("Quit", "app.quit");
            menu_button.menu_model = menu;
            header.pack_end(menu_button);

            var preferences_action = new SimpleAction("preferences", null);
            preferences_action.activate.connect(() => {
                new PreferencesWindow(this).present();
            });
            add_action(preferences_action);

            var sources_action = new SimpleAction("sources", null);
            sources_action.activate.connect(() => {
                new SourcesWindow(this).present();
            });
            add_action(sources_action);

            var about_action = new SimpleAction("about", null);
            about_action.activate.connect(() => {
                AboutWindow.present(this);
            });
            add_action(about_action);

            var root = new Gtk.Box(Gtk.Orientation.VERTICAL, 12);
            root.margin_top = 12;
            root.margin_bottom = 12;
            root.margin_start = 12;
            root.margin_end = 12;
            toolbar.content = root;

            var search_row = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 8);
            search_entry = new Gtk.SearchEntry();
            search_entry.placeholder_text = "Search apps…";
            search_entry.hexpand = true;
            search_entry.activate.connect(on_search_clicked);
            search_row.append(search_entry);

            search_button = new Gtk.Button.with_label("Search");
            search_button.add_css_class("suggested-action");
            search_button.clicked.connect(on_search_clicked);
            search_row.append(search_button);

            browse_button = new Gtk.Button.with_label("Browse");
            browse_button.clicked.connect(on_browse_clicked);
            search_row.append(browse_button);

            search_spinner = new Gtk.Spinner();
            search_spinner.visible = false;
            search_row.append(search_spinner);
            root.append(search_row);

            var filter_row = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 8);
            var filter_label = new Gtk.Label("Show");
            filter_label.add_css_class("dim-label");
            filter_row.append(filter_label);

            string[] labels = { "All sources" };
            labels += CatalogSource.AM.label();
            labels += CatalogSource.ANYLINUX.label();
            labels += CatalogSource.APPHUB.label();
            labels += CatalogSource.APPIMAGE_CATALOG.label();
            labels += CatalogSource.APPIMAGEHUB.label();
            labels += CatalogSource.PORTABLE_LINUX_APPS.label();
            labels += CatalogSource.ZAP.label();
            source_filter = new Gtk.DropDown.from_strings(labels);
            filter_row.append(source_filter);
            root.append(filter_row);

            status_label = new Gtk.Label("Search for an application, or browse a catalog.");
            status_label.xalign = 0;
            status_label.wrap = true;
            status_label.add_css_class("dim-label");
            root.append(status_label);

            folder_label = new Gtk.Label("");
            folder_label.xalign = 0;
            folder_label.wrap = true;
            folder_label.add_css_class("dim-label");
            root.append(folder_label);
            refresh_folder_label();
            notify["is-active"].connect(() => {
                if (is_active) {
                    refresh_folder_label();
                }
            });

            saved_banner = new Adw.Banner("");
            saved_banner.revealed = false;
            saved_banner.button_label = "Open folder";
            saved_banner.button_clicked.connect(on_open_saved_folder);
            root.append(saved_banner);

            var scrolled = new Gtk.ScrolledWindow();
            scrolled.vexpand = true;
            scrolled.hscrollbar_policy = Gtk.PolicyType.NEVER;
            scrolled.vscrollbar_policy = Gtk.PolicyType.AUTOMATIC;
            results_list = new Gtk.ListBox();
            results_list.selection_mode = Gtk.SelectionMode.SINGLE;
            results_list.show_separators = true;
            results_list.set_placeholder(new Adw.StatusPage() {
                icon_name = "system-search-symbolic",
                title = "No results yet",
                description = "Search the AppImage catalogs, or browse one source at a time."
            });
            results_list.row_selected.connect(on_row_selected);
            results_list.row_activated.connect((row) => on_download_clicked());
            scrolled.child = results_list;
            root.append(scrolled);

            download_progress = new Gtk.ProgressBar();
            download_progress.visible = false;
            download_progress.pulse_step = 0.08;
            root.append(download_progress);

            var button_row = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 8);
            download_button = new Gtk.Button.with_label("Download");
            download_button.sensitive = false;
            download_button.hexpand = true;
            download_button.add_css_class("suggested-action");
            download_button.clicked.connect(on_download_clicked);
            button_row.append(download_button);

            run_button = new Gtk.Button.with_label("Run");
            run_button.sensitive = false;
            run_button.clicked.connect(on_run_clicked);
            button_row.append(run_button);

            cancel_button = new Gtk.Button.with_label("Cancel");
            cancel_button.visible = false;
            cancel_button.clicked.connect(on_cancel_download);
            button_row.append(cancel_button);
            root.append(button_row);
        }

        private CatalogSource[] selected_sources() {
            switch (source_filter.get_selected()) {
            case 1:
                return { CatalogSource.AM };
            case 2:
                return { CatalogSource.ANYLINUX };
            case 3:
                return { CatalogSource.APPHUB };
            case 4:
                return { CatalogSource.APPIMAGE_CATALOG };
            case 5:
                return { CatalogSource.APPIMAGEHUB };
            case 6:
                return { CatalogSource.PORTABLE_LINUX_APPS };
            case 7:
                return { CatalogSource.ZAP };
            default:
                return {
                    CatalogSource.AM,
                    CatalogSource.ANYLINUX,
                    CatalogSource.APPHUB,
                    CatalogSource.APPIMAGE_CATALOG,
                    CatalogSource.APPIMAGEHUB,
                    CatalogSource.PORTABLE_LINUX_APPS,
                    CatalogSource.ZAP
                };
            }
        }

        private void on_search_clicked() {
            var query = search_entry.get_text().strip();
            if (query == "") {
                status_label.set_text("Enter a search term, or choose Browse.");
                return;
            }
            start_query(query, false, false);
        }

        private void on_browse_clicked() {
            start_query("", true, false);
        }

        private void on_refresh_clicked() {
            if (!has_last_query) {
                start_query("", true, true);
                return;
            }
            start_query(last_query, last_was_browse, true);
        }

        private void start_query(string query, bool browse, bool force) {
            if (search_cancellable != null) {
                search_cancellable.cancel();
            }
            search_cancellable = new Cancellable();
            has_last_query = true;
            last_query = query;
            last_was_browse = browse;
            search_spinner.visible = true;
            search_spinner.start();
            search_button.sensitive = false;
            browse_button.sensitive = false;
            download_button.sensitive = false;
            selected_entry = null;
            clear_results();
            status_label.set_text(browse ? "Loading catalogs…" : "Searching…");
            run_query.begin(query, browse, force, search_cancellable);
        }

        private async void run_query(string query, bool browse, bool force, Cancellable cancellable) {
            var sources = selected_sources();
            var limit = query.strip() == "" ? BROWSE_LIMIT : SEARCH_LIMIT;
            if (sources.length > 1 && query.strip() == "") {
                limit = BROWSE_ALL_LIMIT;
            }
            var found = new Gee.ArrayList<CatalogEntry>();
            int failures = 0;
            string failure_note = "";

            foreach (var source in sources) {
                if (cancellable.is_cancelled()) {
                    return;
                }
                status_label.set_text("%s %s…".printf(browse ? "Browsing" : "Searching", source.label()));
                try {
                    var part = yield browser.query(source, query, limit, force, cancellable);
                    foreach (var entry in part) {
                        found.add(entry);
                    }
                } catch (Error e) {
                    if (cancellable.is_cancelled() || e is IOError.CANCELLED) {
                        return;
                    }
                    failures++;
                    failure_note = "%s failed: %s".printf(source.label(), TextUtil.brief_error(e.message));
                    warning("%s", failure_note);
                }
            }

            if (cancellable.is_cancelled()) {
                return;
            }

            search_spinner.stop();
            search_spinner.visible = false;
            search_button.sensitive = true;
            browse_button.sensitive = true;

            results = found;
            populate_results();
            if (!browse && found.size > 0) {
                enrich_listings.begin(found, cancellable);
            }
            if (found.size == 0 && failures == sources.length) {
                status_label.set_text(failure_note != "" ? failure_note : "Every catalog failed.");
                return;
            }
            if (browse) {
                status_label.set_text("Showing %d application(s).%s".printf(
                    found.size,
                    failures > 0 ? " %s".printf(failure_note) : ""
                ));
            } else if (found.size == 0) {
                status_label.set_text("No apps matched “%s”.%s".printf(query, failures > 0 ? " %s".printf(failure_note) : ""));
            } else {
                status_label.set_text("Found %d result(s) for “%s”.%s".printf(
                    found.size,
                    query,
                    failures > 0 ? " %s".printf(failure_note) : ""
                ));
            }
        }

        private void clear_results() {
            populating = true;
            Gtk.Widget? child = results_list.get_first_child();
            while (child != null) {
                var next = child.get_next_sibling();
                results_list.remove(child);
                child = next;
            }
            selected_entry = null;
            populating = false;
        }

        private void populate_results() {
            clear_results();
            populating = true;
            foreach (var entry in results) {
                results_list.append(build_result_row(entry));
            }
            populating = false;
        }

        private Gtk.ListBoxRow build_result_row(CatalogEntry entry) {
            var row = new Gtk.ListBoxRow();
            row.set_data("entry", entry);

            var box = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 12);
            box.margin_top = 8;
            box.margin_bottom = 8;
            box.margin_start = 8;
            box.margin_end = 8;

            var icon = new Gtk.Image.from_icon_name("package-x-generic-symbolic");
            icon.pixel_size = 48;
            if (entry.icon_url != "") {
                icon_queue.enqueue(entry.icon_url, icon);
            }
            box.append(icon);

            var text_box = new Gtk.Box(Gtk.Orientation.VERTICAL, 2);
            text_box.hexpand = true;

            var title_row = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 8);
            var title = new Gtk.Label(entry.name);
            title.xalign = 0;
            title.halign = Gtk.Align.START;
            title.valign = Gtk.Align.CENTER;
            title.ellipsize = Pango.EllipsizeMode.END;
            title.add_css_class("title-4");
            title_row.append(title);

            var stamp = new Gtk.Label(entry.release_caption());
            stamp.xalign = 0;
            stamp.halign = Gtk.Align.START;
            stamp.valign = Gtk.Align.CENTER;
            stamp.ellipsize = Pango.EllipsizeMode.END;
            stamp.add_css_class("caption");
            stamp.add_css_class("dim-label");
            stamp.visible = entry.release_caption() != "";
            title_row.append(stamp);
            row.set_data("stamp", stamp);
            text_box.append(title_row);

            string[] parts = {};
            if (entry.categories.strip() != "") {
                parts += entry.categories;
            }
            if (entry.summary.strip() != "") {
                parts += entry.summary;
            } else if (entry.page_url.strip() != "") {
                parts += entry.page_url;
            }
            var subtitle = new Gtk.Label(string.joinv("  •  ", parts));
            subtitle.xalign = 0;
            subtitle.wrap = true;
            subtitle.add_css_class("dim-label");
            text_box.append(subtitle);
            box.append(text_box);

            if (selected_sources().length != 1) {
                var source = new Gtk.Label(entry.source_label);
                source.add_css_class("caption");
                source.add_css_class("dim-label");
                source.halign = Gtk.Align.END;
                source.valign = Gtk.Align.CENTER;
                box.append(source);
            }

            row.child = box;
            return row;
        }

        private async void enrich_listings(Gee.ArrayList<CatalogEntry> entries, Cancellable cancellable) {
            int lookups = 0;
            foreach (var entry in entries) {
                if (cancellable.is_cancelled()) {
                    return;
                }
                if (entry.version.strip() != "" && entry.released.strip() != "") {
                    continue;
                }
                if (lookups >= 40) {
                    return;
                }
                lookups++;
                try {
                    var filled = yield ReleaseResolver.fill_release_stamp(entry, cancellable);
                    if (filled) {
                        update_listing_title(entry);
                    }
                } catch (Error e) {
                    if (cancellable.is_cancelled() || e is IOError.CANCELLED) {
                        return;
                    }
                    if (e.message.contains("403")) {
                        return;
                    }
                }
            }
        }

        private void update_listing_title(CatalogEntry entry) {
            Gtk.Widget? child = results_list.get_first_child();
            while (child != null) {
                if (child is Gtk.ListBoxRow) {
                    var row = (Gtk.ListBoxRow) child;
                    var stored = row.get_data<CatalogEntry>("entry");
                    var stamp = row.get_data<Gtk.Label>("stamp");
                    if (stored != null && stamp != null && stored.key == entry.key) {
                        var caption = entry.release_caption();
                        stamp.set_text(caption);
                        stamp.visible = caption != "";
                    }
                }
                child = child.get_next_sibling();
            }
        }

        private void on_row_selected(Gtk.ListBoxRow? row) {
            if (populating) {
                return;
            }
            if (row == null) {
                selected_entry = null;
                download_button.sensitive = false;
                update_run_button();
                return;
            }
            selected_entry = row.get_data<CatalogEntry>("entry");
            download_button.sensitive = selected_entry != null && download_cancellable == null;
            update_run_button();
        }

        private void update_run_button() {
            saved_path = null;
            if (selected_entry != null && saved_files.has_key(selected_entry.key)) {
                saved_path = saved_files.get(selected_entry.key);
            }
            run_button.sensitive = saved_path != null && FileUtils.test(saved_path, FileTest.EXISTS);
        }

        private void refresh_folder_label() {
            var directory = AppSettings.display_path(AppSettings.get_default().get_download_directory());
            folder_label.set_text("AppImages are saved in %s.".printf(directory));
        }

        private void on_download_clicked() {
            if (selected_entry == null || download_cancellable != null) {
                return;
            }
            var entry = selected_entry;
            var directory = AppSettings.display_path(AppSettings.get_default().get_download_directory());
            var dialog = new Adw.AlertDialog(
                "Download %s?".printf(entry.name),
                "Save the latest AppImage from %s into %s.".printf(entry.source_label, directory)
            );
            Gtk.Label version_label;
            Gtk.Box link_box;
            dialog.extra_child = build_download_preview(entry, out version_label, out link_box);
            dialog.add_response("cancel", "Cancel");
            dialog.add_response("download", "Download");
            dialog.set_response_appearance("download", Adw.ResponseAppearance.SUGGESTED);
            dialog.default_response = "download";
            dialog.close_response = "cancel";
            dialog.response.connect((response) => {
                if (response == "download") {
                    start_download(entry);
                }
            });
            dialog.present(this);
            refresh_download_stamp.begin(entry, version_label);
            refresh_author_link.begin(entry, link_box);
        }

        private Gtk.Widget build_download_preview(CatalogEntry entry, out Gtk.Label version_label, out Gtk.Box link_box) {
            var root = new Gtk.Box(Gtk.Orientation.VERTICAL, 12);
            root.hexpand = true;
            root.width_request = 360;

            var header = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 12);
            header.halign = Gtk.Align.START;

            var icon = new Gtk.Image.from_icon_name("package-x-generic-symbolic");
            icon.pixel_size = 64;
            icon.valign = Gtk.Align.START;
            if (entry.icon_url.strip() != "") {
                icon_queue.enqueue(entry.icon_url, icon);
            }
            header.append(icon);

            var meta = new Gtk.Box(Gtk.Orientation.VERTICAL, 4);
            meta.hexpand = true;
            meta.valign = Gtk.Align.CENTER;

            var stamp = version_date_text(entry);
            version_label = new Gtk.Label(stamp);
            version_label.xalign = 0;
            version_label.wrap = true;
            version_label.add_css_class("heading");
            version_label.visible = stamp != "";
            meta.append(version_label);

            link_box = meta;
            var website = website_for(entry);
            if (website != "") {
                meta.append(site_link(website, website));
            }
            var author = author_website_for(entry, website);
            if (author != "") {
                meta.append(author_link_row(author));
            }

            header.append(meta);
            root.append(header);

            var description = entry.summary.strip();
            if (description != "") {
                var desc = new Gtk.Label(description);
                desc.xalign = 0;
                desc.wrap = true;
                desc.wrap_mode = Pango.WrapMode.WORD_CHAR;
                desc.max_width_chars = 48;
                desc.selectable = true;
                desc.add_css_class("body");
                root.append(desc);
            }

            return root;
        }

        private async void refresh_author_link(CatalogEntry entry, Gtk.Box link_box) {
            if (entry.source != CatalogSource.APPHUB || entry.author_url.strip() != "") {
                return;
            }
            try {
                var filled = yield ReleaseResolver.fill_author_website(entry, null);
                if (!filled || !link_box.get_mapped()) {
                    return;
                }
                var author = author_website_for(entry, website_for(entry));
                if (author == "") {
                    return;
                }
                link_box.append(author_link_row(author));
            } catch (Error e) {
                debug("Could not load the author website for %s: %s", entry.name, e.message);
            }
        }

        private static Gtk.Widget site_link(string url, string tooltip) {
            var link = new Gtk.LinkButton.with_label(url, url);
            link.has_frame = false;
            link.halign = Gtk.Align.START;
            link.margin_start = -12;
            link.tooltip_text = tooltip;
            return link;
        }

        private static Gtk.Widget author_link_row(string url) {
            var row = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 6);
            var caption = new Gtk.Label("Author");
            caption.add_css_class("dim-label");
            caption.valign = Gtk.Align.CENTER;
            row.append(caption);
            row.append(site_link(url, "Author website"));
            return row;
        }

        private async void refresh_download_stamp(CatalogEntry entry, Gtk.Label version_label) {
            if (entry.version.strip() != "" && entry.released.strip() != "") {
                return;
            }
            try {
                var filled = yield ReleaseResolver.fill_release_stamp(entry, null);
                if (!filled || !version_label.get_mapped()) {
                    return;
                }
                var stamp = version_date_text(entry);
                version_label.set_text(stamp);
                version_label.visible = stamp != "";
                update_listing_title(entry);
            } catch (Error e) {
                debug("Could not fill download stamp for %s: %s", entry.name, e.message);
            }
        }

        private static string version_date_text(CatalogEntry entry) {
            var number = entry.version_number();
            var date = released_display(entry.released);
            if (number != "" && date != "") {
                return "Version %s · %s".printf(number, date);
            }
            if (number != "") {
                return "Version %s".printf(number);
            }
            if (date != "") {
                return "Released %s".printf(date);
            }
            return "";
        }

        private static string released_display(string raw) {
            var compact = raw.strip();
            if (compact.length == 8) {
                return "%s-%s-%s".printf(
                    compact.substring(0, 4),
                    compact.substring(4, 2),
                    compact.substring(6, 2)
                );
            }
            return compact;
        }

        private static string website_for(CatalogEntry entry) {
            var page = entry.page_url.strip();
            if (page != "") {
                return page;
            }
            var repo = entry.github_repo.strip();
            if (repo != "") {
                return "https://github.com/%s".printf(repo);
            }
            return "";
        }

        // Skip the author site when it is missing or already shown as the website.
        private static string author_website_for(CatalogEntry entry, string website) {
            var author = CatalogEntry.http_url(entry.author_url);
            if (author == "" || same_site(author, website)) {
                return "";
            }
            return author;
        }

        private static bool same_site(string a, string b) {
            return trim_slash(a) == trim_slash(b);
        }

        private static string trim_slash(string url) {
            var value = url.strip().down();
            while (value.has_suffix("/")) {
                value = value.substring(0, value.length - 1);
            }
            return value;
        }

        private void start_download(CatalogEntry entry) {
            if (download_cancellable != null) {
                download_cancellable.cancel();
            }
            download_cancellable = new Cancellable();
            download_progress.visible = true;
            download_progress.pulse();
            download_button.sensitive = false;
            cancel_button.visible = true;
            saved_banner.revealed = false;
            status_label.set_text("Preparing %s…".printf(entry.name));
            run_download.begin(entry, download_cancellable);
        }

        private void on_cancel_download() {
            if (download_cancellable != null) {
                download_cancellable.cancel();
            }
        }

        private async void run_download(CatalogEntry entry, Cancellable cancellable) {
            uint pulse_id = Timeout.add(150, () => {
                download_progress.pulse();
                return true;
            });
            string? part_path = null;
            try {
                status_label.set_text("Finding an AppImage for %s…".printf(entry.name));
                var url = yield ReleaseResolver.resolve(entry, cancellable);
                var filename = ReleaseResolver.filename_for(entry, url);
                var directory = AppSettings.get_default().get_download_directory();
                DirUtils.create_with_parents(directory, 0755);
                var destination = Path.build_filename(directory, filename);
                part_path = destination + ".part";
                status_label.set_text(
                    "Downloading %s into %s…".printf(filename, AppSettings.display_path(directory))
                );
                yield HttpClient.download_to_file(url, part_path, cancellable);
                var staged = File.new_for_path(part_path);
                var dest_file = File.new_for_path(destination);
                staged.move(dest_file, FileCopyFlags.OVERWRITE, cancellable, null);
                part_path = null;
                if (AppSettings.get_default().get_make_executable()) {
                    dest_file.set_attribute_uint32("unix::mode", 0755, FileQueryInfoFlags.NONE, null);
                }
                saved_files.set(entry.key, destination);
                saved_path = destination;
                saved_banner.title = "Saved %s".printf(AppSettings.display_path(destination));
                saved_banner.revealed = true;
                status_label.set_text("Downloaded %s.".printf(entry.name));
                update_run_button();
                if (AppSettings.get_default().get_open_folder_after_download()) {
                    open_folder(destination);
                }
            } catch (Error e) {
                if (part_path != null) {
                    File.new_for_path(part_path).delete_async.begin(Priority.DEFAULT, null);
                }
                if (!(e is IOError.CANCELLED) && !cancellable.is_cancelled()) {
                    var message = TextUtil.brief_error(e.message);
                    var directory = AppSettings.display_path(AppSettings.get_default().get_download_directory());
                    status_label.set_text("Download failed: %s".printf(message));
                    var dialog = new Adw.AlertDialog(
                        "Download failed",
                        "%s\n\nNothing was left in %s. The temporary .part file is removed when a download fails.".printf(
                            message,
                            directory
                        )
                    );
                    dialog.add_response("close", "Close");
                    dialog.close_response = "close";
                    dialog.present(this);
                } else {
                    status_label.set_text("Download cancelled.");
                }
            } finally {
                Source.remove(pulse_id);
                download_progress.visible = false;
                cancel_button.visible = false;
                download_cancellable = null;
                download_button.sensitive = selected_entry != null;
            }
        }

        private void on_run_clicked() {
            update_run_button();
            if (saved_path == null) {
                return;
            }
            try {
                Pid pid;
                Process.spawn_async(
                    null,
                    { saved_path },
                    null,
                    SpawnFlags.DO_NOT_REAP_CHILD,
                    null,
                    out pid
                );
                ChildWatch.add(pid, (child, status) => {
                    Process.close_pid(child);
                });
                status_label.set_text("Started %s.".printf(Path.get_basename(saved_path)));
            } catch (Error e) {
                status_label.set_text("Could not start the AppImage: %s".printf(TextUtil.brief_error(e.message)));
            }
        }

        private void on_open_saved_folder() {
            if (saved_path != null) {
                open_folder(saved_path);
            }
        }

        private void open_folder(string path) {
            var folder = File.new_for_path(path).get_parent();
            if (folder == null) {
                return;
            }
            try {
                AppInfo.launch_default_for_uri(folder.get_uri(), null);
            } catch (Error e) {
                status_label.set_text("Could not open the folder: %s".printf(e.message));
            }
        }
    }

    private class IconJob : Object {
        public string url;
        public Gtk.Image image;
        public IconJob(string url, Gtk.Image image) {
            this.url = url;
            this.image = image;
        }
    }

    private class IconQueue : Object {
        private Gee.ArrayQueue<IconJob> pending = new Gee.ArrayQueue<IconJob>();
        private int active = 0;

        public void enqueue(string url, Gtk.Image image) {
            pending.offer(new IconJob(url, image));
            pump();
        }

        private void pump() {
            while (active < 4 && !pending.is_empty) {
                var job = pending.poll();
                if (job == null) {
                    return;
                }
                active++;
                load.begin(job, (obj, res) => {
                    load.end(res);
                    active--;
                    pump();
                });
            }
        }

        private async void load(IconJob job) {
            try {
                var bytes = yield HttpClient.get_bytes(job.url, null, 20);
                if (!HttpClient.looks_like_image(bytes)) {
                    return;
                }
                job.image.set_from_paintable(Gdk.Texture.from_bytes(bytes));
            } catch (Error e) {
                debug("Icon failed for %s: %s", job.url, e.message);
            }
        }
    }
}
