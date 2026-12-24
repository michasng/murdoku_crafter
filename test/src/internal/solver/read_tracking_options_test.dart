import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/read_tracking_options.dart';

void main() {
  group('ReadTrackingOptions', () {
    const cell = CellPosition(column: 0, row: 0);
    late ReadTrackingOptions options;

    setUp(() {
      options = ReadTrackingOptions({
        1: {cell},
        2: {cell},
      });
    });

    test('given nothing was looked up, then no person was read', () {
      expect(options.readPersonIds, isEmpty);
    });

    test('when options are looked up, then their owners are remembered and '
        'the cells returned', () {
      final cells = options[2];

      expect(cells, {cell});
      expect(options.readPersonIds, {2});
    });

    test('when an unknown person is looked up, then it is remembered '
        'without cells', () {
      expect(options[9], isNull);
      expect(options.readPersonIds, {9});
    });
  });
}
