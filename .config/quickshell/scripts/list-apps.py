#!/usr/bin/env python3
"""Print installed applications as name||exec lines for the QuickShell launcher."""
import glob
import configparser

apps = []
for path in glob.glob("/usr/share/applications/*.desktop"):
    cfg = configparser.ConfigParser(strict=False)
    try:
        cfg.read(path)
        if not cfg.has_section("Desktop Entry"):
            continue
        e = cfg["Desktop Entry"]
        if e.get("Type", "") != "Application":
            continue
        if e.get("NoDisplay", "false").lower() == "true":
            continue
        name = e.get("Name", "").strip()
        exe  = e.get("Exec", "").strip()
        icon = e.get("Icon", "").strip()
        if name and exe:
            apps.append(f"{name}||{exe}||{icon}")
    except Exception:
        pass

for app in sorted(apps, key=str.casefold):
    print(app)
