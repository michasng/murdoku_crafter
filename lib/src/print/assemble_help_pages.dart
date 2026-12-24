import '../theme/index.dart';
import 'assemble_batch_print_pages.dart';
import 'help_terms_sheet.dart';
import 'print_horizontal_margins.dart';

List<PrintPage> assembleHelpPages({
  AppColorScheme? colorScheme,
  PrintHorizontalMargins horizontalMargins =
      PrintHorizontalMargins.defaultMargins,
}) => [
  (
    sheet: HelpTermsSheet(horizontalMargins: horizontalMargins),
    colorScheme: colorScheme,
    adjustableMargins: true,
  ),
];
