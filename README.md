# Neovim and Ghostty dotfiles

A shared setup for **Linux and macOS** with Tokyo Night, a transparent editor background and a Ghostty cursor shader.

- [Neovim](nvim/init.lua) uses native packages, Tree-sitter, LSP completion, automatic bracket pairing and formatting on save. The [lockfile](nvim/nvim-pack-lock.json) pins plugin revisions.
- [Ghostty](ghostty/config) switches between the Day and Night themes and loads the [cursor shader](ghostty/shaders/cursor_warp.glsl) using a relative path. The installer omits macOS appearance options on Linux.

[Ubuntu](#ubuntu) · [Other Linux distributions](#other-linux-distributions) · [macOS](#macos) · [Language tools](#language-tools) · [Shortcuts](#shortcuts)

## Quick start

If you have **Neovim 0.12+**, **Tree-sitter CLI 0.26.1+**, Ghostty and the [parser prerequisites](https://github.com/nvim-treesitter/nvim-treesitter#requirements), run these commands as your regular user.

```sh
git clone https://github.com/jain-rishit/dotfiles.git
cd dotfiles
./install.sh --dry-run
./install.sh
```

The [installer](install.sh) copies the configs into `$XDG_CONFIG_HOME` (normally `~/.config`). It skips existing files, directories and symlinks, including broken symlinks. It never needs sudo. To update an existing setup, compare it with this checkout and move your old config aside first. A later `git pull` updates the checkout only.

Use `./install.sh nvim` on a headless machine or `./install.sh ghostty` for the terminal alone.

## Ubuntu

Install the build dependencies and clipboard helpers. The last two packages support Wayland and X11 respectively.

```sh
sudo apt update
sudo apt install git curl ca-certificates tar gzip build-essential ripgrep wl-clipboard xclip
git clone https://github.com/jain-rishit/dotfiles.git
cd dotfiles
```

Install Ghostty on a graphical desktop. Choose one method from the [Ghostty package guide](https://ghostty.org/docs/install/binary).

| Ubuntu version | Command |
| --- | --- |
| 26.04 and later with the package available | `sudo apt install ghostty` |
| Earlier releases with Snap enabled | `sudo snap install ghostty --classic` |

If your distribution's Neovim or Tree-sitter CLI is too old, use the [Linux tools helper](scripts/linux-tools.sh) on x86-64 or ARM64 Ubuntu. Skip the first two lines if both tools already meet the requirements.

```sh
./scripts/linux-tools.sh
export PATH="$HOME/.local/opt/dotfiles-tools/bin:$PATH"
nvim --version | head -n 1
tree-sitter --version
./install.sh
```

When using the helper, add the export line once to your shell startup file, such as `~/.bashrc` or `~/.zshrc`, so new terminals see the same versions.

## Other Linux distributions

The config installer uses POSIX sh and works independently of the package manager. Install Git, curl, tar, gzip, a C compiler, ripgrep, Neovim, the Tree-sitter CLI and a clipboard provider. Use `wl-clipboard` for Wayland or `xclip` for X11. For Ghostty, use a desktop with graphics support.

| Distribution | Setup notes |
| --- | --- |
| Debian and derivatives | Use the Ubuntu prerequisite commands above. Choose the [Debian package or Snap](https://ghostty.org/docs/install/binary) for Ghostty. |
| Fedora | `sudo dnf install git curl tar gzip gcc gcc-c++ make ripgrep wl-clipboard`. See the [Fedora COPR instructions](https://ghostty.org/docs/install/binary#fedora) for Ghostty. |
| Arch Linux | `sudo pacman -Syu --needed git curl tar gzip base-devel ripgrep wl-clipboard neovim tree-sitter-cli ghostty` |
| openSUSE | `sudo zypper install git curl tar gzip gcc gcc-c++ make ripgrep wl-clipboard neovim ghostty`. Check the CLI version separately. |
| Alpine, NixOS and other systems | Use native packages for the editor, CLI and [Ghostty](https://ghostty.org/docs/install/binary). Check the versions before installing the configs. |

Use the [quick start](#quick-start) after installing dependencies. The optional helper targets **glibc Linux on x86-64 and ARM64** and needs GNU coreutils. It verifies SHA-256 checksums for [Neovim 0.12.4](https://github.com/neovim/neovim/releases/tag/v0.12.4) and [Tree-sitter 0.27.3](https://github.com/tree-sitter/tree-sitter/releases/tag/v0.27.3) before extraction. It keeps everything under `~/.local/opt/dotfiles-tools` and skips an existing installation. You can pass a directory containing both original release archives for offline tool installation.

## macOS

Install Xcode Command Line Tools for the compiler and clangd. Then install the apps and follow the [quick start](#quick-start).

```sh
brew install git neovim tree-sitter-cli ripgrep
brew install --cask ghostty
```

## First launch

Open Neovim with an internet connection. Approve the plugin installation if prompted, wait for parser installation to finish, then restart Neovim. Open a source file and run `:checkhealth vim.lsp` to inspect the attached language servers. Reload Ghostty with **Ctrl + Shift + comma** on Linux or **Command + Shift + comma** on macOS.

## Language tools

Install only the tools you use, then restart Neovim. The [server configurations](nvim/lsp) look for commands on PATH. Python also checks the project's `.venv/bin` directory. The Linux examples assume the indicated toolchain or package manager is installed.

| Languages | Linux | macOS |
| --- | --- | --- |
| C and C++ | `sudo apt install clangd` on Ubuntu or your distro's clangd package | Xcode Command Line Tools |
| Rust | `rustup component add rust-analyzer rust-src rustfmt` | Same rustup command |
| Go | `go install golang.org/x/tools/gopls@latest` and add `$(go env GOPATH)/bin` to PATH | Go and `brew install gopls` |
| JavaScript and JSX | `npm install -g typescript-language-server` with Node.js | `brew install node typescript-language-server` |
| Python | `uv tool install ty` and `uv tool install ruff` | `brew install ty ruff` |
| Java | Install [Eclipse JDT LS](https://github.com/eclipse-jdtls/eclipse.jdt.ls) and its required JDK. Expose `jdtls` on PATH. | `brew install jdtls` |
| Kotlin | Install [kotlin-language-server](https://github.com/fwcd/kotlin-language-server) and its Java runtime | `brew install kotlin-language-server` |
| Fortran | `uv tool install fortls` and install `findent` with your package manager | `brew install fortls findent` |
| Lua | Install `lua-language-server` and `stylua` | `brew install lua-language-server stylua` |

The JavaScript server prefers a project's own tsserver. For standalone files, install the [fallback](nvim/lsp/ts_ls.lua) on either OS.

```sh
npm install --prefix "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tsserver" --ignore-scripts typescript@6
```

Neovim uses four spaces per Tab. Individual formatters can apply their own rules on save. For the same C and C++ fallback, put the following in `~/.clang-format` if you have no existing style file. A closer project file takes precedence.

```yaml
BasedOnStyle: LLVM
IndentWidth: 4
TabWidth: 4
UseTab: Never
```

## Shortcuts

| Mode | Keys | Action |
| --- | --- | --- |
| Insert | Ctrl + Space | Show suggestions |
| Insert | Tab | Accept completion, advance a snippet, or indent |
| Visual | Alt + ↑ / ↓ on Linux, Option + ↑ / ↓ on macOS | Move selected lines and keep the selection |
| Normal | Ctrl + S | Save all modified buffers |
| Normal | `-` | Browse the parent directory in Oil |
| Normal | Space twice | Switch buffers |
| Normal | Space then `sf` / `sg` | Find files / search text |

## Testing

Run `./tests/install.sh` to check fresh installs, custom config paths, single-app selection, dry runs and preservation of existing configs. It uses a temporary home directory.

## Credits

Adapted from [vanderoost/dotfiles](https://github.com/vanderoost/dotfiles) under the [MIT license](LICENSE). The cursor shader comes from [Sahaj Bhatt's Ghostty cursor shaders](https://github.com/sahaj-b/ghostty-cursor-shaders) and retains its MIT notice in the source.
