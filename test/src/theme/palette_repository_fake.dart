import 'package:murdoku_crafter/src/theme/index.dart';

/// A [PaletteRepository] keeping the palette in memory.
final class PaletteRepositoryFake implements PaletteRepository {
  /// Creates a fake that starts with [storedPalette].
  PaletteRepositoryFake({this.storedPalette});

  /// The palette currently stored.
  AppPalette? storedPalette;

  @override
  Future<AppPalette?> loadPalette() async => storedPalette;

  @override
  Future<void> savePalette(AppPalette palette) async {
    storedPalette = palette;
  }
}
