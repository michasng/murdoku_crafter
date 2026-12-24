part of 'play_tap_effect.dart';

final class RemovePlacement extends PlayTapEffect {
  const RemovePlacement(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is RemovePlacement && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
