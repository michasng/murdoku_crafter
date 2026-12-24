import 'person.dart';

String formatPersonName(Person person) => person.clue.conditions.isEmpty
    ? '${person.name} (${person.gender.pronoun})'
    : person.name;
