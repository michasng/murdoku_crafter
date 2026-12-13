import 'package:murdoku_crafter/src/domain/index.dart';

/// A [NameSource] with a small hand-written pool for every initial of the
/// game and both genders.
final class NameSourceFake implements NameSource {
  /// Creates the fake.
  const NameSourceFake();

  @override
  List<String> namesFor(String initial, Gender gender) => switch (gender) {
    Gender.man => _menByInitial[initial] ?? const [],
    Gender.woman => _womenByInitial[initial] ?? const [],
  };
}

const _menByInitial = {
  'A': ['Anton', 'Albert', 'Arne', 'Axel', 'Armin'],
  'B': ['Bernd', 'Bruno', 'Boris', 'Benno', 'Bastian'],
  'C': ['Chris', 'Carl', 'Conrad', 'Clemens', 'Christoph'],
  'D': ['Dieter', 'David', 'Dirk', 'Daniel', 'Detlef'],
  'E': ['Emil', 'Egon', 'Erik', 'Ernst', 'Elias'],
  'F': ['Franz', 'Fritz', 'Felix', 'Florian', 'Ferdinand'],
  'G': ['Gustav', 'Günter', 'Georg', 'Gerd', 'Gregor'],
  'H': ['Heinz', 'Hans', 'Holger', 'Hugo', 'Henrik'],
  'I': ['Ingo', 'Igor', 'Ivo', 'Ingolf', 'Immanuel'],
  'J': ['Jürgen', 'Jonas', 'Jan', 'Jakob', 'Joachim'],
  'K': ['Klaus', 'Kurt', 'Karl', 'Konrad', 'Kai'],
  'O': ['Otto', 'Oskar', 'Oliver', 'Olaf', 'Ole'],
};

const _womenByInitial = {
  'A': ['Anna', 'Alma', 'Amelie', 'Agnes', 'Antje'],
  'B': ['Berta', 'Bianka', 'Birgit', 'Bettina', 'Brigitte'],
  'C': ['Clara', 'Charlotte', 'Christa', 'Cornelia', 'Carina'],
  'D': ['Dora', 'Dagmar', 'Doris', 'Denise', 'Diana'],
  'E': ['Erna', 'Elke', 'Emma', 'Edith', 'Eva'],
  'F': ['Frieda', 'Frauke', 'Franziska', 'Fiona', 'Friederike'],
  'G': ['Greta', 'Gisela', 'Gabi', 'Gudrun', 'Grete'],
  'H': ['Helga', 'Hanna', 'Heike', 'Hilde', 'Helene'],
  'I': ['Ines', 'Ilse', 'Irene', 'Isabel', 'Iris'],
  'J': ['Jutta', 'Johanna', 'Julia', 'Jana', 'Jasmin'],
  'K': ['Karin', 'Katja', 'Klara', 'Kerstin', 'Katharina'],
  'O': ['Olga', 'Olivia', 'Ottilie', 'Oda', 'Ortrud'],
};
