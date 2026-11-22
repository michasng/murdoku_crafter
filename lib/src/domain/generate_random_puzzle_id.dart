import 'dart:math';

const _chunkCount = 4;
const _chunkLimit = 0x10000;
const _hexadecimalRadix = 16;
const _chunkDigitCount = 4;

/// A new random puzzle ID of 16 hexadecimal digits drawn from [random].
String generateRandomPuzzleId(Random random) => [
  for (var chunk = 0; chunk < _chunkCount; chunk++)
    random
        .nextInt(_chunkLimit)
        .toRadixString(_hexadecimalRadix)
        .padLeft(_chunkDigitCount, '0'),
].join();
