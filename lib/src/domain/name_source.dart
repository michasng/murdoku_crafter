import 'gender.dart';

/// Provides the first names of a gender for a name initial.
abstract interface class NameSource {
  /// The first names of [gender] starting with [initial].
  List<String> namesFor(String initial, Gender gender);
}
