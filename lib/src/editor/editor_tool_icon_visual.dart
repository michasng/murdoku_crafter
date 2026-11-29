part of 'editor_tool_visual.dart';

/// A tool visual whose image is an icon, such as the eraser's.
final class EditorToolIconVisual extends EditorToolVisual {
  /// Creates the visual of the [icon] with the [label].
  const EditorToolIconVisual({required this.icon, required this.label});

  /// The icon representing the tool.
  final IconData icon;

  @override
  final String label;

  @override
  Widget get tileLeading => TileLeading(child: Icon(icon));

  @override
  Widget image(double sizePixels) => Icon(icon, size: sizePixels);
}
