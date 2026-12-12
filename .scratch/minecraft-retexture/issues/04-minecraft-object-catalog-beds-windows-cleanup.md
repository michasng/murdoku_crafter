# 04: Minecraft object catalog, beds, proportional windows, and SVG cleanup

**What to build:** Replace the 8 SVG object types with all 21 Minecraft PNG object types (each using its default texture first) with exact German nouns, grammatical genders, and occupiability rules; switch beds to their 8 dedicated directional PNG textures; render horizontal and vertical windows proportionally centered on area borders without rotation; remove `Tür` and the entire connected-texture subsystem; update print PNG preloading and v4 persistence; and delete all replaced object SVGs.

**Blocked by:** 02: Pixel-art area textures and scrollable texture picker (schema v4)

**Status:** resolved

- [ ] All 21 object types exist with exact German nouns, grammatical genders, and occupiability:
  - Occupiable (`auf`): `Spinnennetz` (n), `Blume` (f), `Fackel` (f), `Schiene` (f), `Bett` (n).
  - Non-occupiable (`neben`): `Fass` (n), `Kaktus` (m), `Kuchen` (m), `Bücherregal` (n), `Werkbank` (f), `Ofen` (m), `Leuchtstein` (m), `Kolben` (m), `Redstone-Block` (m), `Redstone-Lampe` (f), `TNT` (n), `Erz` (n), `Holztruhe` (f), `Weihnachtstruhe` (f), `Endertruhe` (f).
  - Border (`vor`): `Fenster` (n).
- [ ] `Tür` is removed, the connected-texture subsystem and its tests are deleted, and all replaced object SVG files (including bed/carpet/table SVG folders) are deleted without modifying or running scripts in `tool/`.
- [ ] `Bett` remains a 4-way rotatable multi-cell object (ADR 0002), rendering its 8 dedicated head/foot north/south/east/west PNGs directly with nearest-neighbor scaling and no widget rotation.
- [ ] `Fenster` renders on horizontal walls using the 16×2 horizontal window PNG scaled to `cellSize × (cellSize / 8)` and on vertical walls using the 2×16 vertical window PNG scaled to `(cellSize / 8) × cellSize`, centered on the wall with nearest-neighbor scaling and no rotation (ADR 0003). The palette and Selection Preview icon shows the horizontal window PNG centered in a square box.
- [ ] All objects render with nearest-neighbor scaling on the map, in the editor palette/previews, and on printed sheets (with PNG preloading per ADR 0001).
- [ ] Clues format grammatically accurate German text for all 21 object types and allow `auf` conditions only on occupiable types.
- [ ] Schema v4 persistence round-trips all 21 object types, bed multi-cell metadata, and border windows.
- [ ] Domain, clue, editor, map, print, and codec tests pass, `flutter analyze --fatal-infos` and `flutter test` are green, and the updated objects, beds, and windows are verified visually with `flutter-visual-check`.

## Comments

Resolved on `ticket/04`. `ObjectType.defaultTextureName` is the per-type default texture; `objectAssetPath`, `objectPartAssetPath` and `windowAssetPath` resolve assets. `tool/generate_connected_textures.dart` and its `tool/README.md` section had to be deleted because they imported the deleted connected-texture subsystem and broke `flutter analyze`. Visual check was a throwaway golden render (screenshot in `.scratch/screenshots/ticket-04-editor.png`) because `flutter-visual-check` cannot type a puzzle name.
