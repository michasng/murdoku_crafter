# 3. Represent border objects as puzzle-level edges

## Context

Border objects (windows and doors) sit on area borders—either inner walls shared by two cells or outer walls along the map edge—rather than inside a cell. Unlike multi-cell objects (ADR 0002), a border object does not occupy a cell and can coexist with a cell object or person on either side.

## Decision

- Store border objects in a separate puzzle-level edge collection rather than as four per-side slots on `Cell`.
- Identify each edge canonically by its orientation and 0-based coordinates:
  - Horizontal edges use `columnIndex` (`0 .. columnCount - 1`) and `nextRowIndex` (`0 .. rowCount`, where `0` is the northern outer edge and `rowCount` is the southern outer edge).
  - Vertical edges use `nextColumnIndex` (`0 .. columnCount`, where `0` is the western outer edge and `columnCount` is the eastern outer edge) and `rowIndex` (`0 .. rowCount - 1`).
- Keep `schemaVersion: 3`: serialize border objects in an optional top-level `borderObjects` array (omitted when empty), reject invalid, duplicate, or non-wall entries with `FormatException` on decode, and ignore unknown extra fields.

## Consequences

- Every inner and outer wall has exactly one canonical representation, avoiding duplicated state and inconsistent halves across neighboring cells.
- Area edits in the editor block removing any wall that holds a border object rather than implicitly deleting the border object.
- Existing `schemaVersion: 3` puzzles without `borderObjects` load without migration.
