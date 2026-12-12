# 03: Animated liquid and magma area textures

**What to build:** Bring the 5 vertical spritesheet area textures (normal water, swamp water, tropical water, lava, and magma) to life so they animate in a smooth forward loop in lockstep across the map and inside the area texture picker, while printed puzzle sheets remain deterministically frozen on frame 0.

**Blocked by:** 02: Pixel-art area textures and scrollable texture picker (schema v4)

**Status:** resolved

- [x] Vertical spritesheets are sliced into square 16×16 frames on load (32 frames for each of the three water variants, 20 frames for lava, 3 frames for magma), while 16×16 static textures load as a single frame.
- [x] Water variants and lava advance one frame every 0.1 seconds in a forward loop (`0 → 1 → … → N-1 → 0`), and magma advances one frame every 0.4 seconds in a forward loop.
- [x] All cells on the map using the same animated texture advance in lockstep (shared phase).
- [x] Animated textures also animate in the area texture picker swatches.
- [x] Printed puzzle sheets always render frame 0 of animated textures without running animations (ADR 0001).
- [x] Texture loader, map view, and print sheet tests verify frame counts, lockstep advancement, and static print rendering; `flutter analyze --fatal-infos` and `flutter test` are green; animation is verified visually with `flutter-visual-check`.

## Comments

Resolved on `ticket/03`. `loadAreaTextureImages` now returns all frames per texture; `AnimatedAreaTextureScope` (single ticker, shared phase) feeds the current frame into `AreaTextureScope`, so map and picker swatches animate in lockstep. Printing takes frame 0 only. Verified visually (`.scratch/screenshots/t03-anim-*.png`).
