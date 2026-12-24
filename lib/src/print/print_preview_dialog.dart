import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../view/index.dart';
import 'assemble_batch_print_pages.dart';
import 'print_horizontal_margins.dart';
import 'print_page_view.dart';
import 'puzzle_sheet.dart';

double _roundToTenth(double centimeters) => (centimeters * 10).round() / 10;

String _formatCentimeters(double centimeters) =>
    '${centimeters.toStringAsFixed(1).replaceAll('.', ',')} cm';

class PrintPreviewDialog extends StatefulWidget {
  const PrintPreviewDialog({
    super.key,
    required this.buildPages,
    this.title = 'Druckvorschau',
  });

  factory PrintPreviewDialog.puzzles({
    Key? key,
    required List<Puzzle> puzzles,
    String title = 'Druckvorschau',
  }) => PrintPreviewDialog(
    key: key,
    title: title,
    buildPages: (horizontalMargins) => assembleBatchPrintPages(
      puzzles,
      horizontalMargins: horizontalMargins,
    ),
  );

  final List<PrintPage> Function(PrintHorizontalMargins horizontalMargins)
  buildPages;

  final String title;

  @override
  State<PrintPreviewDialog> createState() => _PrintPreviewDialogState();
}

class _PrintPreviewDialogState extends State<PrintPreviewDialog> {
  static const _previewPaddingPixels = 12.0;

  final _transformController = ViewTransformController();
  var _horizontalMargins = PrintHorizontalMargins.defaultMargins;
  late List<PrintPage> _pages = _assemblePages();
  var _pageIndex = 0;

  List<PrintPage> _assemblePages() => widget.buildPages(_horizontalMargins);

  @override
  void didUpdateWidget(PrintPreviewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.buildPages != oldWidget.buildPages) {
      _pages = _assemblePages();
      _pageIndex = _pageIndex.clamp(0, _pages.length - 1);
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    setState(() => _pageIndex = index);
    _transformController.value = defaultViewTransform;
  }

  void _updateHorizontalMargins(PrintHorizontalMargins horizontalMargins) {
    if (horizontalMargins == _horizontalMargins) return;
    setState(() {
      _horizontalMargins = horizontalMargins;
      _pages = _assemblePages();
    });
  }

  Size _fittedPageSize(Size slotSize) {
    final available = Size(
      max(0, slotSize.width - _previewPaddingPixels * 2),
      max(0, slotSize.height - _previewPaddingPixels * 2),
    );
    return applyBoxFit(
      BoxFit.contain,
      const Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints),
      available,
    ).destination;
  }

  @override
  Widget build(BuildContext context) {
    const previewCornerRadius = 12.0;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final insetPadding = EdgeInsets.all(screenWidth < 600 ? 12 : 24);
    final theme = Theme.of(context);
    final page = _pages[_pageIndex];
    final firstFrames = AnimatedAreaTextureScope.firstFramesOf(context);

    return Dialog(
      insetPadding: insetPadding,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 920),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(widget.title, style: theme.textTheme.headlineSmall),
                  Tooltip(
                    message: page.adjustableMargins
                        ? ''
                        : 'Skizzenraster nutzen immer den Standardrand',
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _MarginSlider(
                          label: 'Links',
                          centimeters: _horizontalMargins.leftCentimeters,
                          onChanged: page.adjustableMargins
                              ? (value) => _updateHorizontalMargins(
                                  _horizontalMargins.copyWith(
                                    leftCentimeters: value,
                                  ),
                                )
                              : null,
                        ),
                        _MarginSlider(
                          label: 'Rechts',
                          centimeters: _horizontalMargins.rightCentimeters,
                          onChanged: page.adjustableMargins
                              ? (value) => _updateHorizontalMargins(
                                  _horizontalMargins.copyWith(
                                    rightCentimeters: value,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(previewCornerRadius),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(previewCornerRadius),
                    child: TransformableView(
                      controller: _transformController,
                      singlePointerPan: true,
                      contentSizeFor: _fittedPageSize,
                      child: Padding(
                        padding: const EdgeInsets.all(_previewPaddingPixels),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: PrintPageView(
                              page: page,
                              activeTheme: theme,
                              areaTextures: firstFrames,
                              elevation: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_pages.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    IconButton(
                      tooltip: 'Vorherige Seite',
                      onPressed: _pageIndex > 0
                          ? () => _goToPage(_pageIndex - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('${_pageIndex + 1} / ${_pages.length}'),
                    IconButton(
                      tooltip: 'Nächste Seite',
                      onPressed: _pageIndex < _pages.length - 1
                          ? () => _goToPage(_pageIndex + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Abbrechen'),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_horizontalMargins),
                    child: const Text('Drucken'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarginSlider extends StatelessWidget {
  const _MarginSlider({
    required this.label,
    required this.centimeters,
    required this.onChanged,
  });

  final String label;

  final double centimeters;

  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final handleChanged = onChanged;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: handleChanged == null ? theme.disabledColor : null,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text('$label: ${_formatCentimeters(centimeters)}', style: labelStyle),
        SizedBox(
          width: 112,
          child: Semantics(
            label: label,
            child: Slider(
              min: PrintHorizontalMargins.minimumCentimeters,
              max: PrintHorizontalMargins.maximumCentimeters,
              divisions: PrintHorizontalMargins.divisions,
              value: centimeters,
              onChanged: handleChanged == null
                  ? null
                  : (value) => handleChanged(_roundToTenth(value)),
            ),
          ),
        ),
      ],
    );
  }
}
