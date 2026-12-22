#!/bin/sh
# Installs the anywhere command on Linux or macOS:
#   curl -fsSL https://raw.githubusercontent.com/eshtek/hexos-apps/main/install.sh | sh
# ANYWHERE_VERSION picks a release (default: the latest). ANYWHERE_INSTALL_DIR picks the folder.
# ANYWHERE_DOWNLOAD_BASE names a mirror that holds the release's files.
set -eu

repo="eshtek/hexos-apps"
version="${ANYWHERE_VERSION:-latest}"

fail() {
    echo "anywhere: $1" >&2
    exit 1
}

case "$(uname -s)" in
    Linux) os=linux ;;
    Darwin) os=darwin ;;
    *) fail "this installer covers Linux and macOS. On other systems use the Docker container." ;;
esac
case "$(uname -m)" in
    x86_64 | amd64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) fail "there is no build for $(uname -m) processors." ;;
esac

if [ "$version" = latest ]; then
    base="https://github.com/$repo/releases/latest/download"
else
    base="https://github.com/$repo/releases/download/v${version#v}"
fi
base="${ANYWHERE_DOWNLOAD_BASE:-$base}"
file="anywhere_${os}_${arch}.tar.gz"

command -v curl >/dev/null 2>&1 || fail "curl is needed to download the program."
command -v tar >/dev/null 2>&1 || fail "tar is needed to unpack the program."

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $file"
curl -fsSL "$base/$file" -o "$tmp/$file" || fail "the download failed: $base/$file"
curl -fsSL "$base/checksums.txt" -o "$tmp/checksums.txt" || fail "the checksum list could not be downloaded."

want="$(grep " $file\$" "$tmp/checksums.txt" | cut -d' ' -f1)"
[ -n "$want" ] || fail "the checksum list has no entry for $file."
if command -v sha256sum >/dev/null 2>&1; then
    got="$(sha256sum "$tmp/$file" | cut -d' ' -f1)"
elif command -v shasum >/dev/null 2>&1; then
    got="$(shasum -a 256 "$tmp/$file" | cut -d' ' -f1)"
else
    fail "sha256sum or shasum is needed to check the download."
fi
[ "$got" = "$want" ] || fail "the download does not match its checksum. Nothing was installed."

tar -xzf "$tmp/$file" -C "$tmp" anywhere

# Nothing here needs root. A folder this user can write is used as it is.
dir="${ANYWHERE_INSTALL_DIR:-}"
if [ -z "$dir" ]; then
    if [ -w /usr/local/bin ]; then
        dir=/usr/local/bin
    else
        dir="$HOME/.local/bin"
    fi
fi
mkdir -p "$dir"
install -m 755 "$tmp/anywhere" "$dir/anywhere"

echo "Installed $("$dir/anywhere" version 2>/dev/null || echo anywhere) to $dir/anywhere"
case ":$PATH:" in
    *":$dir:"*)
        echo "Next: anywhere login"
        exit 0
        ;;
esac

# The folder isn't on PATH, so it goes in the shell's startup file for new terminals.
case "$(basename "${SHELL:-sh}")" in
    zsh) rc="$HOME/.zshrc" ;;
    bash) if [ "$(uname -s)" = Darwin ]; then rc="$HOME/.bash_profile"; else rc="$HOME/.bashrc"; fi ;;
    *) rc="" ;;
esac
line="export PATH=\"$dir:\$PATH\""
if [ -n "$rc" ]; then
    if ! grep -qsF "$line" "$rc"; then
        printf '\n# Added by the HexOS Anywhere installer\n%s\n' "$line" >> "$rc"
    fi
    echo "Added $dir to your PATH in $rc. Open a new terminal, or run this one first:"
    echo "  $line"
    echo "Next: anywhere login"
else
    echo "$dir is not on your PATH. Add it, or run the program by its full path:"
    echo "  $dir/anywhere login"
fi
