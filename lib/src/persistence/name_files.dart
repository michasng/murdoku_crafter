import '../domain/index.dart';

/// The directory of the first-name files inside the assets.
const nameFilesDirectory = 'assets/names';

/// The initials that have first-name files: every suspect's and the
/// victim's.
final nameFileInitials = [...suspectInitials.split(''), victimInitial];

/// The path of the first-name file of [initial] and [gender], e.g.
/// "assets/names/a_men.txt".
String nameFilePath(String initial, Gender gender) {
  final genderSuffix = switch (gender) {
    Gender.man => 'men',
    Gender.woman => 'women',
  };
  return '$nameFilesDirectory/${initial.toLowerCase()}_$genderSuffix.txt';
}
