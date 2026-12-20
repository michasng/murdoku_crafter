import 'package:murdoku_crafter/src/theme/index.dart';

final class ColorSchemeRepositoryFake implements ColorSchemeRepository {
  ColorSchemeRepositoryFake({this.storedColorScheme});

  AppColorScheme? storedColorScheme;

  @override
  Future<AppColorScheme?> loadColorScheme() async => storedColorScheme;

  @override
  Future<void> saveColorScheme(AppColorScheme colorScheme) async {
    storedColorScheme = colorScheme;
  }
}
