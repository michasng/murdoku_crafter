part of 'play_tap_effect.dart';

final class AddCandidateMark extends PlayTapEffect {
  const AddCandidateMark(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is AddCandidateMark && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
