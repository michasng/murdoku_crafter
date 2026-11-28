import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// The text of [clue] with its key terms in bold.
class ClueText extends StatelessWidget {
  /// Creates the text of [clue] about [owner], naming referenced characters
  /// from [characters].
  const ClueText({
    super.key,
    required this.clue,
    required this.owner,
    required this.characters,
    this.style,
    this.textAlign,
  });

  /// The clue shown.
  final Clue clue;

  /// The person the clue is about.
  final Character owner;

  /// All characters of the puzzle.
  final List<Character> characters;

  /// The text style of the plain parts.
  final TextStyle? style;

  /// How the text is aligned horizontally.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final segment in formatClue(
          clue,
          owner: owner,
          characters: characters,
        ))
          TextSpan(
            text: segment.text,
            style: segment.isBold
                ? const TextStyle(fontWeight: FontWeight.bold)
                : null,
          ),
      ],
    ),
    style: style,
    textAlign: textAlign,
  );
}
