# Tool Scripts

Run from the repository root.

## `crawl_names.dart`

Fetches first-name pages of beliebte-vornamen.de for every initial and gender, and writes one name file per page into the assets.

```sh
dart run tool/crawl_names.dart
```

Requests are delayed by 1 second. Parsing lives in `parse_first_names.dart` (not runnable itself).

## `generate_connected_textures.dart`

Generates all connected-texture variants of one object type with connected textures. Re-running is idempotent.

```sh
dart run tool/generate_connected_textures.dart <objectType>
```

Each object type's design lives in its `_TextureProfile` constant in the script.
