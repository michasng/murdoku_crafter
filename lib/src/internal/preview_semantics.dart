import 'package:material_ui/material_ui.dart';

class PreviewSemantics extends StatelessWidget {
  const PreviewSemantics({super.key, required this.label, required this.child});

  final String label;

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      label: 'Ausgewählt: $label',
      excludeSemantics: true,
      child: child,
    ),
  );
}
