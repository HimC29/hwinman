# hwinman

Also known as HimC29 Window Manager

> This project is still in development and may not be stable.

A barebones, Wayland window manager built on top of wlroots. It is based on the TinyWL example compositor, serving as a functional foundation for further development.

---

## Getting Started

### Dependencies

You'll need the following libraries and headers installed on your system:
* `wlroots` (specifically `wlroots-0.18`)
* `wayland-server`
* `wayland-protocols` (>= 1.14)
* `xkbcommon`
* `wayland-scanner` (usually packaged with wayland development tools)

On Arch Linux, you can grab these with:
```bash
sudo pacman -S wlroots wayland wayland-protocols libxkbcommon meson ninja
```

### Build

We use Meson as the primary build system, but there's a simple `Makefile` wrapper provided to make things easier.

To compile:
```bash
make
```

---

## Project Structure
The compositor logic is split by responsibility:
- `src/main.c` — entry point, CLI arg parsing, top-level server setup
- `src/server.c` / `src/server.h` — shared server state and version info
- `src/cursor.c` — pointer motion, click, move/resize interactions
- `src/output.c` — monitor/display handling
- `src/toplevel.c` — application window (xdg_toplevel) lifecycle
- `src/popup.c` — xdg popup handling
- `src/input.c` — keyboard input and seat capability handling

---

## Running and Testing

### Running nested (Recommended for testing)
There is a handy `test.sh` script included. It launches `hwinman` inside a nested Wayland window on your existing desktop. This is by far the safest way to test your changes without messing up your main session:
```bash
./test.sh
```

### Running as a standalone compositor
If you want to boot directly into it from a TTY, just run:
```bash
./build/hwinman
```

You can also run a startup script or bar upon launching:
```bash
./build/hwinman -s "waybar"
```

Use `./build/hwinman -h` or `--help` to see the options.

---

## Keybindings & Mouse Controls

Since everything is hardcoded in `src/input.c`, here are the bindings baked right into the compositor:

### Keyboard
* **`Super` (Press & Release)**: Spawns the `wofi --show drun` app launcher (if you have it installed).
* **`Super + t`**: Launches terminal (`kitty`).
* **`Super + F1`**: Cycle focus to the next window.
* **`Super + Escape`**: Exits `hwinman` completely.
* **`Ctrl + Alt + F1` through `F12`**: Switches virtual terminals (TTYs).

### Mouse
* **Left Click on a window**: Focuses the window and raises it to the top of the stack.
* **`Super + Left Click + Drag`**: Moves the window.
* **`Super + Right Click + Drag`**: Resizes the window.

---

## Current limitations

- **No Configuration File**: All keybindings, applications (e.g., `kitty`, `wofi`), and settings are hardcoded in `src/input.c`. Any customization requires modifying the C source code and recompiling.
- **Fixed Keyboard Layout**: The keyboard layout is hardcoded to the default US layout, with no built-in way to change layouts, variants, or repeat rates via a configuration file.
- **Floating-Only (No Tiling/Workspaces)**: Like TinyWL, it operates purely as a floating window manager. There is no support for window tiling, snapping, virtual desktops, or workspaces.
- **No Maximization or Fullscreen**: Window maximization and fullscreen requests from clients are stubbed out—the compositor acknowledges the protocols but does not actually resize or overlay the windows.
- **Automatic Output Layout**: Multiple monitors/outputs are automatically arranged side-by-side from left to right in the order they are discovered. Custom monitor positioning, scaling (HiDPI), rotation, or custom refresh rates are not supported.
- **No Layer-Shell Support**: The `wlr-layer-shell` protocol is not implemented. While you can run a bar or utility like `waybar`, third-party panels, wallpapers, launchers, and lockscreens may not layer or position themselves correctly.
- **Simple Focus Model**: Window focus is strictly click-to-focus (or cycled sequentially using `Super + F1`). Focus-follows-mouse is not implemented.

---

## Contributing

Contributions are welcome! Since this is a small codebase, feel free to open a PR if you’ve implemented one of the missing features or fixed a bug. Please keep the code style consistent with the existing wlroots implementation.

---

## Changelog

### v0.1.1
- Internal refactor: split the monolithic `src/main.c` into separate
  files organized by subsystem — `cursor.c`, `output.c`, `toplevel.c`,
  `popup.c`, and `input.c` — with `server.c`/`server.h` holding shared
  state and version info.
- No functional or behavioral changes for users.

### v0.1.0
- The first pre-release version of hwinman.
- Uses TinyWL base with added features
- Added features include:
    - Launch wofi when Super is pressed
    - Keyboard shortcut for opening kitty
    - Support for switching TTYs
