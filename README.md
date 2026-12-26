# vis-plugins-w0x7y

my [vis](https://github.com/martanne/vis) plugins in one place. each plugin lives in its own repository and works standalone on any vis setup

### plugins

~ [vis-ts-highlight](https://github.com/w0x7y/vis-ts-highlight) — tree-sitter syntax highlighting using compiled `.so` parsers and `highlights.scm` queries (reuses neovim's if installed), falling back to lpeg\
~ [vis-semantic-tokens](https://github.com/w0x7y/vis-semantic-tokens) — lsp semantic token highlighting layered over lpeg or vis-ts-highlight, hooks into any `vis-lspc` setup without patching it\
~ [vis-gitsigns](https://github.com/w0x7y/vis-gitsigns) — git diff signs against the index in the line numbers (`number`, `bar` or `background`), updated as you type, and the cursor line's blame after its end. ships the vis patch below\
~ [vis-cursorshape](https://github.com/w0x7y/vis-cursorshape) — mode-dependent terminal cursor shapes (block, bar, underline), like neovim. ships the second vis patch below\
~ [vis-diredit](https://github.com/w0x7y/vis-diredit) — edit a folder like a buffer, a port of [oil.nvim](https://github.com/stevearc/oil.nvim)\
~ [vis-smartindent](https://github.com/w0x7y/vis-smartindent) — smart indentation while typing: indents after a line that opens a block, splits `{|}` over three lines and dedents closing brackets and words like `end`\
~ [vis-indent-guides](https://github.com/w0x7y/vis-indent-guides) — a `│` at each indent level, like indent-blankline.nvim\
~ [vis-cmp](https://github.com/w0x7y/vis-cmp) — a completion menu, like blink.cmp: language server, path and buffer completions fuzzy-matched as you type, each kind in its theme color, with a docs panel\
~ [vis-peek](https://github.com/w0x7y/vis-peek) — `K` on a name shows its definition in a popup: a function's source, the line that creates a variable\
~ [vis-statusbar](https://github.com/w0x7y/vis-statusbar) - hide, blank, or restyle inactive splits' status bars as focus moves\
~ [vis-lazygit](https://github.com/w0x7y/vis-lazygit): lazygit inside vis, floating over your buffer with `win:text_pos`, or in a tmux popup or fullscreen on stock vis

### install

#### with vis-plug

add the plugins you want to your existing [vis-plug](https://github.com/erf/vis-plug) list in `visrc.lua`

```lua
{ "w0x7y/vis-ts-highlight" },
{ "w0x7y/vis-semantic-tokens" },
{ "w0x7y/vis-gitsigns" },
{ "w0x7y/vis-cursorshape" },
{ "w0x7y/vis-diredit" },
{ "w0x7y/vis-smartindent" },
{ "w0x7y/vis-indent-guides" },
{ "w0x7y/vis-cmp" },
{ "w0x7y/vis-peek" },
{ "w0x7y/vis-statusbar" },
{ "w0x7y/vis-lazygit" },
```

run `:plug-install`. if you picked vis-ts-highlight or vis-lazygit (for the floating window), build their native helpers in the checkout before restarting vis

```sh
PLUG_HOME="${VIS_PLUG_HOME:-${XDG_CACHE_HOME:-$HOME/.cache}/vis-plug}"
make -C "$PLUG_HOME/plugins/vis-ts-highlight"
make -C "$PLUG_HOME/plugins/vis-lazygit"
```

use the path you set with `plug.path()` if it differs from the one above.

#### manual install

you can also clone and load the plugins directly, as in the [previous dotfiles config](https://github.com/w0x7y/w0x7y.dots/tree/6f5de140db4a1f3c9d737494492472a54cd347ec/vis). to install the collection at once, run

```sh
git clone --recurse-submodules https://github.com/w0x7y/vis-plugins-w0x7y
make -C vis-plugins-w0x7y # builds vis-ts-highlight/ts.so and vis-lazygit/vis-lazygit-pty
VIS_PLUGIN_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/vis/plugins"
mkdir -p "$VIS_PLUGIN_DIR"
cp -R vis-plugins-w0x7y/vis-* "$VIS_PLUGIN_DIR/"
```

or clone only the repos you want into that directory. add the corresponding lines to `visrc.lua` after `require("vis")`

```lua
require("plugins/vis-ts-highlight")
require("plugins/vis-semantic-tokens")
require("plugins/vis-gitsigns")
require("plugins/vis-cursorshape")
require("plugins/vis-diredit")
require("plugins/vis-smartindent")
require("plugins/vis-indent-guides")
require("plugins/vis-cmp")
require("plugins/vis-peek")
require("plugins/vis-statusbar")
require("plugins/vis-lazygit")
```

if you clone vis-ts-highlight or vis-lazygit on their own, run `make` in their folders before starting vis (`vis-lazygit` skips `make` on stock vis).

#### setup for either method

- load and configure vis-lspc before vis-cmp and vis-peek so their keybindings take precedence. vis-semantic-tokens and vis-peek use vis-lspc and a language server. vis-cmp uses them for lsp completions.
- bind `require("plugins/vis-diredit").open_parent` to the key you want after the plugin loads. vis-diredit uses `vis-menu`.
- see the individual readmes for settings and the [patched build](#patched-vis) below for features that use `win:text_pos`.

### patched vis

on stock vis, vis-indent-guides shades cells (with configurable background color and opacity), vis-cmp opens `fzf` (falling back to `vis-menu`) on `<C-space>`, vis-peek opens a syntax-highlighted preview split and vis-lazygit opens lazygit in a tmux popup or fullscreen via `:!`.

vis-gitsigns' blame, vis-indent-guides' glyphs, the vis-cmp and vis-peek popups and the vis-lazygit floating window draw with `win:text_pos`, which [vis-gitsigns' patch](vis-gitsigns/patches/text_pos.patch) adds to vis. on arch, [`pkgbuild/`](pkgbuild/PKGBUILD) builds the arch vis package with it as `vis-text-pos`, which replaces `vis` and keeps `vis-lexers`. pacman won't swap it back on an update, and its binary and `/usr/share/vis` come from one build. both builds also take [vis-cursorshape's patch](vis-cursorshape/patches/sync_output.patch), which sends each frame as one synchronized update so the cursor doesn't flicker through the line numbers

```sh
cd vis-plugins-w0x7y/pkgbuild && makepkg -si
```

on gentoo, [`gentoo/`](gentoo/) is an overlay with the same build as `app-editors/vis::w0x7y`, on ::gentoo's vis ebuild. mask `app-editors/vis::gentoo` so an update won't swap it back

```sh
echo 'app-editors/vis::gentoo' > /etc/portage/package.mask/vis
printf '[w0x7y]\nlocation = %s\n' "$PWD/vis-plugins-w0x7y/gentoo" > /etc/portage/repos.conf/w0x7y.conf
emerge app-editors/vis::w0x7y
```

### layout

```text
vis-ts-highlight/      tree-sitter syntax highlighting
vis-semantic-tokens/   lsp semantic tokens for vis-lspc
vis-gitsigns/          git signs in the line numbers
vis-cursorshape/       cursor shapes by mode
vis-diredit/           folder editing buffer
vis-smartindent/       smart indentation while typing
vis-indent-guides/     indent guides
vis-cmp/               completion menu
vis-peek/              definition popup
vis-statusbar/         active-window status bar control
vis-lazygit/           lazygit floating modal or fullscreen integration
pkgbuild/              vis with both patches, as an arch package
gentoo/                vis with both patches, as a gentoo overlay
Makefile               builds vis-ts-highlight/ts.so and vis-lazygit/vis-lazygit-pty
LICENSE                mit
```

_license: [mit](./LICENSE)_
