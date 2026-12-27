#!/bin/sh
set -eu
repo=$(CDPATH='' cd -P "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
export HOME="$tmp/home with spaces"
unset XDG_CONFIG_HOME
cd "$tmp"
"$repo/install.sh" --dry-run
[ ! -e "$HOME/.config" ]
"$repo/install.sh"
base=$HOME/.config
cmp "$repo/nvim/.stylua.toml" "$base/nvim/.stylua.toml"
cmp "$repo/nvim/nvim-pack-lock.json" "$base/nvim/nvim-pack-lock.json"
cmp "$repo/ghostty/shaders/cursor_warp.glsl" "$base/ghostty/shaders/cursor_warp.glsl"
grep -q '^custom-shader = shaders/cursor_warp.glsl$' "$base/ghostty/config"
case "$(uname -s)" in
    Linux) if grep -Eq '^(macos-|font-thicken|window-colorspace)' "$base/ghostty/config"; then exit 1; fi ;;
    Darwin) cmp "$repo/ghostty/config" "$base/ghostty/config" ;;
esac
echo local > "$base/nvim/init.lua"
"$repo/install.sh"
[ "$(cat "$base/nvim/init.lua")" = local ]
export XDG_CONFIG_HOME="$tmp/custom config"
"$repo/install.sh" ghostty
[ ! -e "$XDG_CONFIG_HOME/nvim" ]
ln -s "$tmp/missing" "$XDG_CONFIG_HOME/nvim"
"$repo/install.sh" nvim
[ -L "$XDG_CONFIG_HOME/nvim" ] && [ ! -e "$tmp/missing" ] || exit 1
if "$repo/install.sh" --unknown 2>/dev/null; then exit 1; fi
echo 'Installer checks passed.'
