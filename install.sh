#!/bin/sh
# Puts the kit on a Linux server: nvim, rg, fzf, jq, and starship with my shell and editor settings, for the
# current user, with no root and no package manager. Safe to run again; it replaces the kit with the latest.
#
#   curl -fsSL https://raw.githubusercontent.com/glmassey/dotfiles/main/install.sh | sh
#
# Everything goes under ~/.local/kit, with links in ~/.local/bin, and one line is added to ~/.bashrc. To take it
# away: rm -rf ~/.local/kit, and delete that line. KIT_FILE=path installs from a tarball already on the machine.
set -eu
repo=glmassey/dotfiles
[ "$(uname -s)" = Linux ] || { echo "The kit is for Linux. On macOS the same tools come from Homebrew." >&2; exit 1; }
case $(uname -m) in
    x86_64|amd64) arch=x86_64 ;;
    aarch64|arm64) arch=aarch64 ;;
    *) echo "No kit for $(uname -m)." >&2; exit 1 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fetch() {
    if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$2" "$1"
    elif command -v wget >/dev/null 2>&1; then wget -qO "$2" "$1"
    else echo "Neither curl nor wget is here." >&2; exit 1; fi
}
if [ -n "${KIT_FILE:-}" ]; then
    cp "$KIT_FILE" "$tmp/kit.tar.gz"
else
    url=https://github.com/$repo/releases/latest/download/kit-linux-$arch.tar.gz
    fetch "$url" "$tmp/kit.tar.gz"
    fetch "$url.sha256" "$tmp/kit.sha256"
    want=$(cut -d' ' -f1 "$tmp/kit.sha256")
    got=$(sha256sum "$tmp/kit.tar.gz" | cut -d' ' -f1)
    [ "$want" = "$got" ] || { echo "The download does not match its checksum; nothing was installed." >&2; exit 1; }
fi
mkdir -p "$HOME/.local/bin" "$HOME/.config/nvim"
rm -rf "$HOME/.local/kit"
# Not the owner recorded in the archive: unpacked as root, the files would belong to a user this machine lacks.
tar --no-same-owner -xzf "$tmp/kit.tar.gz" -C "$HOME/.local"
for tool in "$HOME"/.local/kit/bin/*; do
    name=$(basename "$tool")
    if "$tool" --version >/dev/null 2>&1; then
        ln -sf "../kit/bin/$name" "$HOME/.local/bin/$name"
    else
        echo "$name does not run on this system (it is too old for this build), so it was left out."
    fi
done
# My own machines link these two files to the dotfiles folder; leave such a file alone.
[ -e "$HOME/.config/nvim/init.lua" ] || ln -s "$HOME/.local/kit/init.lua" "$HOME/.config/nvim/init.lua"
if [ ! -L "$HOME/.bashrc" ] && ! grep -q '.local/kit/bashrc' "$HOME/.bashrc" 2>/dev/null; then
    printf '\n[ -r ~/.local/kit/bashrc ] && . ~/.local/kit/bashrc\n' >> "$HOME/.bashrc"
fi
echo "The kit is in: $(tr '\n' ',' < "$HOME/.local/kit/VERSIONS" | sed 's/,$//; s/,/, /g'). Start a new shell, or: . ~/.bashrc"
