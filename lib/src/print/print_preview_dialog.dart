import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../view/index.dart';
import 'assemble_batch_print_pages.dart';
import 'print_horizontal_margins.dart';
import 'print_page_view.dart';
import 'puzzle_sheet.dart';

const _pageSize = Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints);
const _maxDialogWidthPixels = 760.0;
const _maxDialogHeightPixels = 920.0;
const _narrowBreakpointPixels = 600.0;
const _narrowInsetPaddingPixels = 12.0;
const _wideInsetPaddingPixels = 24.0;
const _dialogPaddingPixels = 16.0;
const _sectionSpacingPixels = 12.0;
const _actionSpacingPixels = 8.0;
const _previewPaddingPixels = 12.0;
const _previewCornerRadiusPixels = 12.0;
const _sheetElevationPixels = 2.0;
const _sliderWidthPixels = 112.0;
const _sliderGroupSpacingPixels = 12.0;
const _sliderLabelSpacingPixels = 4.0;
const _tenthsPerCentimeter = 10;
const _sketchMapMarginHint = 'Skizzenkarten nutzen immer den Standardrand';

double _roundToTenth(double centimeters) =>
    (centimeters * _tenthsPerCentimeter).round() / _tenthsPerCentimeter;

String _formatCentimeters(double centimeters) =>
    '${centimeters.toStringAsFixed(1).replaceAll('.', ',')} cm';

class PrintPreviewDialog extends StatefulWidget {
  const PrintPreviewDialog({super.key, required this.puzzles});

  final List<Puzzle> puzzles;

  @override
  State<PrintPreviewDialog> createState() => _PrintPreviewDialogState();
}

class _PrintPreviewDialogState extends State<PrintPreviewDialog> {
  final _transformController = ViewTransformController();
  var _horizontalMargins = PrintHorizontalMargins.defaultMargins;
  late List<PrintPage> _pages = _assemblePages();
  var _pageIndex = 0;

  List<PrintPage> _assemblePages() => assembleBatchPrintPages(
    widget.puzzles,
    horizontalMargins: _horizontalMargins,
  );

  @override
  void didUpdateWidget(PrintPreviewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.puzzles != oldWidget.puzzles) {
      _pages = _assemblePages();
      _pageIndex = _pageIndex.clamp(0, _pages.length - 1);
      _transformController.value = defaultViewTransform;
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
    return applyBoxFit(BoxFit.contain, _pageSize, available).destination;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final insetPadding = EdgeInsets.all(
      screenWidth < _narrowBreakpointPixels
          ? _narrowInsetPaddingPixels
          : _wideInsetPaddingPixels,
    );
    final theme = Theme.of(context);
    final page = _pages[_pageIndex];
    final firstFrames = AnimatedRoomTextureScope.firstFramesOf(context);

    return Dialog(
      insetPadding: insetPadding,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _maxDialogWidthPixels,
          maxHeight: _maxDialogHeightPixels,
        ),
        child: Padding(
          padding: const EdgeInsets.all(_dialogPaddingPixels),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _sectionSpacingPixels,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: _sectionSpacingPixels,
                runSpacing: _actionSpacingPixels,
                children: [
                  Text('Druckvorschau', style: theme.textTheme.headlineSmall),
                  Tooltip(
                    message: page.adjustableMargins ? '' : _sketchMapMarginHint,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: _sliderGroupSpacingPixels,
                      runSpacing: _actionSpacingPixels,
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
                    borderRadius: BorderRadius.circular(
                      _previewCornerRadiusPixels,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      _previewCornerRadiusPixels,
                    ),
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
                              roomTextures: firstFrames,
                              elevation: _sheetElevationPixels,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: _actionSpacingPixels,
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
                spacing: _actionSpacingPixels,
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
      spacing: _sliderLabelSpacingPixels,
      children: [
        Text('$label: ${_formatCentimeters(centimeters)}', style: labelStyle),
        SizedBox(
          width: _sliderWidthPixels,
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
