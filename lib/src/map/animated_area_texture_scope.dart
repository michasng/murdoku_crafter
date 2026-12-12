import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'area_texture_scope.dart';

/// Provides the current frame of each area texture to the views below it,
/// advancing every animated texture in lockstep in a forward loop.
class AnimatedAreaTextureScope extends StatefulWidget {
  /// Animates [frames] for [child].
  const AnimatedAreaTextureScope({
    super.key,
    required this.frames,
    required this.child,
  });

  /// The ordered frames of each area texture.
  final Map<AreaTexture, List<ui.Image>> frames;

  /// The widget below this scope.
  final Widget child;

  @override
  State<AnimatedAreaTextureScope> createState() =>
      _AnimatedAreaTextureScopeState();
}

class _AnimatedAreaTextureScopeState extends State<AnimatedAreaTextureScope>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late Map<AreaTexture, ui.Image> _images = _imagesAt(Duration.zero);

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
    final frameDuration = texture.frameDuration;
    if (frameDuration == null) return 0;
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
    if (widget.frames != oldWidget.frames) _images = _imagesAt(Duration.zero);
  }

  @override
  Widget build(BuildContext context) =>
      AreaTextureScope(images: _images, child: widget.child);
}
