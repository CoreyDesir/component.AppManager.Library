namespace AppImageDownloader.Core {
    public class AppSettings : Object {
        private static AppSettings? instance;
        private Settings settings;

        public static AppSettings get_default() {
            if (instance == null) {
                instance = new AppSettings();
            }
            return instance;
        }

        construct {
            settings = new Settings(APPLICATION_ID);
        }

        public string get_download_directory() {
            var path = settings.get_string("download-directory").strip();
            if (path == "") {
                return default_download_directory();
            }
            return expand_home(path);
        }

        public void set_download_directory(string path) {
            settings.set_string("download-directory", path.strip());
        }

        public bool get_make_executable() {
            return settings.get_boolean("make-executable");
        }

        public void set_make_executable(bool enabled) {
            settings.set_boolean("make-executable", enabled);
        }

        public bool get_open_folder_after_download() {
            return settings.get_boolean("open-folder-after-download");
        }

        public void set_open_folder_after_download(bool enabled) {
            settings.set_boolean("open-folder-after-download", enabled);
        }

        public static string default_download_directory() {
            return Path.build_filename(Environment.get_home_dir(), "Applications");
        }

        public static string expand_home(string path) {
            if (path == "~") {
                return Environment.get_home_dir();
            }
            if (path.has_prefix("~/")) {
                return Path.build_filename(Environment.get_home_dir(), path.substring(2));
            }
            return path;
        }

        public static string display_path(string path) {
            var home = Environment.get_home_dir();
            if (home != "" && (path == home || path.has_prefix(home + "/"))) {
                return "~" + path.substring(home.length);
            }
            return path;
        }

        public Gee.ArrayList<SearchRecord> get_search_history() {
            var records = new Gee.ArrayList<SearchRecord>();
            var value = settings.get_value("search-history");
            for (size_t i = 0; i < value.n_children(); i++) {
                var child = value.get_child_value(i);
                var term = dict_string(child, "term").strip();
                if (term == "") {
                    continue;
                }
                var source = dict_string(child, "source").strip();
                if (source == "") {
                    source = "all";
                }
                records.add(new SearchRecord(term, source, dict_string(child, "when")));
            }
            return records;
        }

        public void remember_search(string term, string source) {
            var clean = term.strip();
            if (clean == "") {
                return;
            }
            var source_id = source.strip();
            if (source_id == "") {
                source_id = "all";
            }
            var stamp = new DateTime.now_local().format("%Y-%m-%dT%H:%M:%S");
            var kept = new Gee.ArrayList<SearchRecord>();
            kept.add(new SearchRecord(clean, source_id, stamp));
            foreach (var existing in get_search_history()) {
                if (kept.size >= SEARCH_HISTORY_LIMIT) {
                    break;
                }
                if (existing.term.down() == clean.down() && existing.source == source_id) {
                    continue;
                }
                kept.add(existing);
            }
            write_search_history(kept);
        }

        public void clear_search_history() {
            settings.reset("search-history");
        }

        private void write_search_history(Gee.List<SearchRecord> records) {
            var list = new VariantBuilder(new VariantType("aa{sv}"));
            foreach (var record in records) {
                var item = new VariantBuilder(new VariantType("a{sv}"));
                item.add("{sv}", "term", new Variant.string(record.term));
                item.add("{sv}", "source", new Variant.string(record.source));
                item.add("{sv}", "when", new Variant.string(record.when));
                list.add_value(item.end());
            }
            settings.set_value("search-history", list.end());
        }

        private static string dict_string(Variant dict, string key) {
            var child = dict.lookup_value(key, VariantType.STRING);
            if (child == null) {
                return "";
            }
            return child.get_string();
        }
    }

    public class SearchRecord : Object {
        public string term { get; construct; }
        public string source { get; construct; }
        public string when { get; construct; }

        public SearchRecord(string term, string source, string when) {
            Object(term: term, source: source, when: when);
        }
    }
}
