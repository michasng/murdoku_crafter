import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/theme/index.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('SharedPreferencesPaletteRepository', () {
    late SharedPreferencesAsync preferences;
    late SharedPreferencesPaletteRepository repository;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      preferences = SharedPreferencesAsync();
      repository = SharedPreferencesPaletteRepository(preferences: preferences);
    });

    test('given nothing stored, then no palette is loaded', () async {
      expect(await repository.loadPalette(), isNull);
    });

    test('when a palette is saved, then it is loaded', () async {
      await repository.savePalette(AppPalette.honeyCocoa);

      expect(await repository.loadPalette(), AppPalette.honeyCocoa);
    });

    test(
      'given an unknown palette stored, then no palette is loaded',
      () async {
        await repository.savePalette(AppPalette.honeyCocoa);
        final keys = await preferences.getKeys();
        await preferences.setString(keys.single, 'removedPalette');

        expect(await repository.loadPalette(), isNull);
      },
    );
  });
}
