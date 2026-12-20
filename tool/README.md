# Tool Scripts

Run from the repository root.

## `crawl_names.dart`

Fetches first-name pages of beliebte-vornamen.de for every initial and gender, and writes one name file per page into the assets.

```sh
dart run tool/crawl_names.dart
```

Requests are delayed by 1 second. Parsing lives in `parse_first_names.dart` (not runnable itself).

## `generate_textures.sh`

Generates all chest source, object, and person textures in one run.

```sh
./tool/generate_textures.sh
```

## `generate_person_textures.dart`

Composes 2D front-view person textures into `assets/persons/` from Minecraft skins in `asset_sources/persons/`, automatically detecting wide vs. slim arm models.

```sh
dart run tool/generate_person_textures.dart
```

Texture composition logic lives in `build_person_texture.dart`.

## `generate_chest_textures.dart`

Rotates a chest sprite sheet in `asset_sources/objects/` by 180° and extracts its 16x16 top and front source textures into `asset_sources/objects/`.

```sh
dart run tool/generate_chest_textures.dart --sheet=<file> --size=<single|large> [--side=<left|right>] --out-top=<file> --out-front=<file>
```

`--side` is required for `--size=large` and disallowed for `--size=single`. Extraction logic and argument parsing live in `extract_chest_textures.dart` and `parse_chest_texture_arguments.dart`.

## `generate_object_texture.dart`

Constructs a 64x64 2.5D object texture in `assets/objects/` from source textures (at most 16x16) in `asset_sources/objects/`.

```sh
dart run tool/generate_object_texture.dart --top=<file> [--front=<file>] [--scale=<int>] [--rotations=<int>] [--outline=<inside|outside>] [--skip-top-outline] [--skip-right-outline] [--skip-bottom-outline] [--skip-left-outline] [--valign=<top|center|bottom>] [--halign=<left|center|right>] --out=<file>
```

Defaults: `--front` is omitted (top-only, no front/shadow), `--scale=3`, `--rotations=0`, `--outline=inside` (all 4 sides outlined unless skipped), `--valign=center`, `--halign=center`. Texture logic and argument parsing live in `build_object_texture.dart` and `parse_object_texture_arguments.dart`.

## Subsetting Fonts

Subset the bundled `Nunito-*.ttf` fonts in `assets/fonts/` to ASCII printable (`U+0020-007E`), Latin-1 Supplement (`U+00A0-00FF`), general punctuation (`U+2010-2026`), and the Euro sign (`U+20AC`). Verify that every character used in application strings and name lists is covered before overwriting the font files.

```sh
pyftsubset assets/fonts/Nunito-Regular.ttf \
  --output-file=assets/fonts/Nunito-Regular.ttf \
  --unicodes="U+0020-007E,U+00A0-00FF,U+2010-2026,U+20AC"
```

Repeat for `Medium`, `Bold`, `ExtraBold`, and `Black` (or use the npm `subset-font` package with `targetFormat: 'truetype'` and the same Unicode ranges).
