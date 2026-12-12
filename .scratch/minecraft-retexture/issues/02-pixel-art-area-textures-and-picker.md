# 02: Pixel-art area textures and scrollable texture picker (schema v4)

**What to build:** Replace the 10 SVG area textures with all 59 pre-generated Minecraft-style PNG area textures (rendering frame 0 for spritesheets until animation is added), upgrade the area creation/edit dialog to a scrollable grid of swatches ordered by material family without text labels, bump puzzle JSON persistence to schema version 4 as a clean break from v3, update print preloading for PNG area textures, and delete the obsolete area SVGs.

**Blocked by:** None (can start immediately)

**Status:** resolved

- [ ] All 59 existing PNG area textures are available as area textures, ordered by material family (wood planks, stone/bricks, grass biomes, liquids/magma, earth/sand/snow/ice, nether/end/misc).
- [ ] Every area texture renders on the map and on printed sheets at 1 texture tile per cell with nearest-neighbor scaling (no anti-aliasing); vertical spritesheets render their first 16×16 frame cleanly without distortion.
- [ ] The area texture picker displays a bounded, scrollable grid of pixel-art swatches with no text labels, usable on both desktop and narrow layouts.
- [ ] Puzzle JSON persistence uses schema version 4, round-trips all 59 area textures, and rejects schema version 3 and unknown texture IDs with a `FormatException`.
- [ ] Printed puzzle sheets precache PNG area textures so no area renders blank when rasterized (ADR 0001).
- [ ] All 10 replaced area SVG files are deleted and asset declarations are updated.
- [ ] Area texture loading, map rendering, print sheet, editor, and codec tests pass, `flutter analyze --fatal-infos` and `flutter test` are green, and the map and texture picker are verified visually with `flutter-visual-check`.

## Comments

Resolved. `AreaTexture` now has 59 values ordered by material family, each with an `assetName` (PNG file in `assets/textures/`); persisted by enum name in schema v4 (v3 rejected). `loadAreaTextureImages` decodes the PNGs and keeps only the first square frame of spritesheets, rendered with nearest-neighbor filtering. Printing reuses these preloaded images, so no extra precache was needed. Renamed values: `woodPlanks`→`oakPlanks`, `grass`→`grassBlockTopPlains`, `water`→`waterStill`.
