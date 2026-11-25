import '../domain/index.dart';

/// The kinds of clue offered in the clue dialog.
enum ClueKind {
  /// Beside an object.
  beside(germanLabel: 'Neben', canBeUnique: true, canBeNegated: true),

  /// On an occupiable object.
  on(germanLabel: 'Auf', canBeUnique: true, canBeNegated: true),

  /// In a direction of another character.
  direction(germanLabel: 'Richtung', canBeUnique: true, canBeNegated: false),

  /// In a row.
  inRow(germanLabel: 'Spalte / Zeile', canBeUnique: false, canBeNegated: true),

  /// In a column.
  inColumn(
    germanLabel: 'Spalte / Zeile',
    canBeUnique: false,
    canBeNegated: true,
  ),

  /// At a wall.
  atWall(germanLabel: 'An einer Wand', canBeUnique: true, canBeNegated: true),

  /// In a corner.
  inCorner(germanLabel: 'In einer Ecke', canBeUnique: true, canBeNegated: true),

  /// In a row with objects.
  rowWith(
    germanLabel: 'Spalte / Zeile mit',
    canBeUnique: true,
    canBeNegated: true,
  ),

  /// In a column with objects.
  columnWith(
    germanLabel: 'Spalte / Zeile mit',
    canBeUnique: true,
    canBeNegated: true,
  ),

  /// In one of several areas.
  inArea(germanLabel: 'In', canBeUnique: true, canBeNegated: true),

  /// Alone in the area.
  alone(
    germanLabel: 'Allein',
    canBeUnique: true,
    canBeNegated: true,
    canBeUniqueAndNegated: false,
  ),

  /// Alone in the area with another character.
  aloneWith(germanLabel: 'Allein mit', canBeUnique: false, canBeNegated: true),

  /// In an area containing objects.
  withObjects(germanLabel: 'Mit Objekt', canBeUnique: true, canBeNegated: true);

  const ClueKind({
    required this.germanLabel,
    required this.canBeUnique,
    required this.canBeNegated,
    this.canBeUniqueAndNegated = true,
  });

  /// The label shown in the dialog.
  final String germanLabel;

  /// Whether the condition can be marked "Einzige Person".
  final bool canBeUnique;

  /// Whether the condition can be negated.
  final bool canBeNegated;

  /// Whether the condition can be unique and negated at once.
  final bool canBeUniqueAndNegated;

  /// The kind that merges with this one in the form, if any.
  ClueKind? get orientationCounterpart => switch (this) {
    inRow => inColumn,
    inColumn => inRow,
    rowWith => columnWith,
    columnWith => rowWith,
    _ => null,
  };

  /// The kind of [condition]; `null` for conditions the dialog cannot edit.
  static ClueKind? of(Condition condition) => switch (condition) {
    BesideCondition() => beside,
    OnCondition() => on,
    DirectionCondition() => direction,
    InRowCondition() => inRow,
    InColumnCondition() => inColumn,
    AtWallCondition() => atWall,
    InCornerCondition() => inCorner,
    RowWithCondition() => rowWith,
    ColumnWithCondition() => columnWith,
    InAreaCondition() => inArea,
    AloneWithCountCondition() => alone,
    AloneWithCondition() => aloneWith,
    WithObjectsCondition() => withObjects,
    _ => null,
  };
}
