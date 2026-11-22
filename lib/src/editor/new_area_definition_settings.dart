import '../domain/index.dart';

/// The name and texture chosen for a new area definition.
final class NewAreaDefinitionSettings {
  /// Creates the settings.
  const NewAreaDefinitionSettings({required this.name, required this.texture});

  /// The name shown on the map, e.g. "Schlafzimmer".
  final String name;

  /// The texture that fills the cells.
  final AreaTexture texture;
}
