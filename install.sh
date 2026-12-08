#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if pgrep -x zen >/dev/null 2>&1 || pgrep -x zen-bin >/dev/null 2>&1; then
  echo "Installation stopped: Close Zen completely before installing." >&2
  exit 1
fi

declare -a PROFILES=()

if [[ $# -ge 1 ]]; then
  if [[ -f "$1/chrome/sine-mods/mods.json" ]]; then
    PROFILES+=("$1")
  else
    echo "Installation stopped: '$1/chrome/sine-mods/mods.json' was not found." >&2
    exit 1
  fi
else
  SEARCH_ROOTS=(
    "$HOME/.zen"
    "$HOME/.config/zen"
    "$HOME/.var/app/app.zen_browser.zen/.zen"
    "$HOME/.var/app/io.github.zen_browser.zen/.zen"
  )

  for root in "${SEARCH_ROOTS[@]}"; do
    [[ -d "$root" ]] || continue
    for candidate in "$root"/*/chrome/sine-mods/mods.json "$root"/Profiles/*/chrome/sine-mods/mods.json; do
      [[ -f "$candidate" ]] || continue
      PROFILES+=("${candidate%/chrome/sine-mods/mods.json}")
    done
  done
fi

if [[ ${#PROFILES[@]} -eq 0 ]]; then
  echo "Installation stopped: No Zen profile with Sine Mods (chrome/sine-mods/mods.json) was found." >&2
  echo "Make sure Sine Mods is installed in Zen, or pass your profile path manually:" >&2
  echo "  ./install.sh /path/to/your/zen-profile" >&2
  exit 1
elif [[ ${#PROFILES[@]} -eq 1 ]]; then
  PROFILE_PATH="${PROFILES[0]}"
else
  echo "Multiple Zen profiles with Sine Mods found:"
  for i in "${!PROFILES[@]}"; do
    printf "  [%d] %s\n" "$((i + 1))" "${PROFILES[$i]}"
  done
  read -r -p "Select profile number [1-${#PROFILES[@]}]: " choice
  if ! [[ "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#PROFILES[@]} )); then
    echo "Installation stopped: Invalid selection." >&2
    exit 1
  fi
  PROFILE_PATH="${PROFILES[$((choice - 1))]}"
fi

MODS_PATH="$PROFILE_PATH/chrome/sine-mods"
LIST_PATH="$MODS_PATH/mods.json"
BACKUP_PATH="${LIST_PATH}.hover-unload-backup-$(date +%Y%m%d-%H%M%S)"
TARGET_PATH="$MODS_PATH/local-hover-unload"

cp -- "$LIST_PATH" "$BACKUP_PATH"
mkdir -p -- "$TARGET_PATH"
cp -- "$SCRIPT_DIR/hover-unload.uc.js" "$TARGET_PATH/"
cp -- "$SCRIPT_DIR/theme.json" "$TARGET_PATH/"

if command -v python3 >/dev/null 2>&1; then
  python3 - "$LIST_PATH" "$SCRIPT_DIR/theme.json" <<'PY'
import json, sys

list_path, manifest_path = sys.argv[1], sys.argv[2]
with open(list_path, "r", encoding="utf-8") as f:
    mods = json.load(f)
with open(manifest_path, "r", encoding="utf-8") as f:
    manifest = json.load(f)

mods["local-hover-unload"] = manifest

with open(list_path, "w", encoding="utf-8") as f:
    json.dump(mods, f, indent=2)
    f.write("\n")
PY
elif command -v jq >/dev/null 2>&1; then
  tmp_file="$(mktemp)"
  jq --slurpfile manifest "$SCRIPT_DIR/theme.json" '.["local-hover-unload"] = $manifest[0]' "$LIST_PATH" > "$tmp_file"
  mv -- "$tmp_file" "$LIST_PATH"
else
  echo "Installation stopped: python3 or jq is required to update mods.json." >&2
  exit 1
fi

echo "Installed Hover Unload into: $PROFILE_PATH"
echo "Previous mod list backed up at: $BACKUP_PATH"
echo "Open Zen. In about:config, ensure sine.allow-unsafe-js is set to true, then restart Zen."
echo "To remove it, use Remove mod next to Hover Unload in Sine Mods."
