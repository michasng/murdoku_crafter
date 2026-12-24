# 2. Represent multi-cell objects as per-cell metadata

## Context

Multi-cell objects (starting with beds) span multiple adjacent cells within one area. The editor and clues treat the parts as one object, whereas serialization and per-cell grid rendering naturally operate cell by cell.

## Decision

- Store optional placement metadata (`orientation` and 0-based `partIndex`) directly on each `Cell` alongside `objectType`, rather than adding a separate puzzle-level list of object instances with IDs.
- Resolve an instance's cells from any part cell using `(objectType, orientation, partIndex)` and the object type's local footprint. Because `partIndex` locates the cell within its footprint, adjacent instances of the same type remain unambiguous without an instance ID.
- Keep `schemaVersion: 3`: metadata fields are optional in cell JSON, unknown extra fields are ignored on decode, and incomplete multi-cell objects remain loadable while the editor prevents creating them.

## Consequences

- Existing cell-indexed structures (`Puzzle.cells`, grid rendering, JSON codec) stay flat and backwards-compatible with existing v3 puzzles.
- Whole-object behavior (editor edits, cursor previews, `Beside` and `Direction` clue evaluation) derives partner cells through a shared footprint lookup rather than iterating a separate entity list.
- Because completeness is enforced by the editor rather than the JSON schema, consumers must tolerate missing partner cells in hand-edited or broken files.
