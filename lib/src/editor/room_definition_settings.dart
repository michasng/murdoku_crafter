import '../domain/index.dart';

final class RoomDefinitionSettings {
  const RoomDefinitionSettings({
    required this.name,
    required this.texture,
    required this.gender,
  });

  final String name;

  final RoomTexture texture;

  final GrammaticalGender gender;
}
