import 'grammatical_gender.dart';

/// A kind of object that takes exactly one cell on the map.
enum ObjectType {
  /// A chair (occupiable).
  chair(germanNoun: 'Stuhl', gender: .masculine, isOccupiable: true),

  /// A carpet (occupiable).
  carpet(germanNoun: 'Teppich', gender: .masculine, isOccupiable: true),

  /// A table (non-occupiable).
  table(germanNoun: 'Tisch', gender: .masculine, isOccupiable: false),

  /// A plant (non-occupiable).
  plant(germanNoun: 'Pflanze', gender: .feminine, isOccupiable: false),

  /// A shelf (non-occupiable).
  shelf(germanNoun: 'Regal', gender: .neuter, isOccupiable: false);

  const ObjectType({
    required this.germanNoun,
    required this.gender,
    required this.isOccupiable,
  });

  /// The German noun shown in the app, e.g. "Stuhl".
  final String germanNoun;

  /// The grammatical gender of [germanNoun].
  final GrammaticalGender gender;

  /// Whether a character may stand on a cell holding this object.
  final bool isOccupiable;
}
