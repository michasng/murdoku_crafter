import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import 'palette_repository_fake.dart';

void main() {
  group('ThemeController', () {
    test(
      'given nothing stored, when loading, then the default is kept',
      () async {
        final controller = ThemeController(repository: PaletteRepositoryFake());

        await controller.loadPalette();

        expect(controller.palette, ThemeController.defaultPalette);
      },
    );

    test('given a stored palette, when loading, then it is used', () async {
      final controller = ThemeController(
        repository: PaletteRepositoryFake(storedPalette: AppPalette.sageOat),
      );
      var notificationCount = 0;
      controller.addListener(() => notificationCount++);

      await controller.loadPalette();

      expect(controller.palette, AppPalette.sageOat);
      expect(notificationCount, 1);
    });

    test('when a palette is selected, then it is used and stored', () async {
      final repository = PaletteRepositoryFake();
      final controller = ThemeController(repository: repository);
      var notificationCount = 0;
      controller.addListener(() => notificationCount++);

      await controller.selectPalette(AppPalette.tealButter);

      expect(controller.palette, AppPalette.tealButter);
      expect(repository.storedPalette, AppPalette.tealButter);
      expect(notificationCount, 1);
    });
  });
}
