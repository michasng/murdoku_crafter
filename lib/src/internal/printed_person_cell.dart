import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../theme/index.dart';
import 'clue_text.dart';

class PrintedPersonCell extends StatelessWidget {
  const PrintedPersonCell({
    super.key,
    required this.person,
    required this.persons,
  });

  final Person person;

  final List<Person> persons;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2.0,
        children: [
          SkinPicture(skin: person.skin, sizePixels: 48.0),
          Text(
            formatPersonName(person),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: pixelFontFamily,
              fontSize: 20.0,
              fontWeight: FontWeight.normal,
              height: pixelFontLineHeight,
              color: color,
            ),
          ),
          ClueText(
            clue: person.clue,
            owner: person,
            persons: persons,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
