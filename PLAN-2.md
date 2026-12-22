# Restructure plan: cutiepro.nvim

Goal: structure cutiepro.nvim like kasumi.nvim (a tokyonight-style single-theme
colorscheme). Remove `scripts/`, add user hooks, tests and CI, and keep every
color byte-identical.

This tailors the kasumi plan to cutiepro. `PLAN.md` is the earlier, more
cautious draft. Where the two disagree, this file wins. Nothing here is
implemented yet.

## What differs from kasumi (analysis)

Verified by reading and running both repos on Neovim 0.13.0.

| Topic | kasumi plan assumed | cutiepro reality | Tailoring |
|---|---|---|---|
| Palette module | `colors.lua` | `palette.lua`, read directly by `lua/lualine/themes/cutiepro.lua`, every generator and `test/smoke.lua` | **Keep the name `palette`**. Class is `cutiepro.Palette`. Renaming gains nothing |
| Palette shape | 3 places per color, collapse to one table | Same pattern: a local, a `named` entry, an `M.x` field | Collapse as planned. Terminal list stays `terminal_colors` (add no alias) |
| `color_names` | ambiguous (`border`/`charcoal` share a hex), drop | **Not ambiguous** in cutiepro. Only `readme.lua` and smoke check 2d use it | Drop it together with the README generator (decided) |
| Extras | tmux, git, delta, fzf, rex, zsh, ghostty, wezterm | ghostty, wezterm, rex, zsh (2 files), **terminal** (Terminal.app, needs `srgb.icc` and `vim.base64`) | Port the 6 existing. `terminal` is cutiepro-only and stays. New targets are out of scope (decided) |
| README/swatches | hand-written tables, delete generator | README tables generated between `<!-- palette:start/end -->` markers, 19 SVG swatches, `readme.lua` (121 lines) | Follow the kasumi plan (decided), which removes the colored chips users see today |
| `link=` groups | `NormalNC = { link = 'Normal' }` | `NormalNC` has explicit fg/bg. `syntax.lua` already uses `link` in 30 places, `dap` and `neotest` in 1 each | Convert **as written**, keep existing links, add none. The snapshot records `link` fields, so a changed `NormalNC` fails it |
| Duplicate groups | assert in `groups/init.lua` | **None exist** across `highlights`, `syntax`, `plugins` (74 plugin groups, transparent on and off) | Keep the assert as a guard. No dedupe work |
| `ColorScheme` autocmd | not mentioned | `setup()` fires `ColorScheme` on reload, a deliberate fix for neotest and dadbod. Smoke sections 7 and 8 cover it | **Keep it** in `init.setup()` |
| dadbod autocmd | not mentioned | `FileType dbui` autocmd inside `get()`, already in a cleared augroup (`CutieproDadbod`) | Keep. `groups/init.lua` runs `get()` on every load, so the augroup must stay |
| Transparent | basic | `TreesitterContext` stays opaque under `transparent`. `indent-blankline` group exists | Keep both. kasumi has no indent-blankline module, list it in `groups/init.lua` |
| Min Neovim / CI | 0.10, stable+nightly | README says 0.10, CI matrix is **v0.10.0, stable, nightly** | Keep v0.10.0 in the test matrix. Add `permissions: contents: read` |
| Tooling today | n/a | No `Makefile`, `.gitignore`, `.luarc.json`, `.styluaignore`, `doc/`, `CHANGELOG.md`, tags | All new. The `.luarc.json` is copied from kasumi, and luals is then clean (67 warnings today, all missing `vim` global) |
| Baseline | n/a | smoke OK, `--check` exit 0, `stylua --check .` exit 0 | Phase 0 re-confirms before starting |
| Palette rule | none | Only the original cutiepro colors (commit 83d7f46). The header of `palette.lua` says so | Never add colors. `on_colors` retints copies only |

## Principles

- **No visual change.** Same highlights, same extras. A snapshot test proves it
  (phase 0).
- **The public API stays compatible.** `require('cutiepro').setup({ transparent })`
  and `:colorscheme cutiepro` keep working. Only additions.
- **One source of truth per fact.** Each color is declared once. The terminal
  list and the extras derive from it.
- **Everything shipped is Lua loaded on demand.** Generators live in `lua/` and
  run only when asked, never at startup.
- Copy structure, not content. No kasumi hex values, color names, README text,
  changelog text or Apache license. Cutiepro stays MIT with its credits.

## Target layout

```
cutiepro.nvim/
├── colors/cutiepro.lua            # one-line shim, unchanged
├── lua/cutiepro/
│   ├── init.lua                   # setup(), load()
│   ├── config.lua                 # defaults, types, validation
│   ├── palette.lua                # the single palette table (name unchanged)
│   ├── theme.lua                  # palette + config -> groups
│   ├── health.lua                 # :checkhealth cutiepro
│   ├── groups/
│   │   ├── init.lua               # merges the modules below
│   │   ├── editor.lua             # was highlights.lua
│   │   ├── syntax.lua             # was syntax.lua
│   │   └── plugins/*.lua          # 10 files, was plugins/
│   └── extra/
│       ├── init.lua               # build() and check(), replaces build-extras.lua
│       ├── util.lua               # was scripts/extras/shared.lua
│       ├── srgb.icc               # was scripts/extras/srgb.icc
│       └── ghostty, wezterm, rex, zsh, terminal .lua
├── lua/lualine/themes/cutiepro.lua  # unchanged
├── extras/                        # generated output, committed, unchanged paths
├── doc/cutiepro.txt               # :help cutiepro
├── tests/
│   ├── minimal_init.lua           # mini.nvim bootstrap
│   ├── palette_spec.lua  config_spec.lua  groups_spec.lua
│   ├── extras_spec.lua  smoke_spec.lua  readme_spec.lua
│   ├── snapshot.lua               # `nvim -l tests/snapshot.lua [--update]`
│   └── snapshot/highlights.lua    # characterization snapshot, phase 0
├── .github/workflows/ci.yml
├── .luarc.json  .stylua.toml  .styluaignore  .gitignore
├── Makefile                       # test, lint, extras, extras-check
├── CHANGELOG.md
└── README.md
```

Removed: `scripts/`, `assets/swatches/`, `lua/cutiepro/highlights.lua`,
`lua/cutiepro/plugins.lua`, `test/`. Kept: `assets/cutiepro.webp`.

## Design decisions

### palette.lua: one table

- Returns one table: the 13 named colors plus the editor roles (`background`,
  `background_selection`, `foreground`, `foreground_bright`, `foreground_muted`,
  `border`). Keeps today's field names exactly, so groups, lualine and the
  generators do not change.
- `terminal_colors` is the ordered ANSI list, built from a list of names, so
  index order lives in one place.
- Drops `color_names` and the `named` table.
- Annotated with `---@class cutiepro.Palette`.
- Keep the file header about the original theme and the no-new-colors rule.

### config.lua: defaults, types, validation

```lua
---@class cutiepro.Config
---@field transparent boolean         use the terminal background
---@field on_colors fun(palette: cutiepro.Palette)
---@field on_highlights fun(groups: table<string, vim.api.keyset.highlight>, palette: cutiepro.Palette)
```

- `setup()` deep-merges into defaults and validates (`vim.validate` has
  different signatures on 0.10 and 0.11, so use the same shim as kasumi).
- `on_colors` runs on a copy, so users retint without touching the cached
  module.
- `on_highlights` runs last.
- Not adding `styles`, `dim_inactive`, `cache` or a light variant.

### groups: name-keyed tables

Each module changes from `{ { 'Normal', {...} }, ... }` to
`{ Normal = {...} }`. `get(palette, options)` keeps its argument names.

- `groups/init.lua` merges every module and asserts no group is defined twice.
  Today there are no duplicates, so the assert only guards the future.
- Plugin list is explicit and includes `indent-blankline`.
- Groups apply with `pairs()`, whose order is arbitrary. This is safe because
  there are no duplicates.

### theme.lua and init.lua

- `theme.setup(options)` deep-copies the palette, runs `on_colors`, builds
  groups, runs `on_highlights`, returns `palette, groups`. Pure.
- `init.load()`: warn and return below Neovim 0.10, `highlight clear`,
  `syntax reset`, `vim.o.background = 'dark'`, `termguicolors`, `colors_name`,
  apply groups, set `terminal_color_*`.
- `init.setup()` reloads if cutiepro is active **and fires the `ColorScheme`
  autocmd**, as today.
- Lualine and the extras read the uncopied palette, so `on_colors` affects
  Neovim groups only. Document this.

### extras: generators live in lua/cutiepro/extra

- Port each `scripts/extras/<tool>.lua`. Only `require` paths, the
  `generated_note` header and the `srgb.icc` path (lines 5 and 41 of
  `terminal.lua`) change. The `zsh.lua` comment on line 140 points to
  `groups/syntax.lua`.
- `extra/init.lua` exposes `build()` and `check()`. `check()` lists stale files
  and does `cquit 1`. Swatch pruning goes away with the swatches.
- Repo root comes from `nvim_get_runtime_file('lua/cutiepro/palette.lua')`, so
  the `package.path` hack goes. The Makefile sets the runtimepath.
- Extras read the plain palette, never user hooks.
- `terminal.lua` output must stay byte-identical apart from the header.

### README and docs

- Palette tables become hand-written hex tables. `readme.lua`, the markers and
  `assets/swatches/` go.
- `readme_spec.lua` asserts every hex in `palette.lua` appears in the README.
- Update README `Development`, `Project structure`, `Contributing` and the
  `nvim -l` lines (119, 173, 185, 260 today). Keep Credits, Third-party, MIT and
  the Lualine section.
- `doc/cutiepro.txt` is hand-written: install, options, hooks, palette, plugin
  groups, extras, health.

## Phases

Each phase ends with a green check and its own commit. After every phase run
the snapshot, the smoke test (until it is ported), `--check` and `stylua`.

### Phase 0: safety net
1. Confirm a clean tree. Run smoke, `nvim -l scripts/build-extras.lua --check`
   and `stylua --check .`. All pass today.
2. Add `tests/snapshot.lua` (copy kasumi's, rename). Run `--update` on the
   current code, then commit `tests/snapshot/highlights.lua`, `.gitignore`
   (`.tests/`) and `.styluaignore` (`tests/snapshot/`).
3. If v0.10.0 can be installed, confirm the snapshot is identical there.

### Phase 1: palette.lua
Collapse to one table, add the class annotation, keep every field name and
value. **Verify:** snapshot unchanged, `--check` clean, smoke check 2d still
passes (it uses `color_names` until Phase 4, so drop `color_names` only then).

### Phase 2: config, hooks, background
Add `config.lua` and `theme.lua`, the two hooks, the 0.10 guard and
`vim.o.background`. Update `init.lua`. **Verify:** snapshot unchanged. If it
records a changed `background` field, update the snapshot in a separate commit.
Add the hook test (override one color and one group).

### Phase 3: groups
`git mv` `highlights.lua` to `groups/editor.lua`, `syntax.lua` to
`groups/syntax.lua`, `plugins/` to `groups/plugins/`. Convert every module to
name-keyed tables and replace `plugins.lua` with `groups/init.lua`. Update
smoke section 2c. **Verify:** snapshot unchanged, duplicate assert passes.

### Phase 4: extras and scripts removal
Move generators to `lua/cutiepro/extra/`, add `build()`/`check()`, add the
Makefile, shrink then delete `scripts/`, delete `readme.lua`, swatches and
`color_names`, hand-write the README palette tables. **Verify:** regenerate.
Only header text may differ, no hex changes, `CutiePro.terminal` identical
apart from the header.

### Phase 5: tests and CI
- Port the 8 smoke cases to `tests/smoke_spec.lua` and add `palette_spec`,
  `config_spec`, `groups_spec`, `extras_spec`, `readme_spec`. Delete `test/`
  only after parity.
- `ci.yml`: stylua, luals (3.13.5), `make test` on **v0.10.0**, stable and
  nightly, `make extras-check`, `permissions: contents: read`. If mini.test
  fails on v0.10.0, keep the matrix entry on the smoke test only.
- Optional contrast assertion for `foreground` on `background` (4.5:1).

### Phase 6: docs and release
`doc/cutiepro.txt`, `health.lua`, README rewrite, `CHANGELOG.md`. There are no
git tags today, so decide on a first tag (`v0.1.0`).

## Decisions

Decided:

- **README:** hex-only tables like kasumi. No generator, no swatches.
- **Extras scope:** structural move only. New targets (tmux, git, delta, fzf,
  p10k) are out of scope for this plan.
- **Old module paths:** no deprecation shims. `cutiepro.highlights`,
  `cutiepro.syntax` and `cutiepro.plugins` are internal modules, users load the
  theme through `:colorscheme cutiepro` and `require('cutiepro').setup()`, which
  keep working. There are no git tags, so no release promised those paths.
  Note the removal in `CHANGELOG.md` under Changed. Revisit only if someone
  reports a break.

Still open (defaults apply unless you say otherwise):

1. **Test runner.** Default mini.test. It needs git and network on first run
   and is unverified on v0.10.0.
2. **Min Neovim.** Default 0.10, matching the README and CI.

## Non-goals

Light variant, `styles` option, plugin autodetection, highlight caching,
bufferline themes, new palette colors. The hooks and the groups layout allow
them later without restructuring.
