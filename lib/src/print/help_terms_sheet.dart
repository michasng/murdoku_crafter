import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/person_grid.dart';
import '../theme/index.dart';
import 'help_grid.dart';
import 'help_grid_view.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';

class HelpTermsSheet extends StatelessWidget {
  const HelpTermsSheet({
    super.key,
    this.horizontalMargins = PrintHorizontalMargins.defaultMargins,
  });

  final PrintHorizontalMargins horizontalMargins;

  @override
  Widget build(BuildContext context) {
    const sectionSpacingPoints = 12.0;
    const rowSpacingPoints = 8.0;
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    return SizedBox(
      width: PuzzleSheet.widthPoints,
      height: PuzzleSheet.heightPoints,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Padding(
          padding: horizontalMargins.toEdgeInsets(),
          child: Column(
            spacing: sectionSpacingPoints,
            children: [
              Text(
                'Begriffe',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: pixelFontFamily,
                  fontSize: 38,
                  fontWeight: FontWeight.normal,
                  height: pixelFontLineHeight,
                  color: textColor,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: rowSpacingPoints,
                        children: [
                          for (final row in _helpTermRows)
                            _HelpTermRow(entries: row),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _HelpTerm = ({String title, String? definition, HelpGrid? grid});

typedef _HelpTermEntry = ({_HelpTerm term, int flex});

final List<List<_HelpTermEntry>> _helpTermRows = [
  [
    (
      flex: 1,
      term: (
        title: 'allein',
        definition: 'Niemand sonst war im Bereich (auch nicht das Opfer).',
        grid: HelpGrid.parse(
          areas: const ['000', '001', '011'],
          markers: const ['xxx', 'xa ', 'x  '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'allein mit',
        definition: 'Nur die genannten Personen waren im Bereich.',
        grid: HelpGrid.parse(
          areas: const ['000', '001', '011'],
          markers: const ['xxx', 'xa ', 'b  '],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'neben',
        definition:
            'Direkt darüber, darunter, links oder rechts davon **und** im '
            'selben Bereich.',
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['xvx', 'vOx', 'xxx'],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'vor einem Fenster',
        definition: 'Beide an ein Fenster angrenzenden Felder sind »davor«.',
        grid: HelpGrid.parse(
          areas: const ['110', '110', '110'],
          markers: const ['   ', ' vv', '   '],
          windows: const [CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1)],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'westlich von (a)',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['oo ', 'ooa', 'oo '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'südöstlich von (a)',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['a  ', ' oo', ' oo'],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'zweite Zeile',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['0011', '0011', '0111', '0111'],
          markers: const ['    ', 'oooo', '    ', '    '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'erste Spalte',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['0011', '0011', '0111', '0111'],
          markers: const ['o   ', 'o   ', 'o   ', 'o   '],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'Rand',
        definition: 'Jedes Feld an der Umrandung eines Bereichs.',
        grid: HelpGrid.parse(
          areas: const ['0001', '0001', '0001'],
          markers: const ['oooo', 'o oo', 'oooo'],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'Ecke',
        definition: 'Wo zwei Ränder eines Bereichs aufeinandertreffen.',
        grid: HelpGrid.parse(
          areas: const ['000', '000', '.0.'],
          markers: const ['o o', 'o o', ' o '],
        ),
      ),
    ),
  ],
  [
    (
      flex: 3,
      term: (
        title: 'die einzige Person auf einer Schiene',
        definition:
            'Niemand sonst stand auf einer Schiene, auch nicht das Opfer. '
            '*Dasselbe gilt für alle anderen Bedingungen.*',
        grid: null,
      ),
    ),
    (
      flex: 2,
      term: (
        title: 'Bereich',
        definition: 'Jede benannte Region mit dicker Umrandung.',
        grid: null,
      ),
    ),
  ],
];

class _HelpTermRow extends StatelessWidget {
  const _HelpTermRow({required this.entries});

  final List<_HelpTermEntry> entries;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.0,
      children: [
        for (final entry in entries)
          Expanded(
            flex: entry.flex,
            child: _HelpTermCard(term: entry.term),
          ),
      ],
    ),
  );
}

class _HelpTermCard extends StatelessWidget {
  const _HelpTermCard({required this.term});

  final _HelpTerm term;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final bodyStyle = theme.textTheme.bodySmall?.copyWith(
      color: textColor,
      fontSize: 11.5,
      height: 1.25,
    );
    final definition = term.definition;
    final grid = term.grid;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(cardCornerRadiusPoints),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 6.0,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4.0,
              children: [
                Text(
                  term.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: pixelFontFamily,
                    fontSize: 20.0,
                    fontWeight: FontWeight.normal,
                    height: pixelFontLineHeight,
                    color: textColor,
                  ),
                ),
                if (definition != null)
                  Text.rich(
                    _parseFormattedSpan(definition, bodyStyle),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
            if (grid != null) HelpGridView(grid: grid),
          ],
        ),
      ),
    );
  }
}

final _formattedTokenPattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');

TextSpan _parseFormattedSpan(String text, TextStyle? baseStyle) {
  final children = <TextSpan>[];
  var cursor = 0;
  for (final match in _formattedTokenPattern.allMatches(text)) {
    if (match.start > cursor) {
      children.add(TextSpan(text: text.substring(cursor, match.start)));
    }
    final boldText = match.group(1);
    final italicText = match.group(2);
    if (boldText != null) {
      children.add(
        TextSpan(
          text: boldText,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    } else if (italicText != null) {
      children.add(
        TextSpan(
          text: italicText,
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }
    cursor = match.end;
  }
  if (cursor < text.length) {
    children.add(TextSpan(text: text.substring(cursor)));
  }
  return TextSpan(style: baseStyle, children: children);
}
