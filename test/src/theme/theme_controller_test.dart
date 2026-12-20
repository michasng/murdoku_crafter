import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import 'color_scheme_repository_fake.dart';

void main() {
  group('ThemeController', () {
    test(
      'given nothing stored, when loading, then the default is kept',
      () async {
        final controller = ThemeController(
          repository: ColorSchemeRepositoryFake(),
        );

        await controller.loadColorScheme();

        expect(controller.colorScheme, ThemeController.defaultColorScheme);
      },
    );

    test(
      'given a stored color scheme, when loading, then it is used',
      () async {
        final controller = ThemeController(
          repository: ColorSchemeRepositoryFake(
            storedColorScheme: AppColorScheme.sageOat,
          ),
        );
        var notificationCount = 0;
        controller.addListener(() => notificationCount++);

        await controller.loadColorScheme();

        expect(controller.colorScheme, AppColorScheme.sageOat);
        expect(notificationCount, 1);
      },
    );

    test(
      'when a color scheme is selected, then it is used and stored',
      () async {
        final repository = ColorSchemeRepositoryFake();
        final controller = ThemeController(repository: repository);
        var notificationCount = 0;
        controller.addListener(() => notificationCount++);

        await controller.selectColorScheme(AppColorScheme.tealButter);

        expect(controller.colorScheme, AppColorScheme.tealButter);
        expect(repository.storedColorScheme, AppColorScheme.tealButter);
        expect(notificationCount, 1);
      },
    );
  });
}
