import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

void main() {
  group('assembleHelpPages', () {
    test('returns one adjustable help terms page with default settings', () {
      final pages = assembleHelpPages();

      expect(pages, hasLength(1));
      expect(pages.single.adjustableMargins, isTrue);
      expect(pages.single.colorScheme, isNull);
      expect(
        pages.single.sheet,
        isA<HelpTermsSheet>().having(
          (sheet) => sheet.horizontalMargins,
          'horizontalMargins',
          PrintHorizontalMargins.defaultMargins,
        ),
      );
    });

    test('forwards color scheme and horizontal margins', () {
      const margins = PrintHorizontalMargins(
        leftCentimeters: 2.5,
        rightCentimeters: 0.5,
      );

      final pages = assembleHelpPages(
        colorScheme: AppColorScheme.sageOat,
        horizontalMargins: margins,
      );

      expect(pages.single.colorScheme, AppColorScheme.sageOat);
      expect(
        pages.single.sheet,
        isA<HelpTermsSheet>().having(
          (sheet) => sheet.horizontalMargins,
          'horizontalMargins',
          margins,
        ),
      );
    });
  });
}
