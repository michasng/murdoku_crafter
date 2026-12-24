import 'package:collection/collection.dart';

import '../../domain/person.dart';

String findPersonName(List<Person> persons, int personId) =>
    persons.firstWhereOrNull((person) => person.id == personId)?.name ?? '?';
