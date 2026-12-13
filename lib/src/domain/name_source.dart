import 'gender.dart';

abstract interface class NameSource {
  List<String> namesFor(String initial, Gender gender);
}
