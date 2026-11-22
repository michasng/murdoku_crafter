import 'app_palette.dart';

/// Stores the user's chosen palette on the device.
abstract interface class PaletteRepository {
  /// The stored palette, or `null` if none has been chosen yet.
  Future<AppPalette?> loadPalette();

  /// Stores [palette], replacing any earlier choice.
  Future<void> savePalette(AppPalette palette);
}
