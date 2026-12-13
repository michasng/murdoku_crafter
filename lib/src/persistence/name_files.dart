import '../domain/index.dart';

const nameFilesDirectory = 'assets/names';

final nameFileInitials = [...suspectInitials.split(''), victimInitial];

String nameFilePath(String initial, Gender gender) {
  final genderSuffix = switch (gender) {
    Gender.man => 'men',
    Gender.woman => 'women',
  };
  return '$nameFilesDirectory/${initial.toLowerCase()}_$genderSuffix.txt';
}
