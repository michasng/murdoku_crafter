import '../domain/index.dart';

final class AreaDefinitionSettings {
  const AreaDefinitionSettings({
    required this.name,
    required this.texture,
    required this.gender,
  });

  final String name;

  final AreaTexture texture;

  final GrammaticalGender gender;
}
