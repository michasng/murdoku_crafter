import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_rect_of.dart';

const _panByPixels = Offset(-100, 0);
const _zoomByPixels = Offset(0, -100);
const _positionTolerancePixels = 0.01;

Future<void> panAndZoomMap(WidgetTester tester, Finder staysFixed) async {
  final fixedTopRight = tester.getTopRight(staysFixed);
  final rectBeforePan = mapRectOf(tester);

  final pan = await tester.startGesture(
    mapRectOf(tester).topLeft,
    kind: PointerDeviceKind.mouse,
    buttons: kSecondaryButton,
  );
  await pan.moveBy(_panByPixels);
  await pan.up();
  await tester.pump();

  expect(
    mapRectOf(tester).left,
    closeTo(rectBeforePan.left + _panByPixels.dx, _positionTolerancePixels),
  );
  expect(tester.getTopRight(staysFixed), fixedTopRight);

  final rectAfterPan = mapRectOf(tester);
  await tester.sendEventToBinding(
    PointerScrollEvent(
      position: mapRectOf(tester).center,
      scrollDelta: _zoomByPixels,
    ),
  );
  await tester.pump();

  expect(mapRectOf(tester), isNot(rectAfterPan));
  expect(tester.getTopRight(staysFixed), fixedTopRight);
}
