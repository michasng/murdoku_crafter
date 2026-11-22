/// The kinds of clue offered in the clue dialog.
enum ClueKind {
  /// Beside an object.
  beside(germanLabel: 'Neben', canToggleOnlyPerson: true),

  /// On an occupiable object.
  on(germanLabel: 'Auf', canToggleOnlyPerson: true),

  /// In a direction of another character.
  direction(germanLabel: 'Richtung', canToggleOnlyPerson: true),

  /// In a row.
  inRow(germanLabel: 'Zeile', canToggleOnlyPerson: false),

  /// In a column.
  inColumn(germanLabel: 'Spalte', canToggleOnlyPerson: false),

  /// Alone in the area.
  alone(germanLabel: 'Allein', canToggleOnlyPerson: false),

  /// Alone in the area with another character.
  aloneWith(germanLabel: 'Allein mit', canToggleOnlyPerson: false);

  const ClueKind({
    required this.germanLabel,
    required this.canToggleOnlyPerson,
  });

  /// The label shown in the dialog.
  final String germanLabel;

  /// Whether "Einzige Person" is optional; otherwise it always applies.
  final bool canToggleOnlyPerson;
}
