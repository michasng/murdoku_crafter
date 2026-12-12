import '../domain/index.dart';

/// The name, texture and gender chosen for a new room definition.
final class NewRoomDefinitionSettings {
  /// Creates the settings.
  const NewRoomDefinitionSettings({
    required this.name,
    required this.texture,
    required this.gender,
  });

  /// The name shown on the map, e.g. "Schlafzimmer".
  final String name;

  /// The texture that fills the cells.
  final RoomTexture texture;

  /// The grammatical gender of the name.
  final GrammaticalGender gender;
}
