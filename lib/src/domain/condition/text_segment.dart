final class TextSegment {
  const TextSegment.plain(this.text) : isBold = false;

  const TextSegment.bold(this.text) : isBold = true;

  final String text;

  final bool isBold;

  @override
  bool operator ==(Object other) =>
      other is TextSegment && other.text == text && other.isBold == isBold;

  @override
  int get hashCode => Object.hash(text, isBold);

  @override
  String toString() => isBold ? '**$text**' : text;
}
