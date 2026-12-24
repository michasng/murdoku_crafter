import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'room_texture_scope.dart';

class AnimatedRoomTextureScope extends StatefulWidget {
  const AnimatedRoomTextureScope({
    super.key,
    required this.frames,
    required this.child,
  });

  final Map<RoomTexture, List<ui.Image>> frames;

  final Widget child;

  static Map<RoomTexture, ui.Image> firstFramesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_FirstRoomTextureFrameScope>()
          ?.images ??
      RoomTextureScope.imagesOf(context);

  @override
  State<AnimatedRoomTextureScope> createState() =>
      _AnimatedRoomTextureScopeState();
}

class _AnimatedRoomTextureScopeState extends State<AnimatedRoomTextureScope>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late Map<RoomTexture, ui.Image> _firstFrames = _imagesAt(Duration.zero);
  late Map<RoomTexture, ui.Image> _images = _firstFrames;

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

  Map<RoomTexture, ui.Image> _imagesAt(Duration elapsed) => {
    for (final MapEntry(key: texture, value: frames) in widget.frames.entries)
      if (frames.isNotEmpty)
        texture: frames[_frameIndexAt(elapsed, texture, frames.length)],
  };

  int _frameIndexAt(Duration elapsed, RoomTexture texture, int frameCount) {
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
  void didUpdateWidget(AnimatedRoomTextureScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.frames != oldWidget.frames) {
      _firstFrames = _imagesAt(Duration.zero);
      _images = _firstFrames;
    }
  }

  @override
  Widget build(BuildContext context) => _FirstRoomTextureFrameScope(
    images: _firstFrames,
    child: RoomTextureScope(images: _images, child: widget.child),
  );
}

class _FirstRoomTextureFrameScope extends InheritedWidget {
  const _FirstRoomTextureFrameScope({
    required this.images,
    required super.child,
  });

  final Map<RoomTexture, ui.Image> images;

  @override
  bool updateShouldNotify(_FirstRoomTextureFrameScope oldWidget) =>
      images != oldWidget.images;
}
