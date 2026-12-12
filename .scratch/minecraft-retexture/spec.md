# Minecraft Pixel-Art Retexture

Status: ready-for-agent

## Problem Statement

The app currently renders maps, areas, objects, and the murder reveal with a small set of flat SVG graphics (10 area textures and 8 object types). Puzzle makers want to build and play Murdoku puzzles in a rich Minecraft-inspired pixel-art aesthetic using the pre-generated PNG texture and object library—complete with animated liquid/magma floors, a wide variety of themed objects, visual object variants, large double chests, and a pixel-art iron sword for the reveal—without losing crisp pixel edges or cluttering clue logic.

## Solution

Replace the SVG area textures, SVG objects, connected-texture system, and SVG reveal knife with the pre-generated Minecraft-style PNG assets rendered with nearest-neighbor (no anti-aliasing) scaling:

- **Areas** gain 59 pixel-art floor textures, including 5 animated spritesheets (water variants, lava, and magma) that loop smoothly in lockstep on screen and freeze cleanly on frame 0 when printing.
- **Objects** transition to 21 Minecraft-themed object types across occupiable objects, non-occupiable objects, multi-cell objects, and the border window. Visual **object variants** let puzzle makers place different appearances (such as 17 ores, 6 rail directions, lit/unlit furnaces, or single vs. 2×1 large chests) while clues continue to refer strictly to the object type.
- **The editor** keeps a clean one-entry-per-type object palette with an inline variant thumbnail grid for switching variants freely on the same map, and upgrades the area texture picker to a scrollable grid grouped by material family.
- **The reveal** replaces the knife SVG with the pixel-art iron sword, scaled crisply and swung from its handle.
- **Persistence** makes a clean break to schema version 4, removing obsolete SVG assets and connected-texture logic.

## User Stories

### Area Textures & Animation

1. As a puzzle maker, I want to choose from all 59 pixel-art area textures when creating or editing an area, so that my maps can depict diverse Minecraft biomes and rooms.
2. As a puzzle maker, I want the area texture picker to display a scrollable grid of swatches ordered by material family without text labels, so that I can browse 59 textures quickly without dialog overflow.
3. As a puzzle maker, I want every pixel-art area texture to scale to one cell with nearest-neighbor filtering and no anti-aliasing, so that individual pixels stay sharp at any zoom level.
4. As a player, I want water (normal, swamp, tropical) and lava area textures to animate by advancing one frame every 0.1 seconds in a forward loop, so that liquid areas feel alive on the map.
5. As a player, I want the magma area texture to animate by advancing one frame every 0.4 seconds in a forward loop, so that magma pulses at a slower, distinct cadence.
6. As a player, I want all cells sharing an animated area texture across the map to advance in lockstep, so that multi-cell bodies of water, lava, or magma look seamless.
7. As a puzzle maker, I want animated textures to animate in the area texture picker as well, so that I can preview their motion before selecting them.
8. As a player or puzzle maker, I want printed puzzle sheets to render frame 0 of any animated area texture, so that PDF and paper output is deterministic and crisp.

### Objects, Variants & Multi-Cell Placement

9. As a puzzle maker, I want to place occupiable objects—`Spinnennetz`, `Blume`, `Fackel`, `Schiene`, and `Bett`—so that persons can stand on them and clues can use `auf`.
10. As a puzzle maker, I want to place non-occupiable objects—`Fass`, `Kaktus`, `Kuchen`, `Bücherregal`, `Werkbank`, `Ofen`, `Leuchtstein`, `Kolben`, `Redstone-Block`, `Redstone-Lampe`, `TNT`, `Erz`, `Holztruhe`, `Weihnachtstruhe`, and `Endertruhe`—so that persons cannot stand on them and clues refer to them with `neben` or directions.
11. As a puzzle maker, I want `Fenster` to remain available as a border object on area borders (walls) while `Tür` is removed, so that border objects match the available pixel-art assets.
12. As a puzzle maker, I want to see one entry per object type in the main editor object palette, so that the palette stays concise despite ~60 object textures.
13. As a puzzle maker, I want selecting an object type that has variants to expand a compact inline grid of variant thumbnails directly underneath it in the palette, so that I can pick any variant easily.
14. As a puzzle maker, I want to switch object variants at any time after selecting an object type, so that I can place multiple different variants of the same object type (such as coal ore and diamond ore, or straight and curved rails) on the same map.
15. As a puzzle maker, I want the Selection Preview to display the currently active variant of the selected object type, so that I always know exactly which variant I am about to place.
16. As a puzzle maker, I want the Cursor preview on the map to render the currently active variant (and its footprint, for multi-cell variants) before I click, so that I can verify placement visually.
17. As a puzzle maker, I want clicking a cell that already holds a different variant of the same object type to replace its variant in-place, so that I do not have to erase a cell just to swap e.g. an unlit furnace for a lit one.
18. As a puzzle maker, I want clicking a cell that already holds the exact same object type and variant to be a no-op with no Cursor preview, so that redundant clicks do nothing.
19. As a puzzle maker, I want to place all 6 rail variants (`north-south`, `east-west`, `north-east`, `north-west`, `south-east`, `south-west`) directly as variants without needing rotation controls, so that building tracks is fast and intuitive.
20. As a puzzle maker, I want to choose between dandelion and poppy as variants of `Blume`, so that I can decorate areas with varied flowers that all count as `Blume`.
21. As a puzzle maker, I want to choose among all 17 existing ore textures (stone ores, deepslate ores, and nether gold ore) as variants of `Erz`, so that mines look varied while clues simply reference `Erz`.
22. As a puzzle maker, I want to toggle visual variants for `Bücherregal` (occupied/empty), `Ofen` (off/on), `Kolben` (normal/sticky), and `Redstone-Lampe` (off/on), so that rooms can have realistic visual states without multiplying clue types.
23. As a puzzle maker, I want to choose between a 1×1 single chest and a 2×1 horizontal large chest as variants of `Holztruhe` and of `Weihnachtstruhe`, so that I can place double chests that still count as a wooden chest or Christmas chest respectively.
24. As a puzzle maker, I want a 2×1 large chest to behave as a multi-cell object with a fixed horizontal orientation—placed and erased as a whole within a single area, without rotation controls—so that it never breaks into mismatched halves.
25. As a puzzle maker, I want to continue placing and rotating `Bett` in all four cardinal orientations using dedicated north, south, east, and west head/foot PNG textures, so that beds look crisp and properly shaded in every direction.
26. As a puzzle maker, I want horizontal windows on horizontal area borders to render using the 16×2 horizontal window texture scaled to `cellSize × (cellSize / 8)`, and vertical windows on vertical area borders to render using the 2×16 vertical window texture scaled to `(cellSize / 8) × cellSize`, centered on the wall with no rotation, so that pixel-art windows align cleanly with area borders.
27. As a puzzle maker, I want the palette and Selection Preview icon for `Fenster` to show the horizontal window texture centered in a square box, so that it is clearly recognizable as a tool.
28. As a player, I want all pixel-art objects and windows to render with nearest-neighbor scaling (no anti-aliasing) both on screen and when printed, so that pixel art never looks blurry.

### Clues & Domain Rules

29. As a player, I want clues to refer to every object by its German object type name and grammatical gender regardless of which object variant is placed on the map, so that visual variety never complicates puzzle deduction.
30. As a player, I want German clues to read naturally with exact names and genders—including `das Spinnennetz`, `der Leuchtstein`, `das TNT`, `die Holztruhe`, `die Weihnachtstruhe`, `die Endertruhe`, `das Erz`, `die Blume`, `die Schiene`, `die Fackel`, `das Fass`, `der Kaktus`, `der Kuchen`, `das Bücherregal`, `die Werkbank`, `der Ofen`, `der Kolben`, `der Redstone-Block`, `die Redstone-Lampe`, `das Bett`, and `das Fenster`.
31. As a player, I want a 2×1 large chest to be treated as a single multi-cell object by `Beside` and `Direction` conditions (just like a bed), so that clue logic stays consistent across all multi-cell objects.
32. As a player, I want `On` (`auf`) conditions to be available only for occupiable objects (`Spinnennetz`, `Blume`, `Fackel`, `Schiene`, `Bett`), so that clues never ask to place a person on a solid block or chest.

### Murder Reveal & Persistence

33. As a player, I want the murder reveal animation to swing the pixel-art iron sword (scaled crisply with nearest-neighbor filtering to cell size and pivoted around its bottom-left handle) instead of the old SVG knife, so that the reveal matches the Minecraft theme.
34. As a puzzle maker, I want my puzzles—including the new area textures, new object types, per-cell object variants, multi-cell metadata for beds and large chests, and border windows—to save, reload, export, and import losslessly under JSON schema version 4.
35. As a maintainer, I want all replaced SVG assets and the unused connected-texture subsystem deleted from the repository, so that there is no dead code or stale art left behind.

## Implementation Decisions

### Area Textures & Spritesheet Animation

- **Area texture catalog**: Replace the 10-entry `AreaTexture` enum with all 59 existing PNG textures, ordered by material family (wood planks, stone and bricks, grass biomes, animated liquids/magma, earth/sand/snow/ice, and nether/end/misc) so the editor picker can render them in a natural visual order without extra grouping metadata or text labels.
- **Spritesheet metadata**: Each `AreaTexture` declares its animation frame duration (null for static 16×16 textures; `100ms` for the three water textures and lava; `400ms` for magma). On load, the texture loader decodes each PNG directly (replacing SVG rasterization) and slices any image whose height exceeds its width into `height ~/ width` square frames (16×16 each), returning an ordered list of frames per texture.
- **Lockstep animation & print freezing**: Map rendering and the area texture picker share a single frame clock / phase source (or deterministic elapsed-time calculation from a ticker) so all cells of the same animated texture advance in lockstep in a forward loop (`0 → 1 → … → frameCount - 1 → 0`). Static/print rendering (`PuzzleSheet`, following ADR 0001) bypasses animation and always renders frame 0.
- **Crisp pixel scaling**: Configure `ImageShader` and all `Paint` / `Image` widgets for area textures, objects, windows, and the reveal sword with nearest-neighbor filtering (`FilterQuality.none`) so pixel art scales without anti-aliasing.
- **Area texture picker**: Update the area creation/edit dialog to display the 59 swatches inside a bounded scrollable grid so the dialog remains usable on both desktop and narrow layouts.

### Object Types, Variants & Multi-Cell Metadata

- **Object type catalog**: Replace the 8 SVG `ObjectType` values with the 21 Minecraft object types, each declaring its German noun, grammatical gender, occupiability, border-object flag, whether it supports rotation, and its list of `ObjectVariant` definitions (with the first variant as default). Remove the `hasConnectedTextures` flag and delete the entire connected-texture subsystem and its tests. Remove `door` (`Tür`).
- **Object variant model**: Introduce an `ObjectVariant` representation scoped to an `ObjectType`, holding:
  - A stable serialized identifier (matching the variant's asset base name, or an explicit enum/value ID),
  - Its local cell footprint (defaulting to single-cell `[(0, 0)]`, or 2×1 horizontal `[(0, 0), (1, 0)]` for large wooden chest and large Christmas chest),
  - Whether it is rotatable (true only for `bed`; false for single-cell variants and fixed-horizontal large chests),
  - Asset resolution: single-cell variants resolve to their single PNG; large chests resolve part 0 → `*_left.png` and part 1 → `*_right.png`; beds resolve `(partIndex, orientation)` directly to the 8 dedicated `red_bed_{head,foot}_{north,south,east,west}.png` PNGs without widget rotation.
- **Per-cell storage (respecting ADR 0002)**: Extend `Cell` with an optional `objectVariant` field alongside `objectType`, `objectOrientation`, and `objectPartIndex`. Multi-cell footprint resolution (`objectFootprintPositions` / `objectInstancePositions`) takes both `objectType` and `objectVariant` so 2×1 large chests resolve their partner cells through the exact same shared footprint lookup as beds.
- **Single-variant default**: For object types with only one variant, `objectVariant` may default to that sole variant (omitted or normalized on serialization). For types with multiple variants, each placed cell stores its chosen variant; all parts of a multi-cell object share the same variant.

### Border Objects (Windows)

- **Respecting ADR 0003**: Keep border objects stored as puzzle-level canonical edges (`Map<BorderEdge, ObjectType>`), now with `ObjectType.window` as the sole border object type.
- **Proportional rendering without rotation**: Render horizontal border edges with the 16×2 horizontal window PNG sized to `cellSize × (cellSize / 8)` centered on the horizontal wall line, and vertical border edges with the 2×16 vertical window PNG sized to `(cellSize / 8) × cellSize` centered on the vertical wall line. Remove the 90° `RotatedBox` previously used for SVG windows.
- **Palette & Selection Preview icon**: Render the horizontal window PNG centered inside a square box (with nearest-neighbor scaling) for the editor palette and Selection Preview.

### Editor Interaction

- **Inline variant picker**: The editor object palette lists one tile per `ObjectType`. When the user selects an `ObjectType` that has more than one variant, a compact grid of nearest-neighbor variant thumbnails expands directly underneath that tile in the sidebar / bottom sheet. Tapping any thumbnail updates the active variant immediately without deselecting the object type. The controller remembers the active variant per selection (defaulting to the first variant).
- **Selection Preview & rotation**: The Selection Preview renders the currently selected `ObjectType` + active `ObjectVariant` (including composed 2×1 preview for large chests and orientation-aware preview for beds). Rotation buttons and `R` / `Shift+R` shortcuts are enabled only when the active object/variant is rotatable (i.e. `bed`, not large chests or rails).
- **In-place variant swapping**: In editor edit calculation (`computeWouldBeEdit`), clicking a cell that already holds the same `ObjectType` with a *different* single-cell variant replaces the cell's variant in-place (and shows the new variant in the Cursor preview). Clicking a cell that already holds the exact same `ObjectType` and `ObjectVariant` (and same orientation/part for multi-cell) remains a no-op with no Cursor preview. Replacing between a 1×1 single chest and a 2×1 large chest follows the standard placement/footprint rules (multi-cell placement requires all footprint cells in the same area to be valid targets).

### Murder Reveal & Asset Cleanup

- **Iron sword reveal**: Move the iron sword PNG into the reveal asset directory alongside the blood splash SVG and delete the old knife SVG. Update the reveal weapon widget to render the PNG with nearest-neighbor scaling to cell size, preserving the existing swing animation pivoted around the bottom-left handle pommel. Keep the blood splash SVG and all avatar assets unchanged.
- **SVG cleanup**: Delete all replaced SVG files from the area textures, objects (including bed/carpet/table subdirectories), and reveal directories, and update asset declarations in `pubspec.yaml` as needed. Do not modify or run the texture-generation scripts in `tool/`.

### Persistence & Print Preloading

- **Schema version 4**: Bump `PuzzleJsonCodec` from schema version 3 to schema version 4. Reject schema version 3 (and any unknown texture/object/variant IDs) cleanly with a `FormatException`—no legacy migration. Serialize `objectVariant` as an optional string field on each cell when present (omitted when null/default).
- **Print preloading (respecting ADR 0001)**: Update the print pipeline's asset preloading step to precache PNG object/texture/window images instead of SVGs (while continuing to precache avatar SVGs) before calling `rasterizeWidget`, ensuring printed sheets never contain blank cells.

## Testing Decisions

### What Makes a Good Test

- Test **external behavior** through public domain, controller, codec, and widget interfaces—never assert internal helper calls, private field layouts, or implementation details.
- Follow the repository's testing conventions: one top-level `group` per unit under test, non-technical `given` / `when` scenario names, Arrange–Act–Assert, hand-written fakes/stubs (no mocking libraries), and no arbitrary waits.

### Seams & Modules to Test

1. **Editor (`PuzzleEditorScreen` & `PuzzleEditorController`)**:
   - Selecting an object type with variants expands the inline variant picker; switching variants updates Selection Preview and Cursor preview and places distinct variants on different cells of the same map.
   - Clicking an existing cell with a different variant of the same object type swaps its variant in-place; clicking with the same variant is a no-op with no Cursor preview.
   - Placing and erasing a 2×1 large chest (wooden and Christmas) acts as a single multi-cell object within one area without rotation controls; beds continue to rotate across all 4 orientations.
   - Placing and erasing horizontal/vertical windows on area borders works as before.
   - Creating/editing an area presents the scrollable 59-texture picker and applies the chosen texture.
   - *Prior art*: existing `puzzle_editor_screen_test`, `puzzle_editor_controller_test`, and `editor_preview_badge_test`.
2. **Map & Print Rendering (`MapView`, `PuzzleSheet`, and area texture image loading)**:
   - Loading PNG area textures decodes static 16×16 images as 1 frame and vertical spritesheets into the expected frame counts (32 for water variants, 20 for lava, 3 for magma).
   - Animated textures advance frames in lockstep at `0.1s` (water/lava) and `0.4s` (magma) in a forward loop on `MapView`, while `PuzzleSheet` renders frame 0 without advancing.
   - Objects (including variants, 8-asset beds, and 2×1 large chests) and proportional `16×2` / `2×16` border windows render with nearest-neighbor filtering and no rotation on windows or beds.
   - *Prior art*: existing `load_area_texture_images_test`, `map_view_test`, `puzzle_sheet_test`, and `rasterize_widget_test`.
3. **Domain & Clues (`MapFacts`, footprint/instance resolution, and clue formatting)**:
   - Occupiable (`Spinnennetz`, `Blume`, `Fackel`, `Schiene`, `Bett`) vs. non-occupiable rules enforce valid `On` (`auf`) and `Beside` (`neben`) conditions.
   - Clue evaluation treats all variants of an object type identically, and treats a 2×1 large chest as one multi-cell object for `Beside` and `Direction` conditions (e.g., not beside itself).
   - Clue text formatting produces grammatically accurate German phrases for all 21 object types and their genders.
   - *Prior art*: existing `map_facts_test`, `object_footprint_positions_test`, `object_instance_positions_test`, `format_clue_test`, and `clue_text_test`.
4. **Persistence (`PuzzleJsonCodec`)**:
   - Schema version 4 round-trips new area textures, all new object types, per-cell object variants, multi-cell metadata for beds and large chests, and border windows.
   - Schema version 3 payloads and unknown texture/object/variant IDs fail decoding with `FormatException`.
   - *Prior art*: existing `puzzle_json_codec_test`.
5. **Play / Murder Reveal (`PlayScreen` / reveal board)**:
   - Murder reveal renders the scaled nearest-neighbor iron sword PNG inside the swing animation while keeping blood splash and avatars intact.
   - *Prior art*: existing `play_screen_test` and `knife_swing_test`.
6. **Visual Verification**:
   - Run `flutter-visual-check` and inspect screenshots to confirm pixel-art crispness, animated texture rendering, window thickness over area borders, inline variant picker layout, 59-texture picker scrollability, and iron sword scaling/pivot during reveal.

## Out of Scope

- Replacing the blood splash SVG (`blood_splash.svg`) with a pixel-art blood texture.
- Replacing person/character avatars (even though person texture assets/scripts exist in the repo).
- Modifying, refactoring, or running the asset-generation scripts in `tool/` (all PNG assets are already generated).
- Migrating existing schema version 3 saved puzzles or exported JSON files.
- Adding `Tür` (door) back as a border object or generating `nether_quartz_ore.png`.

## Further Notes

- `GLOSSARY.md` has already been updated to remove **Connected textures**, introduce **Object variant (Objekt-Variante)**, and refresh object examples to match the new domain vocabulary.
- Existing ADRs 0001 (print by rasterizing widgets), 0002 (multi-cell objects as per-cell metadata), and 0003 (border objects as puzzle-level edges) all remain valid and apply directly to the new pixel-art assets, large chests, and windows without needing superseding ADRs.
- All existing PNG assets in the repository are the source of truth for available textures and variants (59 area textures, 17 ores, 6 rails, 8 bed parts, 2 windows, 7 chest textures, etc.).
