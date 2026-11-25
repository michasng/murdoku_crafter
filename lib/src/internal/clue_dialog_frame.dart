import 'package:material_ui/material_ui.dart';

const _paddingPixels = 24.0;
const _spacingPixels = 16.0;
const _actionSpacingPixels = 8.0;

/// A title, a [body] filling the space and a row of
/// [actions], laid out like the content of a dialog.
class ClueDialogFrame extends StatelessWidget {
  /// Creates the frame.
  const ClueDialogFrame({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
  });

  /// The headline.
  final String title;

  /// The main content; it is given all remaining space.
  final Widget body;

  /// The buttons at the bottom, aligned to the end.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(_paddingPixels),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _spacingPixels,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        Expanded(child: body),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: _actionSpacingPixels,
          children: actions,
        ),
      ],
    ),
  );
}
