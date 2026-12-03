install_data('com.github.AppImageDownloader.desktop.in',
  rename: 'com.github.AppImageDownloader.desktop',
  install_dir: join_paths(get_option('datadir'), 'applications')
)

install_data('com.github.AppImageDownloader.metainfo.xml',
  install_dir: join_paths(get_option('datadir'), 'metainfo')
)

install_data('icons/com.github.AppImageDownloader.svg',
  install_dir: join_paths(get_option('datadir'), 'icons', 'hicolor', 'scalable', 'apps')
)

gsettings_schemas = files('com.github.AppImageDownloader.gschema.xml')
schema_dir = join_paths(get_option('datadir'), 'glib-2.0', 'schemas')

install_data(gsettings_schemas,
  install_dir: schema_dir
)

custom_target('gschemas.compiled',
  input: gsettings_schemas,
  output: 'gschemas.compiled',
  command: [
    find_program('glib-compile-schemas'),
    '--targetdir=@OUTDIR@',
    meson.current_source_dir()
  ],
  build_by_default: true
)

gnome.post_install(
  glib_compile_schemas: true,
  gtk_update_icon_cache: false,
  update_desktop_database: true
)
