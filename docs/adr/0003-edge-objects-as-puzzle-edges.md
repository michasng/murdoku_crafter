# 3. Represent edge objects as puzzle-level edges

## Context

Edge objects (windows and doors) sit on area edges—either inner ones shared by two cells or outer ones along the edge of the grid—rather than inside a cell. Unlike multi-cell objects (ADR 0002), an edge object does not occupy a cell and can coexist with a cell object or person on either side.

## Decision

- Store edge objects in a separate puzzle-level edge collection rather than as four per-side slots on `Cell`.
- Identify each edge canonically by its orientation and 0-based coordinates:
  - Horizontal edges use `columnIndex` (`0 .. columnCount - 1`) and `nextRowIndex` (`0 .. rowCount`, where `0` is the northern outer edge and `rowCount` is the southern outer edge).
  - Vertical edges use `nextColumnIndex` (`0 .. columnCount`, where `0` is the western outer edge and `columnCount` is the eastern outer edge) and `rowIndex` (`0 .. rowCount - 1`).
- Keep `schemaVersion: 3` when introducing edge objects: serialize them in an optional top-level `borderObjects` array (renamed to `edgeObjects` in schema v6; omitted when empty), reject invalid, duplicate, or non-area-edge entries with `FormatException` on decode, and ignore unknown extra fields.

## Consequences

- Every inner and outer area edge has exactly one canonical representation, avoiding duplicated state and inconsistent halves across neighboring cells.
- Area edits in the editor block removing any area edge that holds an edge object rather than implicitly deleting the edge object.
- Existing `schemaVersion: 3` puzzles without edge objects loaded without migration at introduction.
