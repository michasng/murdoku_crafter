import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';

const _thumbnailSizePixels = 32.0;
const _thumbnailPaddingPixels = 4.0;
const _thumbnailSpacingPixels = 4.0;
const _selectedBorderWidthPixels = 2.0;
const _pickerHorizontalPaddingPixels = 16.0;

/// A compact grid of thumbnails, one per variant of [objectType].
class EditorObjectVariantPicker extends StatelessWidget {
  /// Creates the picker of [objectType]'s variants, marking [selectedVariant]
  /// and reporting taps to [onVariantSelected].
  const EditorObjectVariantPicker({
    super.key,
    required this.objectType,
    required this.selectedVariant,
    required this.onVariantSelected,
  });

  /// The kind of object whose variants are listed.
  final ObjectType objectType;

  /// The variant currently chosen.
  final ObjectVariant selectedVariant;

  /// Called with the variant the user taps.
  final ValueChanged<ObjectVariant> onVariantSelected;

  Widget _buildThumbnail(BuildContext context, ObjectVariant variant) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = variant == selectedVariant;
    return InkWell(
      key: ValueKey('variant-${variant.id}'),
      onTap: () => onVariantSelected(variant),
      child: Container(
        padding: const EdgeInsets.all(_thumbnailPaddingPixels),
        decoration: BoxDecoration(
          border: Border.all(
            width: _selectedBorderWidthPixels,
            color: isSelected ? colorScheme.primary : Colors.transparent,
          ),
        ),
        child: ObjectPicture(
          objectType: objectType,
          variant: variant,
          sizePixels: _thumbnailSizePixels,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: _pickerHorizontalPaddingPixels,
      vertical: _thumbnailSpacingPixels,
    ),
    child: Wrap(
      spacing: _thumbnailSpacingPixels,
      runSpacing: _thumbnailSpacingPixels,
      children: [
        for (final variant in objectType.variants)
          _buildThumbnail(context, variant),
      ],
    ),
  );
}
