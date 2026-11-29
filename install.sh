#!/usr/bin/env bash
# Installs this Claude Code config.
#
#   ./install.sh                  -> global: links into ~/.claude (applies to every project)
#   ./install.sh --project <dir>  -> per-project: copies into <dir>/.claude (commit it with that project)
#
# Global install uses symlinks, so editing files in this repo updates Claude immediately.
# Anything already at a target path is moved to <name>.bak-<timestamp> first.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
MODE="global"
TARGET="$HOME/.claude"

if [[ "${1:-}" == "--project" ]]; then
  [[ -n "${2:-}" && -d "$2" ]] || { echo "usage: $0 --project <existing-dir>" >&2; exit 1; }
  MODE="project"
  TARGET="$(cd "$2" && pwd)/.claude"
fi

backup_if_needed() {
  local dest="$1" src="$2"
  # Already linked to this repo: nothing to do.
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then return 1; fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak-$STAMP"
    echo "  backed up existing $dest -> $dest.bak-$STAMP"
  fi
  return 0
}

install_file() {
  local rel="$1" src="$REPO_DIR/$1" dest="$TARGET/$1"
  mkdir -p "$(dirname "$dest")"
  if [[ "$MODE" == "global" ]]; then
    if backup_if_needed "$dest" "$src"; then
      ln -s "$src" "$dest"
      echo "  linked  $dest"
    else
      echo "  ok      $dest"
    fi
  else
    cp "$src" "$dest"
    echo "  copied  $dest"
  fi
}

echo "Installing ($MODE) into $TARGET"
for f in "$REPO_DIR"/output-styles/*.md "$REPO_DIR"/agents/*.md; do
  install_file "${f#"$REPO_DIR"/}"
done

# Set the default output style without overwriting any other settings.
# Global -> settings.json; project -> settings.local.json (personal, not committed).
if [[ "$MODE" == "global" ]]; then SETTINGS="$TARGET/settings.json"; else SETTINGS="$TARGET/settings.local.json"; fi
[[ -f "$SETTINGS" ]] || echo '{}' > "$SETTINGS"
tmp="$(mktemp)"
jq '.outputStyle = "Mentor"' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  set outputStyle = Mentor in $SETTINGS"

echo "Done. Start a new Claude Code session to pick up the changes."
