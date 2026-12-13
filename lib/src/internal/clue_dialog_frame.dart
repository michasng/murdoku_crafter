import 'package:material_ui/material_ui.dart';

const _paddingPixels = 24.0;
const _spacingPixels = 16.0;
const _actionSpacingPixels = 8.0;

class ClueDialogFrame extends StatelessWidget {
  const ClueDialogFrame({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
  });

  final String title;

  final Widget body;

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
