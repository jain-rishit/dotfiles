#!/bin/sh
# Optional user-local tools for glibc Linux. Pass a directory of cached archives
# instead of downloading them when installing offline.
set -eu
fail() { printf '%s\n' "$*" >&2; exit 1; }
[ "$#" -le 1 ] || fail 'Usage: ./scripts/linux-tools.sh [archive-directory]'
[ "$(uname -s)" = Linux ] || fail 'This helper is for Linux. See README.md for macOS.'
case "$(uname -m)" in
    x86_64|amd64)
        nv_arch=x86_64
        ts_arch=x64
        nv_sha=012bf3fcac5ade43914df3f174668bf64d05e049a4f032a388c027b1ebd78628
        ts_sha=7e2749220beb2aa6cfdde777b71539bd6dfbbcaf6ad5ecf5c2fe19eeeabb2c6e ;;
    aarch64|arm64)
        nv_arch=arm64
        ts_arch=arm64
        nv_sha=ceb7e88c6b681f0515d135dcdfad54f5eb4373b25ce6172197cd9a69c758063f
        ts_sha=e6f441fac912f570d5acb20102207d72ed7dd45ce4f14db6396e1a72efbbb1e5 ;;
    *) fail 'Install Neovim and tree-sitter-cli with your distribution, then run ./install.sh.' ;;
esac

prefix="$HOME/.local/opt/dotfiles-tools"
if [ -e "$prefix" ] || [ -L "$prefix" ]; then
    printf 'Keeping existing %s\n' "$prefix"
    exit 0
fi
mkdir -p "$HOME/.local/opt"
tmp=$(mktemp -d "$HOME/.local/opt/.dotfiles.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
cache=${1:-}
fetch() {
    if [ -n "$cache" ]; then
        cp "$cache/$1" "$tmp/$1"
    else
        curl -fLSs --retry 3 --proto '=https' --proto-redir '=https' "$2/$1" -o "$tmp/$1"
    fi
    (cd "$tmp" && printf '%s  %s\n' "$3" "$1" | sha256sum -c -)
}

nv=nvim-linux-$nv_arch.tar.gz
ts=tree-sitter-linux-$ts_arch.gz
fetch "$nv" https://github.com/neovim/neovim/releases/download/v0.12.4 "$nv_sha"
fetch "$ts" https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.3 "$ts_sha"
tar -xzf "$tmp/$nv" -C "$tmp"
tools=$tmp/nvim-linux-$nv_arch
gzip -dc "$tmp/$ts" > "$tools/bin/tree-sitter"
chmod 755 "$tools/bin/tree-sitter"
"$tools/bin/nvim" --version > "$tmp/version"
head -n 1 "$tmp/version"
"$tools/bin/tree-sitter" --version
mv -T "$tools" "$prefix"
printf 'Add this line to your shell profile and run it in the current terminal\n'
printf '%s\n' 'export PATH="$HOME/.local/opt/dotfiles-tools/bin:$PATH"'
