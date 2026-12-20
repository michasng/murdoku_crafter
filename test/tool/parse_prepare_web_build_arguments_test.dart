import 'package:flutter_test/flutter_test.dart';

import '../../tool/parse_prepare_web_build_arguments.dart';

void main() {
  group('parsePrepareWebBuildArguments', () {
    test('uses build/web as default when no arguments are passed', () {
      final request = parsePrepareWebBuildArguments(const []);

      expect(request.buildDirectoryPath, 'build/web');
    });

    test('parses custom --build-dir option', () {
      final request = parsePrepareWebBuildArguments([
        '--build-dir=out/web_release',
      ]);

      expect(request.buildDirectoryPath, 'out/web_release');
    });

    group('given invalid arguments', () {
      const invalidCases = [
        (description: 'empty --build-dir value', arguments: ['--build-dir=']),
        (description: 'unexpected positional argument', arguments: ['extra']),
        (description: 'unknown option', arguments: ['--unknown=1']),
      ];

      for (final invalidCase in invalidCases) {
        test('throws FormatException for ${invalidCase.description}', () {
          expect(
            () => parsePrepareWebBuildArguments(invalidCase.arguments),
            throwsFormatException,
          );
        });
      }
    });
  });
}
