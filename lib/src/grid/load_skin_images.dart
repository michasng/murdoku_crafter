import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

Future<Map<Skin, ui.Image>> loadSkinImages(
  List<Skin> skins, {
  AssetBundle? bundle,
}) async {
  final effectiveBundle = bundle ?? rootBundle;
  final entries = await Future.wait(
    skins.map(
      (skin) async => MapEntry(skin, await _loadImage(effectiveBundle, skin)),
    ),
  );
  return Map.fromEntries(entries);
}

Future<ui.Image> _loadImage(AssetBundle bundle, Skin skin) async {
  final data = await bundle.load('${Skin.assetFolder}/${skin.fileName}.png');
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}
