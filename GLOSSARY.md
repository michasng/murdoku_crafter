# Murdoku

Murdoku is a logic puzzle inspired by Sudoku and Cluedo: persons are placed on a crime-scene map so that every clue holds, and the murderer is deduced from the result. The app (making and playing puzzles) is in German; each term lists its German counterpart.

## Puzzle

**Puzzle (German: Rätsel)**:
One complete Murdoku to solve, consisting of a map and a set of persons with clues.
_Avoid_: Level, case

**Valid puzzle (German: Gültiges Rätsel)**:
A puzzle with exactly one solution.

**Map (German: Karte)**:
The crime scene, made up of cells on a grid; it can have any shape.
_Avoid_: Board, grid

**Cell (German: Feld)**:
One position on the map that can hold at most one person.
_Avoid_: Square, tile

**Row (German: Zeile)**:
A horizontal line of cells on the map; a vertical border object belongs to the row it spans, while a horizontal border object belongs to no row.

**Column (German: Spalte)**:
A vertical line of cells on the map; a horizontal border object belongs to the column it spans, while a vertical border object belongs to no column.

**Area (German: Bereich)**:
A named region of the map, such as a room, that groups cells and shows a colored texture.
_Avoid_: Room, zone

**Area border (German: Bereichsgrenze)**:
A bold grid line between cells of different areas, or along the edge of the map.

**Object (German: Objekt)**:
Something shown on the map, such as a chair, plant, carpet, table or door; clues may refer to it. Either occupiable, non-occupiable, or a border object.
_Avoid_: Item, furniture, Gegenstand

**Occupiable object (German: Besetzbares Objekt)**:
An object whose cell can still hold a person, such as a chair, carpet or bed.

**Non-occupiable object (German: Nicht besetzbares Objekt)**:
An object that makes its cell unusable for any person, such as a plant, table or shelf.

**Border object (German: Grenzobjekt)**:
An object that sits on an area border instead of a cell, such as a door or window; it cannot be occupied.

**Multi-cell object (German: Mehrfeld-Objekt)**:
An object that spans multiple adjacent cells in one area, such as a bed. Placed and erased as a whole, and treated as one object by clues.

**Connected textures (German: Verbundene Texturen)**:
A purely visual behavior of some object types: the texture shown on a cell is chosen by how its same-type neighbors sit — direct neighbors connect their shared sides, and a diagonal joins the shared corner only when both adjacent sides also connect, never on its own. Within an area the cells read as one continuous surface; walls (area borders) interrupt it. Never part of the puzzle logic.

**Blocked cell (German: Gesperrtes Feld)**:
A cell in a row or column where another person is already placed, so no further person can be placed there.
_Avoid_: Occupied cell

## People

**Person (German: Person)**:
Someone who must be placed on the map; a person has exactly one clue and exactly one gender, chosen randomly when the person is created.
_Avoid_: Character, figure, player

**Avatar (German: Avatar)**:
The picture representing a person.

**Gender (German: Geschlecht)**:
Whether a person is a man or a woman; the victim has one too. Re-rolling a person flips it and picks a new name of the new gender.

**Man (German: Mann)**:
A person of the male gender, referred to by the pronoun "he (Er)".

**Woman (German: Frau)**:
A person of the female gender, referred to by the pronoun "she (Sie)".

**Pronoun (German: Pronomen)**:
"he (Er)" or "she (Sie)", stating a person's gender.

**Suspect (German: Verdächtiger)**:
Any person other than the victim.

**Victim (German: Opfer)**:
The person who was killed; placed on the map like any other person; their clue is fixed to the single condition "allein mit einem Verdächtigen", written "allein mit dem Mörder".

**Murderer (German: Mörder)**:
The suspect who ends up alone with the victim in the same area once the puzzle is solved.
_Avoid_: Killer, culprit

## Solving

**Clue (German: Hinweis)**:
Everything known about a person's position: any number of conditions, all of which must be true in the solution. A new person's clue has no conditions.
_Avoid_: Hint

**Condition (German: Bedingung)**:
One independent statement in a clue about the person's position relative to areas, objects, walls or other persons; it may be unique and/or negated. Some conditions refer to several objects, areas or persons: where only one of them can apply at a time, one of them must hold ("auf einem Stuhl oder einem Teppich"); otherwise all of them ("neben einem Tisch und einer Pflanze"). Negated, none of them may hold ("nicht neben einem Tisch oder einer Pflanze"); a negated "allein mit" is the plain opposite of its affirmative statement. Some conditions can never be unique or never be negated.

**Placement (German: Platzierung)**:
Putting a person on a cell.

**Exclusion Mark (German: Ausschluss)**:
A note on a cell recording that no person can be there, as deduced from the clues; a blocked cell needs no exclusion mark. It has no effect on correctness.
_Avoid_: Cross, note

**Candidate mark (German: Kandidat)**:
A note on a cell recording that a person might be there; several persons may mark the same cell, and it has no effect on correctness or blocking.
_Avoid_: Pencil mark, guess

**Solution (German: Lösung)**:
The placement of every person, including the victim, such that each row and each column holds at most one person and all clues are true.
_Avoid_: Answer

**Submission (German: Abgabe)**:
Handing in the map with every person placed for checking; a wrong one reports incorrect placements.

**Solution path (German: Lösungsweg)**:
The ordered solution steps that lead from the empty map to the solution, containing only steps that a later step relies on.

**Solution step (German: Lösungsschritt)**:
One deduction, placement or assumption in the solution path.
_Avoid_: Move

**Reveal (German: Auflösung)**:
Showing the murderer once a submission is correct.

## Key terms (German: Schlüsselwörter)

**Beside (German: Neben)**:
Directly adjacent up, down, left or right, and in the same area. A person on a multi-cell object is not beside that same object.
_Avoid_: Next to, diagonal

**In front of (German: Vor)**:
Used with a border object: on any cell touching it (two cells, or one at the edge of the map).

**Direction (German: Himmelsrichtung)**:
The cardinal directions north, south, east and west, alone or combined (e.g. northeast), relative to one referenced person, suspect or object. Each one is strict (north is above, east is to the right) and leaves the other axis free unless combined. A person on a multi-cell object is not in any direction of that same object. Because a border object sits on a wall rather than inside a cell, every cell on one side of that wall is strictly in that direction from it (including cells directly in front of it).
_Avoid_: Directly above, directly below

**Unique (German: Einzigartig)**:
No other person meets the same condition; written "die einzige Person ...".
_Avoid_: Only person

**Alone (German: Allein)**:
No other person is in the person's area. Unless the person is "alone with" other persons, in which case there are no additional persons that are not mentioned.

**Wall (German: Wand)**:
Any area border, including the edge of the map.

**Corner (German: Ecke)**:
A cell with walls on at least two perpendicular sides.

**Not (German: Nicht)**:
Negates one condition, e.g. "nicht auf einem Stuhl oder einem Teppich".

**A suspect (German: Ein Verdächtiger)**:
Stands in for a named person in a clue: holds if it holds for at least one suspect other than the person themself.

**A man / A woman (German: Ein Mann / Eine Frau)**:
Stands in for a named person in a clue: holds for at least one other person of that gender, the victim included.

## App

**Selection Preview (German: Auswahl-Vorschau)**:
The badge over the map in the editor and play screens showing the image and name of the selected tool — an area, an object, a person or the eraser.

**Cursor preview (German: Cursor-Vorschau)**:
The semi-transparent image on the map at the hovered cell, showing exactly what a click would add or remove — the selected area, object, person or mark, or whatever the eraser would erase. Never shown when a click would change nothing.
_Avoid_: Ghost, hover preview

## Rules

- Each row and each column holds at most one person, the victim included.
- Every clue is a rule, never a hint; the map (areas, objects) is evidence.
- An area may hold any number of persons, including none.
- No person can be beside another person, since neighboring cells share a row or column; "beside" only ever refers to objects.
- Clues refer to objects by type only: "a plant" means any plant on the map.
- The area with the victim holds exactly one other person: the murderer.
- The murderer is found last, after the map is solved.
