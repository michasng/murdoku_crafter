import 'dart:math';

import 'skin.dart';

/// Picks random skins for new persons.
final class SkinPicker {
  /// Picks among [skins] using [random].
  const SkinPicker({required this.random, required this.skins});

  /// The source of randomness.
  final Random random;

  /// Every skin that can be picked.
  final List<Skin> skins;

  /// A random skin, preferring those not in [unavailable]; a skin is only
  /// repeated once all are unavailable. Without any skins, the default skin.
  Skin pick({required Iterable<Skin> unavailable}) {
    if (skins.isEmpty) return Skin.defaultSkin;
    final unused = skins.where((skin) => !unavailable.contains(skin)).toList();
    final candidates = unused.isEmpty ? skins : unused;
    return candidates[random.nextInt(candidates.length)];
  }
}
