import 'package:material_ui/material_ui.dart';

import '../visualization/index.dart';
import 'puzzle_editor_controller.dart';
import 'verification_result_dialog.dart';

const _indicatorSizePixels = 24.0;
const _indicatorStrokeWidthPixels = 3.0;
const _spacingPixels = 16.0;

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

  @override
  Widget build(BuildContext context) {
    final report = widget.controller.verificationReport;
    if (report != null) {
      return VerificationResultDialog(
        puzzle: widget.controller.puzzle,
        report: report,
        createReplayController: widget.createReplayController,
        onSave: widget.onSave,
      );
    }
    return AlertDialog(
      title: const Text('Rätsel wird geprüft'),
      content: const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _spacingPixels,
        children: [
          SizedBox.square(
            dimension: _indicatorSizePixels,
            child: CircularProgressIndicator(
              strokeWidth: _indicatorStrokeWidthPixels,
            ),
          ),
          Flexible(child: Text('Suche nach Lösungen…')),
        ],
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
