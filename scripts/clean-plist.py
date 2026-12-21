#!/usr/bin/env python3
"""Export an app's settings domain as a clean XML plist.

Usage: clean-plist.py <defaults-domain> <output.plist>

Keeps real settings and drops keys that are machine-specific, identify this
install, or only record history: window frames, install/analytics IDs,
update-check timestamps, first-run flags and similar.
"""
import plistlib
import re
import subprocess
import sys

DROP = [
    r"^NSWindow Frame ",
    r"^NSToolbar Configuration ",
    r"^NSSplitView Subview Frames ",
    r"^NSNavLastRootDirectory$",
    r"^MSAppCenter",                  # analytics/crash-reporting IDs and history
    r"^SUHasLaunchedBefore$",
    r"^SULast",                       # SULastCheckTime, SULastProfileSubmissionDate
    r"^SUUpdateGroupIdentifier$",
    r"_ts$",                          # timestamps (Stats support_ts, updater_*_ts, ...)
    r"^updater_",
    r"^support_pending",
    r"^remote_",                      # Stats remote-sync ID and token-migration flag
    r"InstallId$",
    r"^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}",  # per-install UUID keys
    r"^installVersion$",
    r"^lastVersion$",
    r"^version$",
    r"^menuBarCatalogFirstSeen$",     # Hidden Bar: when each menu bar item was first seen
    r"^nativeVisibilityLastSections$",
    r"^macOS\d+NoticeLastShownVersion$",
    r"^legacyLoginItemReset$",
    r"^smAppServiceMigrated$",
    r"^settingsWindowShownOnFirstLaunch$",
]
DROP_RE = [re.compile(p) for p in DROP]


def main():
    domain, out = sys.argv[1], sys.argv[2]
    raw = subprocess.run(["defaults", "export", domain, "-"],
                         capture_output=True, check=True).stdout
    data = plistlib.loads(raw)
    kept = {k: v for k, v in data.items() if not any(r.search(k) for r in DROP_RE)}
    dropped = sorted(set(data) - set(kept))
    with open(out, "wb") as f:
        plistlib.dump(kept, f, fmt=plistlib.FMT_XML, sort_keys=True)
    print(f"{domain}: kept {len(kept)} keys, dropped {len(dropped)}"
          + (f" ({', '.join(dropped)})" if dropped else ""))


if __name__ == "__main__":
    main()
