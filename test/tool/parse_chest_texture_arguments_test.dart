import 'package:flutter_test/flutter_test.dart';

import '../../tool/extract_chest_textures.dart';
import '../../tool/parse_chest_texture_arguments.dart';

void main() {
  group('parseChestTextureArguments', () {
    test('when all required options for a single chest are valid, then the '
        'request is parsed with null side', () {
      final request = parseChestTextureArguments([
        '--sheet=normal.png',
        '--size=single',
        '--out-top=chest_top.png',
        '--out-front=chest_front.png',
      ]);

      expect(request.sheetFileName, 'normal.png');
      expect(request.size, ChestSize.single);
      expect(request.side, isNull);
      expect(request.outputTopFileName, 'chest_top.png');
      expect(request.outputFrontFileName, 'chest_front.png');
    });

    test('when all required options for a large chest are valid, then size and '
        'side are parsed', () {
      final leftRequest = parseChestTextureArguments([
        '--sheet=normal_left.png',
        '--size=large',
        '--side=left',
        '--out-top=large_chest_left_top.png',
        '--out-front=large_chest_left_front.png',
      ]);
      final rightRequest = parseChestTextureArguments([
        '--sheet=normal_right.png',
        '--size=large',
        '--side=right',
        '--out-top=large_chest_right_top.png',
        '--out-front=large_chest_right_front.png',
      ]);

      expect(leftRequest.size, ChestSize.large);
      expect(leftRequest.side, ChestSide.left);
      expect(rightRequest.size, ChestSize.large);
      expect(rightRequest.side, ChestSide.right);
    });

    test('when size is missing or side does not match size, then a '
        'FormatException is thrown', () {
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal.png',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal_left.png',
          '--size=large',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal.png',
          '--size=single',
          '--side=left',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
    });

    test('when required options are missing, have no extension, or include '
        'extra positional arguments, then a FormatException is thrown', () {
      expect(
        () => parseChestTextureArguments([
          '--size=single',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal.png',
          '--size=single',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal',
          '--size=single',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal.png',
          '--size=single',
          '--out-top=chest_top.txt',
          '--out-front=chest_front.png',
        ]),
        throwsFormatException,
      );
      expect(
        () => parseChestTextureArguments([
          '--sheet=normal.png',
          '--size=single',
          '--out-top=chest_top.png',
          '--out-front=chest_front.png',
          'extra',
        ]),
        throwsFormatException,
      );
    });
  });
}
