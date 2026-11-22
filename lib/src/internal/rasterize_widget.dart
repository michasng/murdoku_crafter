import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Bounds the frames spent waiting for asynchronously loading pictures.
const _maximumExtraFrameCount = 5;

/// Renders [widget] off-screen in [view] at [size] logical pixels and returns
/// its image, [size] times [pixelRatio] pixels large.
///
/// Draws extra frames, while the widget still schedules builds, so that
/// asynchronously loaded pictures show up. Unmounts the widget afterwards.
Future<ui.Image> rasterizeWidget({
  required Widget widget,
  required Size size,
  required double pixelRatio,
  required ui.FlutterView view,
}) async {
  final repaintBoundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      devicePixelRatio: pixelRatio,
    ),
    child: repaintBoundary,
  );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  var isBuildScheduled = false;
  final buildOwner = BuildOwner(
    focusManager: FocusManager(),
    onBuildScheduled: () => isBuildScheduled = true,
  );
  final element = RenderObjectToWidgetAdapter<RenderBox>(
    container: repaintBoundary,
    child: Directionality(textDirection: TextDirection.ltr, child: widget),
  ).attachToRenderTree(buildOwner);

  void drawFrame() {
    isBuildScheduled = false;
    buildOwner
      ..buildScope(element)
      ..finalizeTree();
    pipelineOwner
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  try {
    drawFrame();
    for (var frame = 0; frame < _maximumExtraFrameCount; frame++) {
      await Future<void>.delayed(Duration.zero);
      if (!isBuildScheduled) break;
      drawFrame();
    }
    return await repaintBoundary.toImage(pixelRatio: pixelRatio);
  } finally {
    RenderObjectToWidgetAdapter<RenderBox>(container: repaintBoundary)
        .attachToRenderTree(buildOwner, element);
    buildOwner
      ..buildScope(element)
      ..finalizeTree();
  }
}
