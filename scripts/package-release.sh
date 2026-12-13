#!/usr/bin/env bash
# Packages an OmaBrowse build as a release tarball for GitHub.
# Usage: package-release.sh [build-out-dir] [release-dir]
#
# The tarball unpacks to omabrowse-<version>-<arch>/ and installs with its
# install.sh, which runs scripts/install-local.sh, the same per-user install
# used during development. The browser files are stripped; keep the unstripped
# binary in the build directory for the crash server's symbols.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out=${1:-$here/build/src/out/Default}
release_dir=${2:-$(dirname "$(dirname "$(dirname "$(readlink -f "$out")")")")/release}

version=$(python3 "$here/helium-chromium/utils/helium_version.py" \
    --tree "$here/helium-chromium" --platform-tree "$here" --print)
arch=$(sed -n 's/^target_cpu *= *"\(.*\)"/\1/p' "$out/args.gn" | tail -1)
[ "$arch" = x64 ] && arch=x86_64

name="omabrowse-$version-$arch"
stage="$release_dir/$name"
# GitHub serves the latest release's assets by name, so the tarball has a
# fixed name and the version lives in the folder inside it.
tarball="$release_dir/omabrowse-linux-$arch.tar.xz"

echo "packaging OmaBrowse $version ($arch) from $out"
rm -rf "$stage"
mkdir -p "$stage/browser/locales" "$stage/scripts" "$stage/package" \
    "$stage/branding/icons"

# The browser binary is built as "helium" (Helium's build files) and shipped
# under the name install-local.sh installs it as.
files=$(grep -v -x -e helium -e xdg-mime -e xdg-settings -e '' "$here/package/runtime-files.txt")
cp "$out/helium" "$stage/browser/OmaBrowse"
for f in $files; do
    cp -r "$out/$f" "$stage/browser/"
done
cp "$out"/locales/*.pak "$stage/browser/locales/"

# Strip debug info: the binary goes from about 1.5 GB to under 300 MB.
if command -v eu-strip >/dev/null 2>&1; then strip_cmd=eu-strip; else strip_cmd="strip --strip-unneeded"; fi
find "$stage/browser" -type f -exec file {} + | awk -F: '/ELF/ {print $1}' | xargs $strip_cmd

cp "$here/scripts/install-local.sh" "$here/scripts/uninstall-local.sh" "$stage/scripts/"
grep -v -x -e helium "$here/package/runtime-files.txt" > "$stage/package/runtime-files.txt"
cp "$here/branding/omabrowse.svg" "$stage/branding/"
cp -r "$here/branding/icons/papercraft" "$here/branding/icons/arcade" "$stage/branding/icons/"
cp "$here/LICENSE" "$stage/"
cp "$here/README.md" "$here/PRIVACY.md" "$here/NOTICE.md" "$stage/"

cat > "$stage/install.sh" <<'EOF'
#!/usr/bin/env bash
# Installs (or updates) OmaBrowse for the current user. No root needed.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$here/scripts/install-local.sh" "$here/browser"
EOF
cat > "$stage/uninstall.sh" <<'EOF'
#!/usr/bin/env bash
# Removes OmaBrowse for the current user. Your profile is kept.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$here/scripts/uninstall-local.sh" "$@"
EOF
chmod +x "$stage/install.sh" "$stage/uninstall.sh" "$stage/scripts/"*.sh

echo "compressing $tarball"
(cd "$release_dir" && tar cf - "$name" | xz -T0 -9 > "$tarball")
(cd "$release_dir" && sha256sum "$(basename "$tarball")" > "$(basename "$tarball").sha256")
du -h "$tarball"
cat "$tarball.sha256"
