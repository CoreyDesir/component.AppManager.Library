int main(string[] args) {
    var cli_status = AppImageDownloader.Cli.run(args);
    if (cli_status >= 0) {
        return cli_status;
    }

    var app = new AppImageDownloader.Application();
    return app.run(args);
}
