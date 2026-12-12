import 'package:flutter_test/flutter_test.dart';

import '../../tool/build_object_texture.dart';
import '../../tool/parse_object_texture_arguments.dart';

void main() {
  group('parseObjectTextureArguments', () {
    test(
      'when only required options are passed, then defaults are applied',
      () {
        final request = parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--out=barrel.png',
        ]);

        expect(request.topFileName, 'barrel_top.png');
        expect(request.frontFileName, isNull);
        expect(request.outputFileName, 'barrel.png');
        expect(request.scale, 3);
        expect(request.clockwiseRotations, 0);
        expect(request.outlinePlacement, OutlinePlacement.inside);
        expect(request.skippedOutlineSides, isEmpty);
        expect(request.verticalAlignment, VerticalAlignment.center);
        expect(request.horizontalAlignment, HorizontalAlignment.center);
      },
    );

    test('when all options are provided with other supported image extensions, '
        'then every option is parsed', () {
      final request = parseObjectTextureArguments([
        '--top=furnace_top.bmp',
        '--front=furnace_front.png',
        '--scale=4',
        '--rotations=2',
        '--outline=outside',
        '--skip-top-outline',
        '--skip-left-outline',
        '--skip-bottom-outline',
        '--valign=bottom',
        '--halign=left',
        '--out=furnace.bmp',
      ]);

      expect(request.topFileName, 'furnace_top.bmp');
      expect(request.frontFileName, 'furnace_front.png');
      expect(request.outputFileName, 'furnace.bmp');
      expect(request.scale, 4);
      expect(request.clockwiseRotations, 2);
      expect(request.outlinePlacement, OutlinePlacement.outside);
      expect(request.skippedOutlineSides, {
        OutlineSide.top,
        OutlineSide.left,
        OutlineSide.bottom,
      });
      expect(request.verticalAlignment, VerticalAlignment.bottom);
      expect(request.horizontalAlignment, HorizontalAlignment.left);
    });

    test('when a file name has no extension or an unsupported extension, then '
        'a FormatException is thrown', () {
      expect(
        () => parseObjectTextureArguments([
          '--top=crafting_table_top',
          '--out=crafting_table.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=crafting_table_top.png',
          '--out=crafting_table',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=crafting_table_top.png',
          '--front=crafting_table_front.txt',
          '--out=crafting_table.png',
        ]),
        throwsFormatException,
      );
    });

    test('when required options are missing or values are invalid, then a '
        'FormatException is thrown', () {
      expect(
        () => parseObjectTextureArguments(['--out=barrel.png']),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments(['--top=barrel_top.png']),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--scale=abc',
          '--out=barrel.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--scale=0',
          '--out=barrel.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--scale=-2',
          '--out=barrel.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--rotations=abc',
          '--out=barrel.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--outline=middle',
          '--out=barrel.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseObjectTextureArguments([
          '--top=barrel_top.png',
          '--out=barrel.png',
          'extra_arg',
        ]),
        throwsFormatException,
      );
    });
  });
}
