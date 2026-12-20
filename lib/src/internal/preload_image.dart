import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// Decoding ahead of time avoids a visible pop-in on the first frame.
Future<void> preloadImage(String assetPath, {AssetBundle? bundle}) {
  final completer = Completer<void>();
  final stream = AssetImage(
    assetPath,
    bundle: bundle,
  ).resolve(ImageConfiguration.empty);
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
