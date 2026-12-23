import 'package:material_ui/material_ui.dart';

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
    padding: const EdgeInsets.all(24.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.0,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        Expanded(child: body),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8.0,
          children: actions,
        ),
      ],
    ),
  );
}
