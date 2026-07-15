#!/bin/bash

# Exit immediately if compilation fails
set -e

echo "-> Compiling..."
make

# Disable "exit on error" for the runtime part of the script
set +e

# Clean up stale lock files safely (quietly)
rm -f "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/wayland-*-lock 2>/dev/null

# Configure wlroots to run nested in a single Wayland window
export WLR_WL_KEYBOARD_GRAB=1
export WLR_BACKENDS=wayland
export WLR_WL_OUTPUTS=1

# Start hwinman in the background
echo "-> Launching hwinman..."
./build/hwinman &
WM_PID=$!

# Trap signals (like Ctrl+C) to ensure hwinman is killed when you exit the script
trap 'echo "-> Stopping hwinman..."; kill $WM_PID 2>/dev/null; exit' INT TERM

# Wait for the Wayland socket to become available
XDG_RUN_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
WAYLAND_DISPLAY=""

echo "-> Waiting for Wayland socket..."
for i in {1..20}; do
    # Find the newest socket file in the runtime directory
    DETECTED_SOCKET=$(ls -t "$XDG_RUN_DIR"/wayland-* 2>/dev/null | grep -v "\.lock$" | head -n 1)
    
    if [ -S "$DETECTED_SOCKET" ]; then
        WAYLAND_DISPLAY=$(basename "$DETECTED_SOCKET")
        break
    fi
    sleep 0.1
done

if [ -z "$WAYLAND_DISPLAY" ]; then
    echo "ERROR: hwinman failed to start or create a socket!"
    kill $WM_PID 2>/dev/null
    exit 1
fi

echo "-> Nested environment hooked onto display: $WAYLAND_DISPLAY"
echo "-> Press Ctrl+C to close"

# Keep the script running until hwinman exits
wait $WM_PID
