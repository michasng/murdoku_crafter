import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class ClueText extends StatelessWidget {
  const ClueText({
    super.key,
    required this.clue,
    required this.owner,
    required this.persons,
    this.style,
    this.textAlign,
  });

  final Clue clue;

  final Person owner;

  final List<Person> persons;

  final TextStyle? style;

  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final segment in formatClue(clue, owner: owner, persons: persons))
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
