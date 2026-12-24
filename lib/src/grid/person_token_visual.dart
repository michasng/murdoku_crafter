part of 'cursor_preview_visual.dart';

final class PersonTokenVisual extends CursorPreviewVisual {
  const PersonTokenVisual(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is PersonTokenVisual && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
