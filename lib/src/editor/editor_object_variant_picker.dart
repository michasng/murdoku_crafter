import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';

class EditorObjectVariantPicker extends StatelessWidget {
  const EditorObjectVariantPicker({
    super.key,
    required this.objectType,
    required this.selectedVariant,
    required this.onVariantSelected,
  });

  final ObjectType objectType;

  final ObjectVariant selectedVariant;

  final ValueChanged<ObjectVariant> onVariantSelected;

  Widget _buildThumbnail(BuildContext context, ObjectVariant variant) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = variant == selectedVariant;
    return InkWell(
      key: ValueKey('variant-${variant.id}'),
      onTap: () => onVariantSelected(variant),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(
            width: 2,
            color: isSelected ? colorScheme.primary : Colors.transparent,
          ),
        ),
        child: ObjectPicture(
          objectType: objectType,
          variant: variant,
          sizePixels: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const thumbnailSpacingPixels = 4.0;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: thumbnailSpacingPixels,
      ),
      child: Wrap(
        spacing: thumbnailSpacingPixels,
        runSpacing: thumbnailSpacingPixels,
        children: [
          for (final variant in objectType.variants)
            _buildThumbnail(context, variant),
        ],
      ),
    );
  }
}
