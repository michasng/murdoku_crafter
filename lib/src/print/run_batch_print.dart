import 'dart:typed_data';

import 'assemble_batch_print_pages.dart';

typedef PrintProgress = ({int page, int pageCount});

Future<void> runBatchPrint({
  required List<PrintPage> pages,
  required Future<Uint8List> Function(PrintPage page) renderPage,
  required Future<void> Function(List<Uint8List> images) presentPages,
  required void Function(PrintProgress progress) onProgress,
}) async {
  final pageCount = pages.length;
  final images = <Uint8List>[];
  onProgress((page: 0, pageCount: pageCount));
  for (final page in pages) {
    images.add(await renderPage(page));
    onProgress((page: images.length, pageCount: pageCount));
    // Lets the UI draw the new progress before rendering the next page.
    await Future<void>.delayed(Duration.zero);
  }
  await presentPages(images);
}
