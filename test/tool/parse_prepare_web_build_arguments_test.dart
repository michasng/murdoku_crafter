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

    test('throws FormatException for empty --build-dir or unexpected args', () {
      expect(
        () => parsePrepareWebBuildArguments(['--build-dir=']),
        throwsFormatException,
      );
      expect(
        () => parsePrepareWebBuildArguments(['extra']),
        throwsFormatException,
      );
      expect(
        () => parsePrepareWebBuildArguments(['--unknown=1']),
        throwsFormatException,
      );
    });
  });
}
