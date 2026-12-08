# Hover Unload for Zen Browser

A lightweight [Sine](https://github.com/CosmoCreeper/Sine) JavaScript mod for **Zen Browser** that adds a one-click **Unload Tab** button next to the close (`×`) button whenever you hover over a loaded tab.

![Hover Unload preview](assets/preview.svg)

## Features

- **One-click unload on hover:** Uses Zen/Firefox's native `gBrowser.explicitUnloadTabs([tab])` to free memory without closing the tab.
- **Preserves native audio/mute controls:** Placed on the right next to the close (`×`) button so the favicon and mute/audio toggle on the left are never blocked.
- **Clean, native look:** Matches Zen's tab button styling with a crisp SVG power icon, centers cleanly on Essentials and pinned/Space tiles, and hides automatically on unloaded (`pending`/`discarded`) or loading (`busy`) tabs.
- **Cross-platform:** Works on **Windows** and **Linux** (including Arch/CachyOS native packages and Flatpak).

## Requirements

- [Zen Browser](https://zen-browser.app/)
- [Sine Mods](https://github.com/CosmoCreeper/Sine) installed in your Zen profile

## Installation

### Windows (PowerShell)

1. Close Zen Browser completely.
2. Open PowerShell in this folder and run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\Install.ps1
   ```
   *(Optional: pass `-ProfilePath "C:\path\to\profile"` if you want to target a specific profile.)*
3. Open Zen, go to `about:config`, set `sine.allow-unsafe-js` to `true`, and restart Zen.

### Linux (Arch / CachyOS / Flatpak / General)

1. Close Zen Browser completely.
2. Open a terminal in this folder and run:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *(Optional: pass your profile path directly with `./install.sh /path/to/profile`.)*
3. Open Zen, go to `about:config`, set `sine.allow-unsafe-js` to `true`, and restart Zen.

> Both installers automatically back up your existing `mods.json` before making any changes.

## Uninstall

Open **Sine Mods** in Zen Browser settings and click **Remove mod** next to **Hover Unload (local prototype)**.

## License

MIT
