#!/usr/bin/env bash
# Installs the OmaBrowse build for the current user only (no root needed).
# Side by side with other browsers: own install dir, own launcher, own desktop
# entry, and its own default profile (~/.config/net.imput.omabrowse).
# Usage: install-local.sh [build-out-dir]
set -euo pipefail

prefix="$HOME/.local/opt/omabrowse"
bin_dir="$HOME/.local/bin"
apps_dir="$HOME/.local/share/applications"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out=${1:-$here/build/src/out/Default}

# The browser binary is installed as OmaBrowse: Omarchy's crash notifier and
# process lists name a process after its executable, and Chromium on Linux
# finds its files from the executable's directory, not its name.
binary="OmaBrowse"

# Runtime files: the same list scripts/package.sh ships, minus the browser
# binary itself, which is copied under its own name below. xdg-mime and
# xdg-settings are left out too: the source tarball has no xdg-utils to build
# them from, and the browser uses the system's (Omarchy ships xdg-utils).
files=$(grep -v -x -e helium -e xdg-mime -e xdg-settings -e '' \
    "$here/package/runtime-files.txt")

# Each install goes into its own versioned directory and $prefix becomes a
# symlink to it. A running OmaBrowse (including other apps' embedded copies)
# keeps launching helper processes from the directory it started from, so an
# install never deletes or mixes files under it. Replacing files in place made
# running browsers crash when they next started a GPU or utility process.
version_dir="$prefix-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$version_dir/locales" "$bin_dir" "$apps_dir"
# A build directory has the binary as "helium"; a release tarball already
# ships it as OmaBrowse.
if [ -e "$out/$binary" ]; then src_binary="$out/$binary"; else src_binary="$out/helium"; fi
cp "$src_binary" "$version_dir/$binary"
for f in $files; do
    if [ -e "$out/$f" ]; then
        cp -r "$out/$f" "$version_dir/"
    else
        echo "warning: $f is not in $out, skipped" >&2
    fi
done
cp "$out"/locales/*.pak "$version_dir/locales/"
(cd "$version_dir" && ln -sf "$binary" chrome)

# Older installs put the files directly in $prefix. Move that directory aside
# so it can be swapped for a symlink; it is pruned below once unused.
if [ -d "$prefix" ] && [ ! -L "$prefix" ]; then
    mv "$prefix" "$prefix-legacy-$(date +%Y%m%d-%H%M%S)"
fi
ln -sfn "$version_dir" "$prefix.new"
mv -T "$prefix.new" "$prefix"

# Remove previous installs that no running process still uses.
in_use=$(for exe in /proc/[0-9]*/exe; do readlink "$exe" 2>/dev/null || true; done |
    sed -n "s|^\($prefix-[^/]*\)/.*|\1|p" | sort -u)
for dir in "$prefix"-*/; do
    dir=${dir%/}
    [ "$dir" = "$version_dir" ] && continue
    if printf '%s\n' "$in_use" | grep -qxF "$dir"; then
        echo "keeping $dir (still in use)"
    else
        rm -rf "$dir"
    fi
done

# Launcher: same environment the upstream wrapper sets, pointed at the copy.
# It resolves the symlink once, so a browser started before a later install
# keeps loading its libraries from its own version directory.
cat > "$bin_dir/omabrowse" <<WRAP
#!/bin/sh
dir=\$(readlink -f "$prefix")
export CHROME_WRAPPER="\$dir/omabrowse"
export LD_LIBRARY_PATH="\$dir:\$dir/lib\${LD_LIBRARY_PATH:+:\${LD_LIBRARY_PATH}}"
exec "\$dir/$binary" --ozone-platform=wayland --ozone-platform-hint=wayland --enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiVideoDecoder "\$@"
WRAP
chmod +x "$bin_dir/omabrowse"

cat > "$apps_dir/omabrowse.desktop" <<DESK
[Desktop Entry]
Version=1.0
Name=OmaBrowse
GenericName=Web Browser
Exec=$bin_dir/omabrowse %U
StartupNotify=true
Terminal=false
Icon=omabrowse
Type=Application
Categories=Network;WebBrowser;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
Actions=new-window;new-private-window;

[Desktop Action new-window]
Name=New Window
Exec=$bin_dir/omabrowse

[Desktop Action new-private-window]
Name=New Incognito Window
Exec=$bin_dir/omabrowse --incognito
DESK

# Icon. The desktop entry names it, so the theme can supply it: Omarchy 4.6
# draws app icons from <icon name>.svg.tpl templates in the theme's colours
# and links the result over the themed lookup path. The plain logo goes in
# the icon directory's top level, which every lookup falls back to only when
# no theme has the name, so the themed icon wins whenever Omarchy draws one.
icons_dir="$HOME/.local/share/icons"
mkdir -p "$icons_dir"
cp "$here/branding/omabrowse.svg" "$icons_dir/omabrowse.svg"
if command -v omarchy-theme-set-icons >/dev/null 2>&1; then
    for style in papercraft arcade; do
        mkdir -p "$HOME/.config/omarchy/icons/$style"
        cp "$here/branding/icons/$style/omabrowse.svg.tpl" "$HOME/.config/omarchy/icons/$style/"
    done
    omarchy-theme-set-icons || true
fi

echo "installed to $prefix"
echo "launcher: $bin_dir/omabrowse"
echo "desktop entry: $apps_dir/omabrowse.desktop"
