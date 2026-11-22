import 'package:material_ui/material_ui.dart';

const _paddingFontSizeFraction = 0.3;
const _backgroundOpacity = 0.8;

/// An area's name on a translucent pill, scaled down to fit its space.
class AreaLabel extends StatelessWidget {
  /// Creates a label showing [text] in [fontSize].
  const AreaLabel({super.key, required this.text, required this.fontSize});

  /// The area's label, e.g. "Schlafzimmer 2".
  final String text;

  /// The font size before scaling down.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.bottomCenter,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          margin: EdgeInsets.all(fontSize * _paddingFontSizeFraction),
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * _paddingFontSizeFraction,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: _backgroundOpacity),
            borderRadius: BorderRadius.circular(fontSize),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: fontSize, color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}
