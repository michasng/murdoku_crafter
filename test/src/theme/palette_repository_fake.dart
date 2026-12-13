import 'package:murdoku_crafter/src/theme/index.dart';

final class PaletteRepositoryFake implements PaletteRepository {
  PaletteRepositoryFake({this.storedPalette});

  AppPalette? storedPalette;

  @override
  Future<AppPalette?> loadPalette() async => storedPalette;

  @override
  Future<void> savePalette(AppPalette palette) async {
    storedPalette = palette;
  }
}
