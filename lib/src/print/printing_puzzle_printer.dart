import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:printing/printing.dart';

import '../domain/index.dart';
import '../internal/rasterize_widget.dart';
import '../map/index.dart';
import 'puzzle_printer.dart';
import 'puzzle_sheet.dart';

const _pixelsPerPoint = 300 / 72;

/// Prints puzzles through the system or browser print dialog, as one
/// rasterized A4 page colored with the theme active at print time.
class PrintingPuzzlePrinter implements PuzzlePrinter {
  /// Creates a printer that draws area textures with [textureImages] and
  /// colors the page with the theme [activeTheme] returns on every print.
  const PrintingPuzzlePrinter({
    required this.textureImages,
    required this.activeTheme,
  });

  /// The rendered image of each area texture.
  final Map<AreaTexture, ui.Image> textureImages;

  /// Returns the theme the app is currently colored with.
  final ThemeData Function() activeTheme;

  @override
  Future<void> printPuzzle(Puzzle puzzle) async {
    await _preloadPictures();
    final view = ui.PlatformDispatcher.instance.implicitView;
    if (view == null) throw StateError('No view to render the page in.');
    final image = await rasterizeWidget(
      widget: MediaQuery(
        data: const MediaQueryData(
          size: Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints),
          devicePixelRatio: _pixelsPerPoint,
        ),
        child: Theme(
          data: activeTheme(),
          child: AreaTextureScope(
            images: textureImages,
            child: Material(
              color: Colors.white,
              child: PuzzleSheet(puzzle: puzzle),
            ),
          ),
        ),
      ),
      size: const Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints),
      pixelRatio: _pixelsPerPoint,
      view: view,
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) throw StateError('The page could not be encoded.');
    final document = pdf.Document()
      ..addPage(
        pdf.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pdf.EdgeInsets.zero,
          build: (_) => pdf.Image(
            pdf.MemoryImage(byteData.buffer.asUint8List()),
            fit: pdf.BoxFit.fill,
          ),
        ),
      );
    final documentBytes = await document.save();
    await Printing.layoutPdf(onLayout: (_) => documentBytes, name: puzzle.name);
  }

  Future<void> _preloadPictures() async {
    final assetNames = [
      for (final avatar in Avatar.values) 'assets/avatars/${avatar.name}.svg',
      for (final objectType in ObjectType.values)
        'assets/objects/${objectType.name}.svg',
    ];
    for (final assetName in assetNames) {
      final pictureInfo = await vg.loadPicture(SvgAssetLoader(assetName), null);
      pictureInfo.picture.dispose();
    }
  }
}
