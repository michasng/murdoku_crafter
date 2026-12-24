import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

void main() {
  group('WindowPicture', () {
    test(
      'given a horizontal area edge, then it is a cell long and an eighth of a '
      'cell thick',
      () {
        const picture = WindowPicture(
          orientation: CellEdgeOrientation.horizontal,
          cellSizePixels: 80,
        );

        expect(picture.widthPixels, 80);
        expect(picture.heightPixels, 10);
      },
    );

    test(
      'given a vertical area edge, then it is an eighth of a cell wide and a '
      'cell tall',
      () {
        const picture = WindowPicture(
          orientation: CellEdgeOrientation.vertical,
          cellSizePixels: 80,
        );

        expect(picture.widthPixels, 10);
        expect(picture.heightPixels, 80);
      },
    );
  });
}
