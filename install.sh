#!/bin/sh
# Install only missing configs. Keep existing files, directories and symlinks.
set -eu
usage() { echo "Usage: ./install.sh [--dry-run] [nvim|ghostty]"; }
preview=false
apps='nvim ghostty'
for arg do
    case "$arg" in
        --dry-run) preview=true ;;
        -h|--help) usage; exit 0 ;;
        nvim|ghostty)
            if [ "$apps" != 'nvim ghostty' ]; then usage >&2; exit 2; fi
            apps=$arg ;;
        *) usage >&2; exit 2 ;;
    esac
done

repo=$(CDPATH='' cd -P "$(dirname "$0")" && pwd)
config=${XDG_CONFIG_HOME:-"$HOME/.config"}
case "$config" in
    /*) ;;
    *) echo 'Use an absolute XDG_CONFIG_HOME path.' >&2; exit 2 ;;
esac
os=$(uname -s)
for app in $apps; do
    dest=$config/$app
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        printf 'Keeping existing %s\n' "$dest"
        continue
    fi
    if "$preview"; then
        printf 'Would install %s for %s\n' "$dest" "$os"
        continue
    fi
    mkdir -p "$config"
    mkdir "$dest"
    if [ "$app" = ghostty ] && [ "$os" = Linux ]; then
        # Keep the relative shader path and omit macOS-specific appearance keys.
        cp -R "$repo/ghostty/shaders" "$dest/"
        sed -e '/^macos-/d' -e '/^font-thicken =/d' -e '/^window-colorspace =/d' \
            "$repo/ghostty/config" > "$dest/config"
    else
        cp -R "$repo/$app/." "$dest/"
    fi
    printf 'Installed %s\n' "$dest"
done
