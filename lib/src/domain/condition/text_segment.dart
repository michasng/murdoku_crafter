/// A piece of clue text that is either plain or bold.
final class TextSegment {
  /// Creates a plain segment.
  const TextSegment.plain(this.text) : isBold = false;

  /// Creates a bold segment.
  const TextSegment.bold(this.text) : isBold = true;

  /// The text.
  final String text;

  /// Whether the text is emphasized.
  final bool isBold;

  @override
  bool operator ==(Object other) =>
      other is TextSegment && other.text == text && other.isBold == isBold;

  @override
  int get hashCode => Object.hash(text, isBold);

  @override
  String toString() => isBold ? '**$text**' : text;
}
