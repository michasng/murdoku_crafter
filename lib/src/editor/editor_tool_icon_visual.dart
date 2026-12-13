part of 'editor_tool_visual.dart';

final class EditorToolIconVisual extends EditorToolVisual {
  const EditorToolIconVisual({required this.icon, required this.label});

  final IconData icon;

  @override
  final String label;

  @override
  Widget get tileLeading => TileLeading(child: Icon(icon));

  @override
  Widget image(double sizePixels) => Icon(icon, size: sizePixels);
}
