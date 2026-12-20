import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

final class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._contentsByKey);

  final Map<String, String> _contentsByKey;

  @override
  Future<ByteData> load(String key) async {
    final content = _contentsByKey[key] ?? '';
    final bytes = Uint8List.fromList(utf8.encode(content));
    return ByteData.sublistView(bytes);
  }
}

final class _DeferredAssetBundle extends CachingAssetBundle {
  final Map<String, Completer<ByteData>> _pendingByKey = {};

  List<String> get requestedKeys => _pendingByKey.keys.toList();

  @override
  Future<ByteData> load(String key) {
    final completer = Completer<ByteData>();
    _pendingByKey[key] = completer;
    return completer.future;
  }

  void completeAll([Map<String, String> contentsByKey = const {}]) {
    for (final entry in _pendingByKey.entries) {
      final content = contentsByKey[entry.key] ?? '';
      final bytes = Uint8List.fromList(utf8.encode(content));
      entry.value.complete(ByteData.sublistView(bytes));
    }
  }
}

void main() {
  group('AssetNameSource', () {
    group('given a custom asset bundle', () {
      late _FakeAssetBundle bundle;

      setUp(() {
        bundle = _FakeAssetBundle({
          'assets/names/a_men.txt': '  Arthur \n\n Albert\n',
          'assets/names/a_women.txt': 'Alice\n\n  Agatha  ',
          'assets/names/o_men.txt': 'Oscar\n',
        });
      });

      test(
        'returns trimmed non-empty names for each initial and gender',
        () async {
          final source = await AssetNameSource.load(bundle: bundle);

          expect(source.namesFor('A', Gender.man), ['Arthur', 'Albert']);
          expect(source.namesFor('A', Gender.woman), ['Alice', 'Agatha']);
          expect(source.namesFor('O', Gender.man), ['Oscar']);
        },
      );

      test('returns an empty list for an unknown initial', () async {
        final source = await AssetNameSource.load(bundle: bundle);

        expect(source.namesFor('Z', Gender.man), isEmpty);
      });
    });

    group('when loading name assets', () {
      late _DeferredAssetBundle bundle;

      setUp(() {
        bundle = _DeferredAssetBundle();
      });

      test(
        'requests all name files concurrently before any completes',
        () async {
          final expectedKeys = [
            for (final initial in nameFileInitials)
              for (final gender in Gender.values) nameFilePath(initial, gender),
          ];

          final loadFuture = AssetNameSource.load(bundle: bundle);
          await pumpEventQueue();

          expect(bundle.requestedKeys, unorderedEquals(expectedKeys));

          bundle.completeAll({'assets/names/a_men.txt': 'Arthur\n'});
          final source = await loadFuture;

          expect(source.namesFor('A', Gender.man), ['Arthur']);
        },
      );
    });
  });
}
