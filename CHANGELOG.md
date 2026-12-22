# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-22

The code was restructured into a layered colorscheme layout. Every highlight
and every generated extra keeps its color.

### Added

- `on_colors` hook to retint the palette, and `on_highlights` hook to change or
  add highlight groups by name.
- Option validation in `setup()`.
- `:checkhealth cutiepro` and `:help cutiepro`.
- Tests with mini.test, including a highlight snapshot.
- `make test`, `make lint`, `make extras` and `make extras-check`.

### Changed

- Highlight groups are name-keyed tables under `lua/cutiepro/groups/`, built
  by `lua/cutiepro/theme.lua` from the palette and the config.
- The internal modules `cutiepro.highlights`, `cutiepro.syntax` and
  `cutiepro.plugins` are removed. Use `setup()` and `:colorscheme cutiepro`.
- The extras generators now live in `lua/cutiepro/extra/` and run with
  `make extras`.
- The README palette tables are written by hand and show hex values.

### Removed

- `scripts/` and the palette swatches.

[Unreleased]: https://github.com/ryanjayleyva/cutiepro.nvim/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/ryanjayleyva/cutiepro.nvim/releases/tag/v0.1.0
