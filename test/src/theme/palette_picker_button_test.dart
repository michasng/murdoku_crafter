import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import 'palette_repository_fake.dart';

void main() {
  group('PalettePickerButton', () {
    testWidgets('when a palette is chosen, then the controller uses it', (
      tester,
    ) async {
      final controller = ThemeController(repository: PaletteRepositoryFake());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PalettePickerButton(controller: controller)),
        ),
      );

      await tester.tap(find.byTooltip('Farbschema wählen'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is PopupMenuItem<AppPalette> &&
              widget.value == AppPalette.slateBlueLinen,
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.palette, AppPalette.slateBlueLinen);
    });
  });
}
