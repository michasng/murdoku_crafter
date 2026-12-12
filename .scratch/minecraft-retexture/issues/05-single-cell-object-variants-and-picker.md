# 05: Single-cell object variants and inline variant picker

**What to build:** Let puzzle makers place and freely switch between visual variants of single-cell object types on the same map—covering flowers, all 6 rail directions (without rotation), bookshelves, furnaces, pistons, redstone lamps, and all 17 existing ores—via an inline variant thumbnail grid in the editor palette, with live Selection Preview and Cursor preview updates, in-place variant swapping on existing cells, variant-agnostic clues, and v4 JSON persistence.

**Blocked by:** 04: Minecraft object catalog, beds, proportional windows, and SVG cleanup

**Status:** ready-for-agent

- [ ] All single-cell object variants are available using only existing PNG assets:
  - `Blume`: dandelion, poppy
  - `Schiene`: 6 rail directions (north-south, east-west, north-east, north-west, south-east, south-west), placed without rotation
  - `Bücherregal`: occupied, empty
  - `Ofen`: off, on
  - `Kolben`: normal, sticky
  - `Redstone-Lampe`: off, on
  - `Erz`: all 17 existing ore PNGs (8 stone ores, 8 deepslate ores, nether gold ore)
- [ ] The main editor object palette keeps one entry per object type; selecting a type with multiple variants expands a compact inline grid of nearest-neighbor variant thumbnails directly underneath it.
- [ ] Puzzle makers can switch variants at any time and place different variants of the same object type on different cells of the same map.
- [ ] The Selection Preview and Cursor preview always render the currently active variant.
- [ ] Clicking a cell that already holds a different variant of the same object type replaces its variant in-place (with Cursor preview shown); clicking a cell with the exact same type and variant is a no-op with no Cursor preview.
- [ ] Clues treat all variants of an object type identically.
- [ ] Schema v4 persistence stores and round-trips per-cell object variants (rejecting unknown variant IDs with `FormatException`).
- [ ] Editor, map, domain/clue, and codec tests pass, `flutter analyze --fatal-infos` and `flutter test` are green, and the inline variant picker and variant placement are verified visually with `flutter-visual-check`.
