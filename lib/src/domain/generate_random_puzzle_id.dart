import 'dart:math';

String generateRandomPuzzleId(Random random) {
  const chunkCount = 4;
  const chunkLimit = 0x10000;
  const chunkDigitCount = 4;
  return [
    for (var chunk = 0; chunk < chunkCount; chunk++)
      random
          .nextInt(chunkLimit)
          .toRadixString(16)
          .padLeft(chunkDigitCount, '0'),
  ].join();
}
