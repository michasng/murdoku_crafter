part of 'play_tap_effect.dart';

final class RemovePlacement extends PlayTapEffect {
  const RemovePlacement(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is RemovePlacement && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
