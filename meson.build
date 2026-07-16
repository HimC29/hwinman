project('hwinman', 'c',
  version: '0.1.0',
  default_options: ['c_std=c11', 'warning_level=2']
)

# Enable unstable wlroots APIs and POSIX system calls (like setenv/clock_gettime)
add_project_arguments(
  '-DWLR_USE_UNSTABLE',
  '-D_POSIX_C_SOURCE=200809L',
  language: 'c'
)

# Dependencies
wlroots        = dependency('wlroots-0.18')
wayland_server = dependency('wayland-server')
xkbcommon      = dependency('xkbcommon')
wayland_protos = dependency('wayland-protocols', version: '>=1.14')

dependencies = [
  wlroots,
  wayland_server,
  xkbcommon
]

# --- Protocol Generator Section ---
wl_protocol_dir = wayland_protos.get_variable(pkgconfig: 'pkgdatadir')
wayland_scanner = find_program('wayland-scanner')

# Server Header Generator (Outputs: <name>-protocol.h)
wayland_scanner_server = generator(
  wayland_scanner,
  output: ['@BASENAME@-protocol.h'],
  arguments: ['server-header', '@INPUT@', '@OUTPUT@']
)

# Private Code Generator (Outputs: <name>-protocol-code.c)
wayland_scanner_code = generator(
  wayland_scanner,
  output: ['@BASENAME@-protocol-code.c'],
  arguments: ['private-code', '@INPUT@', '@OUTPUT@']
)

# Generate both the headers and the source protocols with distinct names
xdg_shell_xml = wl_protocol_dir + '/stable/xdg-shell/xdg-shell.xml'
xdg_shell_src = [
  wayland_scanner_server.process(xdg_shell_xml),
  wayland_scanner_code.process(xdg_shell_xml)
]

sources = files(
  'src/main.c',
  'src/server.c',
  'src/cursor.c',
  'src/output.c',
  'src/toplevel.c',
  'src/popup.c',
  'src/input.c'
)

executable('hwinman',
  [sources, xdg_shell_src],
  dependencies: dependencies,
  # Ensure the compiler searches the build directory for generated protocol files
  include_directories: include_directories('.'),
  install: true
)
