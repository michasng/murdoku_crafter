import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../solver/index.dart';
import '../visualization/index.dart';
import 'puzzle_editor_controller.dart';
import 'verification_result_dialog.dart';

const _indicatorSizePixels = 24.0;
const _indicatorStrokeWidthPixels = 3.0;
const _previewMapSizePixels = 320.0;
const _spacingPixels = 16.0;
const _counterSpacingPixels = 4.0;

class VerificationDialog extends StatefulWidget {
  const VerificationDialog({
    super.key,
    required this.controller,
    required this.createReplayController,
    required this.onSave,
  });

  final PuzzleEditorController controller;

  final CreateSolverReplayController createReplayController;

  final Future<void> Function() onSave;

  @override
  State<VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<VerificationDialog> {
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(VerificationDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!widget.controller.isVerifying &&
        widget.controller.verificationReport == null) {
      if (!_closing && mounted) {
        _closing = true;
        Navigator.of(context).pop();
      }
      return;
    }
    if (mounted) setState(() {});
  }

  Map<CellPosition, Character> _placementsFor(
    Puzzle puzzle,
    SolverProgress? progress,
  ) => {
    for (final MapEntry(key: characterId, value: position)
        in (progress?.positionsByCharacterId ?? const {}).entries)
      position: ?puzzle.characters.firstWhereOrNull(
        (character) => character.id == characterId,
      ),
  };

  @override
  Widget build(BuildContext context) {
    final puzzle = widget.controller.puzzle;
    final report = widget.controller.verificationReport;
    if (report != null) {
      return VerificationResultDialog(
        puzzle: puzzle,
        report: report,
        createReplayController: widget.createReplayController,
        onSave: widget.onSave,
      );
    }
    final progress = widget.controller.verificationProgress;
    final phase = progress?.phase ?? SolverPhase.searching;
    final placedPersonCount = progress?.placedPersonCount;
    final totalPersonCount = progress?.totalPersonCount;
    final counterShown =
        phase == SolverPhase.buildingSolutionPath &&
        placedPersonCount != null &&
        totalPersonCount != null;
    return AlertDialog(
      title: const Text('Rätsel wird geprüft'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: _previewMapSizePixels,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _spacingPixels,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _spacingPixels,
                children: [
                  const SizedBox.square(
                    dimension: _indicatorSizePixels,
                    child: CircularProgressIndicator(
                      strokeWidth: _indicatorStrokeWidthPixels,
                    ),
                  ),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _counterSpacingPixels,
                      children: [
                        Text(formatSolverPhase(phase)),
                        if (counterShown)
                          Text(
                            '$placedPersonCount / $totalPersonCount '
                            'Personen platziert',
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox.square(
                dimension: _previewMapSizePixels,
                child: MapView(
                  puzzle: puzzle,
                  placements: _placementsFor(puzzle, progress),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.controller.cancelVerification,
          child: const Text('Abbrechen'),
        ),
      ],
    );
  }
}
