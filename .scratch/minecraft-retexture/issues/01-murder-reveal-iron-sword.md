# 01: Murder reveal iron sword

**What to build:** Replace the old SVG knife in the murder reveal with the pre-generated pixel-art iron sword so that, when a player submits a correct solution and triggers the reveal, the murderer swings a crisp, nearest-neighbor-scaled iron sword pivoted around its bottom-left handle toward the victim while keeping the existing blood splash and avatars intact.

**Blocked by:** None (can start immediately)

**Status:** resolved

- [x] The iron sword PNG is moved into the reveal asset directory alongside the blood splash asset, and the old knife SVG is deleted.
- [x] The murder reveal renders the iron sword scaled up cleanly to cell size with nearest-neighbor filtering (no anti-aliasing).
- [x] The swing animation pivots around the sword's bottom-left handle pommel and plays smoothly during the reveal.
- [x] The blood splash SVG and all person avatars remain unchanged and functional.
- [x] Reveal/play tests pass, `flutter analyze --fatal-infos` and `flutter test` are green, and the reveal appearance is verified visually with `flutter-visual-check`.

## Comments

- Replaced the knife SVG with `assets/reveal/iron_sword.png` (`IronSwordPicture`, `FilterQuality.none`, `BoxFit.fill`). `IronSwordSwingPicture` pivots on the image's bottom-left corner and rotates the diagonal sword upright first, so the existing swing turns are unchanged. Verified visually via a throwaway golden render (the full app reveal needs a solved puzzle).
