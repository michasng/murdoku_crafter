# 06: Multi-cell large chest variants (2×1 wooden and Christmas chests)

**What to build:** Add 2×1 fixed-horizontal large chest variants to `Holztruhe` and `Weihnachtstruhe` so puzzle makers can place double chests alongside single chests using the inline variant picker, with whole-object multi-cell placement and erasing, composed previews, no rotation controls, v4 persistence, and consistent single-object clue evaluation.

**Blocked by:** 05: Single-cell object variants and inline variant picker

**Status:** resolved

- [x] `Holztruhe` and `Weihnachtstruhe` each offer two variants in the inline variant picker: single (1×1) and large (2×1 horizontal, left and right parts).
- [x] Multi-cell footprint and instance resolution (ADR 0002) is variant-aware so 2×1 large chests resolve their partner cells through the same shared mechanism as beds.
- [x] Placing a large chest places both cells atomically within a single area, erasing either cell erases both, and invalid placements (crossing an area border, out of bounds, or blocked) are refused with no Cursor preview.
- [x] Rotation buttons and `R` / `Shift+R` shortcuts are disabled/hidden for large chests (fixed horizontal orientation) while remaining active for `Bett`.
- [x] The inline variant thumbnail, Selection Preview, Cursor preview, map, and printed sheet render the composed left/right large chest PNGs with nearest-neighbor scaling.
- [x] `Beside` and `Direction` clues treat a 2×1 large chest as one `Holztruhe` or `Weihnachtstruhe` instance (e.g., never beside itself).
- [x] Schema v4 persistence round-trips 2×1 large chests (both variant and multi-cell metadata) losslessly.
- [x] Domain/clue, editor, map, print, and codec tests pass, `flutter analyze --fatal-infos` and `flutter test` are green, and large chest placement and rendering are verified visually with `flutter-visual-check`.

## Comments

Resolved on `ticket/06`. Footprints now live on the variant: `ObjectVariant(id, footprint:, partTextureNames:)` with `isMultiCell`; `ObjectType.defaultFootprint` gives the default variant's footprint and `isRotatable` (true only for `bed`) gates rotation buttons and `R` / `Shift+R`. Large chests are `large_chest` / `large_christmas_chest` variants (2×1, stored with orientation south, parts `*_left` / `*_right`). `objectFootprintPositions` takes a variant; `objectInstancePositions` resolves via the cell's variant and requires matching variants, so clues, placement, erasing and previews share it. `objectPartAssetPath` / `ObjectPartPicture` take the variant. Codec stays schema-compatible (variant + orientation + partIndex per cell). Visual check was a throwaway golden render (`.scratch/screenshots/ticket-06-large-chests.png`).
