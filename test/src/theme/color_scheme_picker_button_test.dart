import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import 'color_scheme_repository_fake.dart';

void main() {
  group('ColorSchemePickerButton', () {
    late ThemeController controller;

    setUp(() {
      controller = ThemeController(repository: ColorSchemeRepositoryFake());
    });

    tearDown(() => controller.dispose());

    testWidgets('when a color scheme is chosen, then the controller uses it', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ColorSchemePickerButton(controller: controller)),
        ),
      );

      await tester.tap(find.byTooltip('Farbschema wählen'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text(AppColorScheme.slateBlueLinen.displayName),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppColorScheme.slateBlueLinen.displayName));
      await tester.pumpAndSettle();

      expect(controller.colorScheme, AppColorScheme.slateBlueLinen);
      expect(
        tester
            .widget<PopupMenuButton<AppColorScheme>>(
              find.byType(PopupMenuButton<AppColorScheme>),
            )
            .initialValue,
        AppColorScheme.slateBlueLinen,
      );
    });
  });
}
