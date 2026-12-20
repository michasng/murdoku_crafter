import 'package:material_ui/material_ui.dart';

const _horizontalPaddingPixels = 16.0;
const _verticalPaddingPixels = 8.0;
const _contentSpacingPixels = 12.0;
const _borderWidthPixels = 1.0;

class AppUpdateBanner extends StatelessWidget {
  const AppUpdateBanner({
    super.key,
    required this.onApplyUpdate,
    required this.onDismiss,
  });

  final VoidCallback onApplyUpdate;

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.secondaryContainer,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outlineVariant,
              width: _borderWidthPixels,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _horizontalPaddingPixels,
            vertical: _verticalPaddingPixels,
          ),
          child: Row(
            spacing: _contentSpacingPixels,
            children: [
              Icon(
                Icons.system_update_alt,
                color: colorScheme.onSecondaryContainer,
              ),
              Expanded(
                child: Text(
                  'Neue Version verfügbar',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              FilledButton.tonal(
                onPressed: onApplyUpdate,
                child: const Text('Aktualisieren'),
              ),
              IconButton(
                onPressed: onDismiss,
                tooltip: 'Schließen',
                icon: Icon(
                  Icons.close,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
