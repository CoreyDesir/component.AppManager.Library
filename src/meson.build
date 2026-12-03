app_sources = files(
  'main.vala',
  'cli.vala',
  'application.vala',
  'windows/main_window.vala',
  'windows/preferences_window.vala',
  'windows/sources_window.vala',
  'windows/about_window.vala'
)

executable('appimage-downloader',
  core_sources + app_sources + app_resources,
  dependencies: [
    adw_dep,
    gtk_dep,
    gio_dep,
    glib_dep,
    json_glib_dep,
    gee_dep
  ],
  install: true
)
