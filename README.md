# Neovim and Ghostty dotfiles

A macOS setup with Tokyo Night, a transparent editor background, and a cursor shader in Ghostty.

- [Neovim](nvim/init.lua) uses native package management, Tree-sitter, LSP completion, automatic bracket pairing, and formatting on save. The [lockfile](nvim/nvim-pack-lock.json) records plugin revisions.
- [Ghostty](ghostty/config) switches between the Day and Night themes and loads the [cursor shader](ghostty/shaders/cursor_warp.glsl) relative to the config directory.

## Set up on macOS

Start with Neovim 0.12 or later, Ghostty, Git, the GitHub CLI, and the Xcode Command Line Tools. The command line tools provide a C compiler and clangd.

```sh
brew install neovim tree-sitter-cli ripgrep
brew install --cask ghostty
gh repo clone jain-rishit/dotfiles "$HOME/Developer/dotfiles"
cd "$HOME/Developer/dotfiles"
```

Copy each config into a vacant location. The commands below skip existing directories and symlinks. If you have an existing setup, compare it with the copy in this repository before merging changes.

```sh
mkdir -p "$HOME/.config"
for app in nvim ghostty; do
    dest="$HOME/.config/$app"
    if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then
        cp -R "$app" "$dest"
    else
        printf 'Keeping existing %s\n' "$dest"
    fi
done
```

Open Neovim, approve plugin installation if prompted, and allow the parsers to finish installing. Restart Neovim and run `:checkhealth vim.lsp` with a source file open. Reload Ghostty with **Command + Shift + comma**.

## Language tools

Install the tools for the languages you use. The [server configurations](nvim/lsp) expect their executables on your PATH.

| Languages | Tools |
| --- | --- |
| C and C++ | clangd from the Xcode Command Line Tools |
| Rust | `rustup component add rust-analyzer rust-src rustfmt` |
| Go | Go toolchain and `brew install gopls` |
| JavaScript and JSX | `brew install node typescript-language-server` |
| Python | `brew install ty ruff` |
| Java | `brew install jdtls` |
| Kotlin | `brew install kotlin-language-server` |
| Fortran | `brew install fortls findent` |
| Lua | `brew install lua-language-server stylua` |

The JavaScript server prefers a project's own tsserver. For standalone files, install the fallback used by [ts_ls.lua](nvim/lsp/ts_ls.lua).

```sh
npm install --prefix "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tsserver" --ignore-scripts typescript@6
```

Neovim defaults to four spaces per Tab. Individual formatters can apply their own rules on save. For the same C and C++ fallback, put the following in `~/.clang-format` if you have no existing style file. A closer project file takes precedence.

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
| Visual | Option + ↑ / ↓ | Move selected lines and keep the selection |
| Normal | Ctrl + S | Save all modified buffers |
| Normal | `-` | Browse the parent directory in Oil |
| Normal | Space twice | Switch buffers |
| Normal | Space then `sf` / `sg` | Find files / search text |

## Credits

Adapted from [vanderoost/dotfiles](https://github.com/vanderoost/dotfiles) under the [MIT license](LICENSE). The cursor shader comes from [Sahaj Bhatt's Ghostty cursor shaders](https://github.com/sahaj-b/ghostty-cursor-shaders) and retains its MIT notice in the source.
