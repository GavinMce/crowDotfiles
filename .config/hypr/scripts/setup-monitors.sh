#!/bin/bash
# If monitors.conf doesn't exist yet, generate it from detected monitors.
# After that, monitors.conf is the source of truth — edit it to change layout.
sleep 0.5

MONITORS_CONF="$HOME/.config/hypr/monitors.conf"

if [ ! -f "$MONITORS_CONF" ]; then
    echo "# Monitor layout — edit positions (third field) to rearrange displays." > "$MONITORS_CONF"
    echo "# Format: monitor = NAME, WIDTHxHEIGHT@RATE, XxY, SCALE" >> "$MONITORS_CONF"
    echo "# Example second monitor to the right: change 0x0 to 1920x0" >> "$MONITORS_CONF"
    echo "" >> "$MONITORS_CONF"

    hyprctl monitors -j | python3 - << 'EOF' >> "$MONITORS_CONF"
import json, sys

monitors = json.load(sys.stdin)
monitors.sort(key=lambda m: m.get("x", 0))

x_offset = 0
for m in monitors:
    name    = m["name"]
    width   = m["width"]
    height  = m["height"]
    refresh = round(m["refreshRate"])
    print(f"monitor = {name}, {width}x{height}@{refresh}, {x_offset}x0, 1")
    x_offset += width
EOF
    echo "Generated $MONITORS_CONF — edit it to adjust layout, then run: hyprctl reload"
fi
