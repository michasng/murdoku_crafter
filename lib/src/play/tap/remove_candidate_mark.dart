part of 'play_tap_effect.dart';

final class RemoveCandidateMark extends PlayTapEffect {
  const RemoveCandidateMark(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is RemoveCandidateMark && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
