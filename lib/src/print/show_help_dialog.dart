import 'package:material_ui/material_ui.dart';

import '../theme/index.dart';
import 'assemble_batch_print_pages.dart';
import 'assemble_help_pages.dart';
import 'print_horizontal_margins.dart';
import 'print_preview_dialog.dart';
import 'puzzle_printer.dart';

Future<void> showHelpDialog(
  BuildContext context, {
  required PuzzlePrinter printer,
  AppColorScheme? colorScheme,
}) async {
  List<PrintPage> buildPages(PrintHorizontalMargins horizontalMargins) =>
      assembleHelpPages(
        colorScheme: colorScheme,
        horizontalMargins: horizontalMargins,
      );

  final horizontalMargins = await showDialog<PrintHorizontalMargins>(
    context: context,
    builder: (context) =>
        PrintPreviewDialog(title: 'Hilfe', buildPages: buildPages),
  );
  if (horizontalMargins == null || !context.mounted) return;
  try {
    await printer.printPages(
      buildPages(horizontalMargins),
      documentName: 'Hilfe',
      onProgress: (_) {},
    );
  } on Object {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Drucken fehlgeschlagen')));
  }
}
