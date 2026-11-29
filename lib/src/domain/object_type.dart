import 'grammatical_gender.dart';

/// A kind of object that takes exactly one cell on the map.
enum ObjectType {
  /// A chair (occupiable).
  chair(
    germanNoun: 'Stuhl',
    gender: .masculine,
    isOccupiable: true,
    hasConnectedTextures: false,
  ),

  /// A carpet (occupiable, with connected textures).
  carpet(
    germanNoun: 'Teppich',
    gender: .masculine,
    isOccupiable: true,
    hasConnectedTextures: true,
  ),

  /// A table (non-occupiable, with connected textures).
  table(
    germanNoun: 'Tisch',
    gender: .masculine,
    isOccupiable: false,
    hasConnectedTextures: true,
  ),

  /// A plant (non-occupiable).
  plant(
    germanNoun: 'Pflanze',
    gender: .feminine,
    isOccupiable: false,
    hasConnectedTextures: false,
  ),

  /// A shelf (non-occupiable).
  shelf(
    germanNoun: 'Regal',
    gender: .neuter,
    isOccupiable: false,
    hasConnectedTextures: false,
  );

  const ObjectType({
    required this.germanNoun,
    required this.gender,
    required this.isOccupiable,
    required this.hasConnectedTextures,
  });

  /// The German noun shown in the app, e.g. "Stuhl".
  final String germanNoun;

  /// The grammatical gender of [germanNoun].
  final GrammaticalGender gender;

  /// Whether a character may stand on a cell holding this object.
  final bool isOccupiable;

  /// Whether neighboring cells holding this object type are drawn as one
  /// continuous surface.
  final bool hasConnectedTextures;
}
