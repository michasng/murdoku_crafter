import 'dart:ui';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/internal/rasterize_widget.dart';

void main() {
  group('rasterizeWidget', () {
    const size = Size(20, 10);
    const pixelRatio = 3.0;

    testWidgets('then the image is the size times the pixel ratio', (
      tester,
    ) async {
      final image = await tester.runAsync(
        () => rasterizeWidget(
          widget: const ColoredBox(color: Colors.blue),
          size: size,
          pixelRatio: pixelRatio,
          view: tester.view,
        ),
      );

      expect(image?.width, 60);
      expect(image?.height, 30);
    });

    testWidgets('given a picture, then it is visible in the image', (
      tester,
    ) async {
      final image = await tester.runAsync(
        () => rasterizeWidget(
          widget: SvgPicture.string(
            '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="10">'
            '<rect width="20" height="10" fill="#ff0000"/></svg>',
            width: 20,
            height: 10,
          ),
          size: size,
          pixelRatio: pixelRatio,
          view: tester.view,
        ),
      );

      final byteData = await tester.runAsync(
        () async => await image?.toByteData(format: ImageByteFormat.rawRgba),
      );
      expect(byteData?.getUint8(0), 255);
      expect(byteData?.getUint8(1), 0);
      expect(byteData?.getUint8(3), 255);
    });
  });
}
