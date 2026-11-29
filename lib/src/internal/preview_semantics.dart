import 'package:material_ui/material_ui.dart';

/// The informational wrapper of the selection preview: it never takes
/// pointers and announces the selected tool's [label] to screen readers as
/// "Ausgewählt: <label>", hiding the preview's own semantics.
class PreviewSemantics extends StatelessWidget {
  /// Creates the announcement of [label] around [child].
  const PreviewSemantics({super.key, required this.label, required this.child});

  /// The name of the selected tool, announced after "Ausgewählt: ".
  final String label;

  /// The preview's visual, untouched by pointers.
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
