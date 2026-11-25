import '../domain/index.dart';

/// The name, texture and gender chosen for a new area definition.
final class NewAreaDefinitionSettings {
  /// Creates the settings.
  const NewAreaDefinitionSettings({
    required this.name,
    required this.texture,
    required this.gender,
  });

  /// The name shown on the map, e.g. "Schlafzimmer".
  final String name;

  /// The texture that fills the cells.
  final AreaTexture texture;

  /// The grammatical gender of the name.
  final GrammaticalGender gender;
}
