namespace AppImageDownloader.Utils {
    public class HttpClient : Object {
        public const string DEFAULT_USER_AGENT = "AppImageDownloader/0.1";

        public static async string get_string(
            string url,
            Cancellable? cancellable = null,
            int max_time_seconds = 60
        ) throws Error {
            var bytes = yield run_curl(
                { "-fsSL", "--max-time", max_time_seconds.to_string(), url },
                cancellable
            );
            return (string) bytes.get_data();
        }

        public static async Bytes get_bytes(
            string url,
            Cancellable? cancellable = null,
            int max_time_seconds = 20
        ) throws Error {
            return yield run_curl(
                { "-fsSL", "--max-time", max_time_seconds.to_string(), url },
                cancellable
            );
        }

        public static async void download_to_file(
            string url,
            string destination,
            Cancellable? cancellable = null
        ) throws Error {
            // AppImages are large and GitHub release assets redirect, so this
            // path follows redirects and does not use the short catalog timeout.
            yield run_curl(
                {
                    "-fL",
                    "--retry", "2",
                    "--connect-timeout", "20",
                    "--max-time", "1800",
                    "-sS",
                    "-o", destination,
                    url
                },
                cancellable
            );
        }

        public static bool looks_like_image(Bytes bytes) {
            if (bytes.length < 4) {
                return false;
            }
            var data = bytes.get_data();
            if (data[0] == 0x89 && data[1] == (uint8) 'P' && data[2] == (uint8) 'N' && data[3] == (uint8) 'G') {
                return true;
            }
            if (data[0] == 0xFF && data[1] == 0xD8) {
                return true;
            }
            if (data[0] == (uint8) 'G' && data[1] == (uint8) 'I' && data[2] == (uint8) 'F') {
                return true;
            }
            if (bytes.length >= 12
                && data[0] == (uint8) 'R' && data[1] == (uint8) 'I' && data[2] == (uint8) 'F' && data[3] == (uint8) 'F'
                && data[8] == (uint8) 'W' && data[9] == (uint8) 'E' && data[10] == (uint8) 'B' && data[11] == (uint8) 'P') {
                return true;
            }
            if (data[0] == (uint8) '<' && (data[1] == (uint8) 's' || data[1] == (uint8) 'S')) {
                return true;
            }
            return false;
        }

        private static async Bytes run_curl(owned string[] curl_args, Cancellable? cancellable) throws Error {
            var argv = new string[] { "curl", "-A", DEFAULT_USER_AGENT };
            foreach (var arg in curl_args) {
                argv += arg;
            }

            Subprocess proc;
            try {
                proc = new Subprocess.newv(
                    argv,
                    SubprocessFlags.STDOUT_PIPE | SubprocessFlags.STDERR_PIPE
                );
            } catch (Error e) {
                throw new IOError.FAILED("Could not run curl. Install curl and try again. %s".printf(e.message));
            }

            if (cancellable != null) {
                cancellable.cancelled.connect(() => {
                    proc.force_exit();
                });
            }

            Bytes? stdout_buf = null;
            Bytes? stderr_buf = null;
            try {
                yield proc.communicate_async(null, cancellable, out stdout_buf, out stderr_buf);
            } catch (Error e) {
                if (cancellable != null && cancellable.is_cancelled()) {
                    throw new IOError.CANCELLED("Cancelled");
                }
                throw e;
            }

            if (cancellable != null && cancellable.is_cancelled()) {
                throw new IOError.CANCELLED("Cancelled");
            }

            if (!proc.get_successful()) {
                var detail = "curl failed";
                if (stderr_buf != null && stderr_buf.length > 0) {
                    detail = ((string) stderr_buf.get_data()).strip();
                }
                if (detail.contains("403")) {
                    detail += " GitHub allows a limited number of unauthenticated requests per hour.";
                }
                throw new IOError.FAILED("%s (exit %d)".printf(detail, proc.get_exit_status()));
            }

            return stdout_buf ?? new Bytes({});
        }
    }
}
