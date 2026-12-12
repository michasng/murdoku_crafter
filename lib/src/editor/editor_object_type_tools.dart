import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'editor_object_variant_picker.dart';
import 'puzzle_editor_controller.dart';
import 'resolve_editor_tool_visual.dart';
import 'tool/index.dart';

/// The tools of every object type, in catalog order.
class EditorObjectTypeTools extends StatelessWidget {
  /// Creates the section for [controller], selecting multi-cell objects with
  /// [objectOrientation].
  const EditorObjectTypeTools({
    super.key,
    required this.controller,
    this.objectOrientation = ObjectType.defaultOrientation,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// The active orientation applied when selecting a multi-cell object tool.
  final CardinalDirection objectOrientation;

  bool _isSelected(ObjectType objectType) => switch (controller.selectedTool) {
    ObjectTool(objectType: final selected) => selected == objectType,
    _ => false,
  };

  ObjectVariant _activeVariant(ObjectType objectType) =>
      switch (controller.selectedTool) {
        ObjectTool(objectType: final selected, :final variant)
            when selected == objectType =>
          variant,
        _ => objectType.defaultVariant,
      };

  ObjectTool _toolFor(ObjectType objectType, ObjectVariant variant) =>
      ObjectTool(
        objectType,
        variant: variant,
        orientation: objectType.isMultiCell
            ? objectOrientation
            : ObjectType.defaultOrientation,
      );

  Widget _buildTile(ObjectType objectType) {
    final visual = resolveEditorToolVisual(
      ObjectTool(objectType),
      controller.puzzle,
    );
    return ListTile(
      leading: visual.tileLeading,
      title: Text(visual.label),
      selected: _isSelected(objectType),
      onTap: () => controller.selectTool(
        _toolFor(objectType, _activeVariant(objectType)),
      ),
    );
  }

  Widget _buildVariantPicker(ObjectType objectType) =>
      EditorObjectVariantPicker(
        objectType: objectType,
        selectedVariant: _activeVariant(objectType),
        onVariantSelected: (variant) =>
            controller.selectTool(_toolFor(objectType, variant)),
      );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final objectType in ObjectType.values) ...[
        _buildTile(objectType),
        if (_isSelected(objectType) && objectType.variants.length > 1)
          _buildVariantPicker(objectType),
      ],
    ],
  );
}
