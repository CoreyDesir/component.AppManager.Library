namespace AppImageDownloader.Core {
    public const string APPLICATION_ID = "com.github.AppImageDownloader";
    public const string APPLICATION_NAME = "AppImage Downloader";
    public const string DATA_DIRNAME = "appimage-downloader";
    public const int CACHE_MAX_AGE_HOURS = 12;
    public const string APPHUB_ORIGIN = "https://xlc-dev.github.io";
    public const string APPHUB_API = "https://xlc-dev.github.io/apphub/api/v1";
    public const int BROWSE_LIMIT = 80;
    public const int BROWSE_ALL_LIMIT = 24;
    public const int SEARCH_LIMIT = 40;
    public const int SEARCH_HISTORY_LIMIT = 20;

    public class HostInfo : Object {
        private static string? arch_cached;

        // AM publishes one list per CPU family. Anything that is not aarch64 or
        // i686 is asked for the x86_64 list, which is the catalog AM treats as default.
        public static string arch() {
            if (arch_cached != null) {
                return arch_cached;
            }
            arch_cached = "x86_64";
            try {
                string stdout_text;
                int status;
                Process.spawn_sync(
                    null,
                    { "uname", "-m" },
                    null,
                    SpawnFlags.SEARCH_PATH,
                    null,
                    out stdout_text,
                    null,
                    out status
                );
                if (status == 0) {
                    var machine = stdout_text.strip();
                    if (machine == "aarch64" || machine == "arm64") {
                        arch_cached = "aarch64";
                    } else if (machine == "i686" || machine == "i386") {
                        arch_cached = "i686";
                    }
                }
            } catch (Error e) {
                warning("Could not read CPU architecture: %s", e.message);
            }
            return arch_cached;
        }
    }
}
