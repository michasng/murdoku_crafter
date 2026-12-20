import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:printing/printing.dart';

import '../domain/index.dart';
import '../internal/preload_pictures.dart';
import '../internal/rasterize_widget.dart';
import '../map/index.dart';
import 'assemble_batch_print_pages.dart';
import 'print_horizontal_margins.dart';
import 'print_page_view.dart';
import 'puzzle_printer.dart';
import 'puzzle_sheet.dart';
import 'run_batch_print.dart';

const _printDotsPerInch = 300;
const _pointsPerInch = 72;
const _pixelsPerPoint = _printDotsPerInch / _pointsPerInch;
const _batchName = 'Murdoku';
const _noViewMessage = 'No view to render the page in.';
const _encodingFailedMessage = 'The page could not be encoded.';
const _pageSize = Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints);

Future<void> _defaultPresentPdf(Uint8List documentBytes, String name) async {
  await Printing.layoutPdf(onLayout: (_) => documentBytes, name: name);
}

class PrintingPuzzlePrinter implements PuzzlePrinter {
  const PrintingPuzzlePrinter({
    required this.textureFrames,
    required this.skinImages,
    required this.activeTheme,
    this.assetBundle,
    this.presentPdf = _defaultPresentPdf,
  });

  // Only the first frame is printed.
  final Map<RoomTexture, List<ui.Image>> textureFrames;

  final Map<Skin, ui.Image> skinImages;

  // A function, so the theme is read at print time rather than at construction.
  final ThemeData Function() activeTheme;

  final AssetBundle? assetBundle;

  final Future<void> Function(Uint8List documentBytes, String name) presentPdf;

  @override
  Future<void> printPuzzles(
    List<Puzzle> puzzles, {
    required void Function(PrintProgress progress) onProgress,
    PrintHorizontalMargins horizontalMargins =
        PrintHorizontalMargins.defaultMargins,
  }) async {
    await preloadPictures(bundle: assetBundle ?? rootBundle);
    await runBatchPrint(
      pages: assembleBatchPrintPages(
        puzzles,
        horizontalMargins: horizontalMargins,
      ),
      renderPage: _renderPage,
      presentPages: (images) async {
        final document = pdf.Document();
        for (final image in images) {
          document.addPage(
            pdf.Page(
              pageFormat: PdfPageFormat.a4,
              margin: pdf.EdgeInsets.zero,
              build: (_) =>
                  pdf.Image(pdf.MemoryImage(image), fit: pdf.BoxFit.fill),
            ),
          );
        }
        final documentBytes = await document.save();
        await presentPdf(documentBytes, _batchName);
      },
      onProgress: onProgress,
    );
  }

  Future<Uint8List> _renderPage(PrintPage page) async {
    final view = ui.PlatformDispatcher.instance.implicitView;
    if (view == null) throw StateError(_noViewMessage);
    final firstFrames = {
      for (final MapEntry(key: texture, value: frames) in textureFrames.entries)
        if (frames.isNotEmpty) texture: frames.first,
    };
    final image = await rasterizeWidget(
      widget: DefaultAssetBundle(
        bundle: assetBundle ?? rootBundle,
        child: MediaQuery(
          data: const MediaQueryData(
            size: _pageSize,
            devicePixelRatio: _pixelsPerPoint,
          ),
          child: SkinScope(
            images: skinImages,
            child: PrintPageView(
              page: page,
              activeTheme: activeTheme(),
              roomTextures: firstFrames,
            ),
          ),
        ),
      ),
      size: _pageSize,
      pixelRatio: _pixelsPerPoint,
      view: view,
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) throw StateError(_encodingFailedMessage);
    return byteData.buffer.asUint8List();
  }
}
