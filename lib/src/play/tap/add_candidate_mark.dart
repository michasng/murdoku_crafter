part of 'play_tap_effect.dart';

final class AddCandidateMark extends PlayTapEffect {
  const AddCandidateMark(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is AddCandidateMark && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
