import 'dart:math';

import 'skin.dart';

final class SkinPicker {
  const SkinPicker({required this.random, required this.skins});

  final Random random;

  final List<Skin> skins;

  Skin pick({required Iterable<Skin> unavailable}) {
    if (skins.isEmpty) return Skin.defaultSkin;
    final unused = skins.where((skin) => !unavailable.contains(skin)).toList();
    final candidates = unused.isEmpty ? skins : unused;
    return candidates[random.nextInt(candidates.length)];
  }
}
