import 'dart:async';

import 'package:flutter/widgets.dart';

/// Decodes the PNG at [assetPath] into the image cache so that [Image.asset]
/// finds it ready on its first frame.
Future<void> preloadImage(String assetPath) {
  final completer = Completer<void>();
  final stream = AssetImage(assetPath).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, synchronousCall) {
      stream.removeListener(listener);
      completer.complete();
    },
    onError: (error, stackTrace) {
      stream.removeListener(listener);
      completer.completeError(error, stackTrace);
    },
  );
  stream.addListener(listener);
  return completer.future;
}
