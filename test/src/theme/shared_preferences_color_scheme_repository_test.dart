import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/theme/index.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('SharedPreferencesColorSchemeRepository', () {
    late SharedPreferencesAsync preferences;
    late SharedPreferencesColorSchemeRepository repository;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      preferences = SharedPreferencesAsync();
      repository = SharedPreferencesColorSchemeRepository(
        preferences: preferences,
      );
    });

    test('given nothing stored, then no color scheme is loaded', () async {
      expect(await repository.loadColorScheme(), isNull);
    });

    test('when a color scheme is saved, then it is loaded', () async {
      await repository.saveColorScheme(AppColorScheme.honeyCocoa);

      expect(await repository.loadColorScheme(), AppColorScheme.honeyCocoa);
    });

    test(
      'given an unknown color scheme stored, then no color scheme is loaded',
      () async {
        await repository.saveColorScheme(AppColorScheme.honeyCocoa);
        final keys = await preferences.getKeys();
        await preferences.setString(keys.single, 'removedColorScheme');

        expect(await repository.loadColorScheme(), isNull);
      },
    );
  });
}
