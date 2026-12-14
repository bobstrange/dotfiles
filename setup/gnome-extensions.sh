#!/bin/bash
set -euo pipefail

# Install and enable GNOME Shell extensions via gnome-extensions-cli (gext).
# Requires: uv (for uvx), GNOME Shell
# This script is idempotent — safe to run multiple times.

gext() {
  uvx --from gnome-extensions-cli gext "$@"
}

extensions=(
  "xremap@k0kubun.com"
  "monitor@astraext.github.io"
  "clipboard-indicator@tudmotu.com"
)

for ext in "${extensions[@]}"; do
  if grep -q "$ext" <<<"$(gnome-extensions list 2>/dev/null)"; then
    echo "$ext: already installed"
  else
    echo "$ext: installing..."
    gext install "$ext"
  fi

  if ! grep -q "$ext" <<<"$(gnome-extensions list --enabled 2>/dev/null)"; then
    echo "$ext: enabling..."
    gext enable "$ext"
    NEEDS_RELOGIN=true
  fi
done

if [ "${NEEDS_RELOGIN:-}" = "true" ]; then
  echo ""
  echo "New extensions were installed. Log out and back in for them to appear."
fi
