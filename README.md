# vis-plugins-w0x7y

my [vis](https://github.com/martanne/vis) plugins in one place. each plugin lives in its own repository and works standalone on any vis setup

### plugins

~ [vis-ts-highlight](https://github.com/w0x7y/vis-ts-highlight) — tree-sitter syntax highlighting using compiled `.so` parsers and `highlights.scm` queries (reuses neovim's if installed), falling back to lpeg\
~ [vis-semantic-tokens](https://github.com/w0x7y/vis-semantic-tokens) — lsp semantic token highlighting layered over lpeg or vis-ts-highlight, hooks into any `vis-lspc` setup without patching it\
~ [vis-gitsigns](https://github.com/w0x7y/vis-gitsigns) — git diff signs against the index in the line numbers (`number`, `bar`, `background` or `sign`, a gitsigns.nvim-style bar before them), updated as you type, and the cursor line's blame after its end. ships the vis patch below\
~ [vis-cursorshape](https://github.com/w0x7y/vis-cursorshape) — mode-dependent terminal cursor shapes (block, bar, underline), like neovim. ships the second vis patch below\
~ [vis-diredit](https://github.com/w0x7y/vis-diredit) — edit a folder like a buffer, a port of [oil.nvim](https://github.com/stevearc/oil.nvim)\
~ [vis-smartindent](https://github.com/w0x7y/vis-smartindent) — smart indentation while typing: indents after a line that opens a block, splits `{|}` over three lines and dedents closing brackets and words like `end`\
~ [vis-indent-guides](https://github.com/w0x7y/vis-indent-guides) — a `│` at each indent level, like indent-blankline.nvim\
~ [vis-cmp](https://github.com/w0x7y/vis-cmp) — a completion menu, like blink.cmp: language server, path and buffer completions fuzzy-matched as you type, each kind in its theme color, with a docs panel\
~ [vis-peek](https://github.com/w0x7y/vis-peek) — `K` on a name shows its definition in a popup: a function's source, the line that creates a variable

### install

clone everything at once:

```sh
git clone --recurse-submodules https://github.com/w0x7y/vis-plugins-w0x7y
make -C vis-plugins-w0x7y # builds vis-ts-highlight/ts.so
cp -r vis-plugins-w0x7y/vis-* ~/.config/vis/plugins/
```

or clone only the plugin you want from its own repo above. each plugin's `README.md` has its requirements and `visrc.lua` options

### patched vis

vis-gitsigns' thin bar and blame, vis-indent-guides, vis-cmp and vis-peek draw with `win:text_pos`, which [vis-gitsigns' patch](vis-gitsigns/patches/text_pos.patch) adds to vis. on arch, [`pkgbuild/`](pkgbuild/PKGBUILD) builds the arch vis package with it as `vis-text-pos`, which replaces `vis` and keeps `vis-lexers`. pacman won't swap it back on an update, and its binary and `/usr/share/vis` come from one build. both builds also take [vis-cursorshape's patch](vis-cursorshape/patches/sync_output.patch), which sends each frame as one synchronized update so the cursor doesn't flicker through the line numbers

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
vis-gitsigns/          git signs in the gutter
vis-cursorshape/       cursor shapes by mode
vis-diredit/           folder editing buffer
vis-smartindent/       smart indentation while typing
vis-indent-guides/     indent guides
vis-cmp/               completion menu
vis-peek/              definition popup
pkgbuild/              vis with both patches, as an arch package
gentoo/                vis with both patches, as a gentoo overlay
Makefile               builds vis-ts-highlight/ts.so
LICENSE                mit
```

_license: [mit](./LICENSE)_
