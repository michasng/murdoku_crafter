part of 'play_tap_effect.dart';

final class RemoveCandidateMark extends PlayTapEffect {
  const RemoveCandidateMark(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is RemoveCandidateMark && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
