import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_yielder.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

void main() {
  group('SolverYielder', () {
    group('given a yield interval', () {
      late Duration now;
      late int yieldCount;
      late SolverYielder yielder;

      setUp(() {
        now = Duration.zero;
        yieldCount = 0;
        yielder = SolverYielder(
          yieldInterval: const Duration(milliseconds: 16),
          yieldToEventLoop: () async {
            yieldCount++;
          },
          elapsed: () => now,
        );
      });

      test('skips yielding until the interval elapses', () async {
        now = const Duration(milliseconds: 15);
        await yielder.yieldIfNeeded();

        expect(yieldCount, 0);

        now = const Duration(milliseconds: 16);
        await yielder.yieldIfNeeded();

        expect(yieldCount, 1);
      });

      test('resets the interval after yielding', () async {
        now = const Duration(milliseconds: 20);
        await yielder.yieldIfNeeded();
        now = const Duration(milliseconds: 35);
        await yielder.yieldIfNeeded();

        expect(yieldCount, 1);

        now = const Duration(milliseconds: 36);
        await yielder.yieldIfNeeded();

        expect(yieldCount, 2);
      });
    });

    group('given a zero yield interval', () {
      test('yields on every call', () async {
        var yieldCount = 0;
        final yielder = SolverYielder(
          yieldInterval: Duration.zero,
          yieldToEventLoop: () async {
            yieldCount++;
          },
          elapsed: () => Duration.zero,
        );

        await yielder.yieldIfNeeded();
        await yielder.yieldIfNeeded();

        expect(yieldCount, 2);
      });
    });

    group('given a cancellation token', () {
      late CancellationToken token;
      late int yieldCount;
      late SolverYielder yielder;

      setUp(() {
        token = CancellationToken();
        yieldCount = 0;
        yielder = SolverYielder(
          cancellationToken: token,
          yieldInterval: Duration.zero,
          yieldToEventLoop: () async {
            yieldCount++;
          },
          elapsed: () => Duration.zero,
        );
      });

      test('reports cancelled state from the token', () {
        expect(yielder.cancelled, isFalse);

        token.cancel();

        expect(yielder.cancelled, isTrue);
      });

      test('skips yielding when already cancelled', () async {
        token.cancel();

        await yielder.yieldIfNeeded();

        expect(yieldCount, 0);
      });

      test('reflects cancellation triggered during a yield', () async {
        final cancellingYielder = SolverYielder(
          cancellationToken: token,
          yieldInterval: Duration.zero,
          yieldToEventLoop: () async {
            yieldCount++;
            token.cancel();
          },
          elapsed: () => Duration.zero,
        );

        await cancellingYielder.yieldIfNeeded();

        expect(yieldCount, 1);
        expect(cancellingYielder.cancelled, isTrue);
      });
    });
  });
}
