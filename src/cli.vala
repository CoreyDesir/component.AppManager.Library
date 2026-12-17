using AppImageDownloader.Core;
using AppImageDownloader.Utils;

namespace AppImageDownloader {
    public class Cli : Object {
        public static int run(string[] args) {
            bool version = false;
            bool help = false;
            bool browse = false;
            bool resolve = false;
            bool refresh = false;
            string? query = null;
            string? source_id = null;

            for (int i = 1; i < args.length; i++) {
                var arg = args[i];
                if (arg == "--") {
                    break;
                }
                if (arg == "--version") {
                    version = true;
                } else if (arg == "--help" || arg == "-h") {
                    help = true;
                } else if (arg == "--browse") {
                    browse = true;
                } else if (arg == "--resolve") {
                    resolve = true;
                } else if (arg == "--refresh") {
                    refresh = true;
                } else if (arg == "--search") {
                    if (i + 1 >= args.length) {
                        printerr("--search needs a term\n");
                        return 1;
                    }
                    query = args[++i];
                } else if (arg == "--source") {
                    if (i + 1 >= args.length) {
                        printerr("--source needs a catalog id\n");
                        return 1;
                    }
                    source_id = args[++i];
                } else if (arg.has_prefix("-")) {
                    printerr("Unknown option %s\n", arg);
                    print_help();
                    return 1;
                } else {
                    return -1;
                }
            }

            if (help) {
                print_help();
                return 0;
            }
            if (version && query == null && !browse) {
                stdout.printf("%s %s\n", APPLICATION_NAME, APPLICATION_VERSION);
                return 0;
            }
            if (query == null && !browse && !version) {
                return -1;
            }
            if (version) {
                stdout.printf("%s %s\n", APPLICATION_NAME, APPLICATION_VERSION);
            }

            CatalogSource[] sources;
            if (source_id == null || source_id == "all") {
                sources = {
                    CatalogSource.APPIMAGE_CATALOG,
                    CatalogSource.APPIMAGEHUB,
                    CatalogSource.AM,
                    CatalogSource.PORTABLE_LINUX_APPS,
                    CatalogSource.ANYLINUX,
                    CatalogSource.ZAP,
                    CatalogSource.APPHUB
                };
            } else {
                var source = CatalogSource.from_cli(source_id);
                if (source == null) {
                    printerr("Unknown source \"%s\". Use catalog, hub, am, pla, anylinux, zap, apphub, or all.\n", source_id);
                    return 1;
                }
                sources = { source };
            }

            int code = 0;
            var loop = new MainLoop();
            Idle.add(() => {
                run_query.begin(sources, query ?? "", browse, resolve, refresh, (obj, res) => {
                    code = run_query.end(res);
                    loop.quit();
                });
                return false;
            });
            loop.run();
            return code;
        }

        private static async int run_query(
            CatalogSource[] sources,
            string query,
            bool browse,
            bool resolve,
            bool refresh
        ) {
            var browser = new CatalogBrowser();
            var cancellable = new Cancellable();
            int shown = 0;
            int failures = 0;
            string? first_error = null;
            CatalogEntry? first = null;
            var limit = query.strip() == "" ? BROWSE_LIMIT : SEARCH_LIMIT;
            if (sources.length > 1 && query.strip() == "") {
                limit = BROWSE_ALL_LIMIT;
            }

            foreach (var source in sources) {
                try {
                    var found = yield browser.query(source, browse ? "" : query, limit, refresh, cancellable);
                    foreach (var entry in found) {
                        if (first == null) {
                            first = entry;
                        }
                        stdout.printf(
                            "%s\t%s\t%s\n",
                            entry.source_label,
                            entry.listing_title(),
                            TextUtil.truncate(entry.summary, 120)
                        );
                        shown++;
                    }
                } catch (Error e) {
                    failures++;
                    if (first_error == null) {
                        first_error = e.message;
                    }
                    printerr("%s failed: %s\n", source.label(), TextUtil.brief_error(e.message));
                }
            }

            if (shown == 0 && failures == sources.length) {
                return 1;
            }
            stdout.printf("%d listing(s).\n", shown);
            if (resolve && first != null) {
                try {
                    var url = yield ReleaseResolver.resolve(first, cancellable);
                    stdout.printf("download\t%s\t%s\n", first.name, url);
                } catch (Error e) {
                    printerr("Could not resolve %s: %s\n", first.name, TextUtil.brief_error(e.message));
                    return 1;
                }
            }
            return shown == 0 ? 1 : 0;
        }

        private static void print_help() {
            stdout.printf("""Usage: appimage-downloader [OPTION...]
Browse, search, and download AppImages.

  --search TERM       Print matching listings. Without options, the window opens.
  --browse            Print a sample from the catalogs.
  --source ID         catalog, hub, am, pla, anylinux, zap, apphub, or all.
  --resolve           Also print a download URL for the first listing.
  --refresh           Ignore cached catalogs.
  --version           Print the version.
  --help              Show this help.

""");
        }
    }
}
