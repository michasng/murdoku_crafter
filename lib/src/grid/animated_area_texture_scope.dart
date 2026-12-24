import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'area_texture_scope.dart';

class AnimatedAreaTextureScope extends StatefulWidget {
  const AnimatedAreaTextureScope({
    super.key,
    required this.frames,
    required this.child,
  });

  final Map<AreaTexture, List<ui.Image>> frames;

  final Widget child;

  static Map<AreaTexture, ui.Image> firstFramesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_FirstAreaTextureFrameScope>()
          ?.images ??
      AreaTextureScope.imagesOf(context);

  @override
  State<AnimatedAreaTextureScope> createState() =>
      _AnimatedAreaTextureScopeState();
}

class _AnimatedAreaTextureScopeState extends State<AnimatedAreaTextureScope>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late Map<AreaTexture, ui.Image> _firstFrames = _imagesAt(Duration.zero);
  late Map<AreaTexture, ui.Image> _images = _firstFrames;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Map<AreaTexture, ui.Image> _imagesAt(Duration elapsed) => {
    for (final MapEntry(key: texture, value: frames) in widget.frames.entries)
      if (frames.isNotEmpty)
        texture: frames[_frameIndexAt(elapsed, texture, frames.length)],
  };

  int _frameIndexAt(Duration elapsed, AreaTexture texture, int frameCount) {
    if (frameCount == 1) return 0;
    final frameDuration = texture.frameDuration;
    return elapsed.inMicroseconds ~/ frameDuration.inMicroseconds % frameCount;
  }

  void _onTick(Duration elapsed) {
    final images = _imagesAt(elapsed);
    final isUnchanged = images.entries.every(
      (entry) => identical(entry.value, _images[entry.key]),
    );
    if (isUnchanged) return;
    setState(() => _images = images);
  }

  @override
  void didUpdateWidget(AnimatedAreaTextureScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.frames != oldWidget.frames) {
      _firstFrames = _imagesAt(Duration.zero);
      _images = _firstFrames;
    }
  }

  @override
  Widget build(BuildContext context) => _FirstAreaTextureFrameScope(
    images: _firstFrames,
    child: AreaTextureScope(images: _images, child: widget.child),
  );
}

class _FirstAreaTextureFrameScope extends InheritedWidget {
  const _FirstAreaTextureFrameScope({
    required this.images,
    required super.child,
  });

  final Map<AreaTexture, ui.Image> images;

  @override
  bool updateShouldNotify(_FirstAreaTextureFrameScope oldWidget) =>
      images != oldWidget.images;
}
