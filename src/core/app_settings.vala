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
    }
}
