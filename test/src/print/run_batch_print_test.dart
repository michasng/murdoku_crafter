import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

void main() {
  group('runBatchPrint', () {
    PrintPage createPage(String label, {AppPalette? palette}) =>
        (sheet: Text(label), palette: palette);

    test(
      'renders each page with its palette, then presents all images',
      () async {
        final renderedPalettes = <AppPalette?>[];
        List<Uint8List>? presented;

        await runBatchPrint(
          pages: [
            createPage('a', palette: AppPalette.sageOat),
            createPage('b'),
          ],
          renderPage: (page) async {
            renderedPalettes.add(page.palette);
            return Uint8List.fromList([renderedPalettes.length]);
          },
          presentPages: (images) async => presented = images,
          onProgress: (_) {},
        );

        expect(renderedPalettes, [AppPalette.sageOat, null]);
        expect(presented, [
          [1],
          [2],
        ]);
      },
    );

    test('reports progress from zero to the page count', () async {
      final progress = <PrintProgress>[];

      await runBatchPrint(
        pages: [createPage('a'), createPage('b'), createPage('c')],
        renderPage: (page) async => Uint8List(0),
        presentPages: (images) async {},
        onProgress: progress.add,
      );

      expect(progress, [
        (page: 0, pageCount: 3),
        (page: 1, pageCount: 3),
        (page: 2, pageCount: 3),
        (page: 3, pageCount: 3),
      ]);
    });
  });
}
