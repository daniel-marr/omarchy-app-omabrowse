#!/usr/bin/env bash
# Removes the per-user OmaBrowse install made by install-local.sh.
# Your profile (~/.config/net.imput.omabrowse) is kept unless you pass --purge.
set -euo pipefail

prefix="$HOME/.local/opt/omabrowse"

# Only a browser started from this install blocks removal.
if for exe in /proc/[0-9]*/exe; do readlink "$exe" 2>/dev/null || true; done |
    grep -q "^$prefix-"; then
    echo "OmaBrowse is running. Close it first (pkill -x OmaBrowse)." >&2
    exit 1
fi

rm -rf "$prefix" "$prefix"-*
rm -f "$HOME/.local/bin/omabrowse" \
    "$HOME/.local/share/applications/omabrowse.desktop" \
    "$HOME/.local/share/icons/omabrowse.svg"
for style in papercraft arcade; do
    rm -f "$HOME/.config/omarchy/icons/$style/omabrowse.svg.tpl"
done
if command -v omarchy-theme-set-icons >/dev/null 2>&1; then
    omarchy-theme-set-icons || true
fi

if [ "${1:-}" = --purge ]; then
    rm -rf "$HOME/.config/net.imput.omabrowse" "$HOME/.cache/net.imput.omabrowse"
    echo "OmaBrowse and its profile are removed."
else
    echo "OmaBrowse is removed. Your profile is kept in ~/.config/net.imput.omabrowse"
    echo "(run with --purge to delete it too)."
fi
