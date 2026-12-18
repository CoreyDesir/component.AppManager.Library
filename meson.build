project('appimage-downloader', ['vala', 'c'],
  version: '2026.12.18',
  meson_version: '>=0.64.0',
  license: 'GPL-3.0-or-later'
)

gnome = import('gnome')

adw_dep = dependency('libadwaita-1', version: '>=1.5')
gio_dep = dependency('gio-2.0')
glib_dep = dependency('glib-2.0')
gtk_dep = dependency('gtk4')
json_glib_dep = dependency('json-glib-1.0')
gee_dep = dependency('gee-0.8')

add_project_arguments(['--target-glib=2.74'], language: 'vala')
add_project_arguments(['-w'], language: 'c')

core_sources = files(
  'src/core/app_constants.vala',
  'src/core/app_settings.vala',
  'src/core/catalog_entry.vala',
  'src/core/reference_links.vala',
  'src/core/json_fields.vala',
  'src/core/catalog_cache.vala',
  'src/core/catalog_browser.vala',
  'src/core/release_resolver.vala',
  'src/utils/http_client.vala',
  'src/utils/text_util.vala'
)

build_info_conf = configuration_data()
build_info_conf.set('VERSION', meson.project_version())
build_info = configure_file(
  input: 'src/core/build_info.vala.in',
  output: 'build_info.vala',
  configuration: build_info_conf
)
core_sources += build_info

app_resources = gnome.compile_resources(
  'appimage-downloader-resources',
  'data/appimage-downloader.gresource.xml',
  source_dir: meson.project_source_root(),
  c_name: 'appimage_downloader'
)

subdir('data')
subdir('src')
