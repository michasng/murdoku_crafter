# Murdoku

Murdoku is a logic puzzle inspired by Sudoku and Cluedo: characters are placed on a crime-scene map so that every clue holds, and the murderer is deduced from the result. The app (making and playing puzzles) is in German; each term lists its German counterpart.

## Puzzle

**Puzzle (German: Rätsel)**:
One complete Murdoku to solve, consisting of a map and a set of characters with clues.
_Avoid_: Level, case

**Valid puzzle (German: Gültiges Rätsel)**:
A puzzle with exactly one solution.

**Map (German: Karte)**:
The crime scene, made up of cells on a grid; it can have any shape.
_Avoid_: Board, grid

**Cell (German: Feld)**:
One position on the map that can hold at most one character.
_Avoid_: Square, tile

**Row (German: Zeile)**:
A horizontal line of cells on the map.

**Column (German: Spalte)**:
A vertical line of cells on the map.

**Area (German: Bereich)**:
A named region of the map, such as a room, that groups cells and shows a colored texture.
_Avoid_: Room, zone

**Area border (German: Bereichsgrenze)**:
A bold grid line between cells of different areas, or along the edge of the map.

**Object (German: Gegenstand)**:
Something shown on the map, such as a chair, plant, carpet, table or door; clues may refer to it. Either occupiable, non-occupiable, or a border object.
_Avoid_: Item, furniture

**Occupiable object (German: Besetzbarer Gegenstand)**:
An object whose cell can still hold a character, such as a chair, carpet or bed.

**Non-occupiable object (German: Nicht besetzbarer Gegenstand)**:
An object that makes its cell unusable for any character, such as a plant, table or shelf.

**Border object (German: Grenzobjekt)**:
An object that sits on an area border instead of a cell, such as a door or window; it cannot be occupied.

**Blocked cell (German: Gesperrtes Feld)**:
A cell in a row or column where another character is already placed, so no further character can be placed there.
_Avoid_: Occupied cell

## People

**Character (German: Figur)**:
A person who must be placed on the map; a character has any number of clues, including none.
_Avoid_: Person, player

**Suspect (German: Verdächtiger)**:
Any character other than the victim.

**Victim (German: Opfer)**:
The character who was killed; placed on the map like any other character; their clue is always that they were alone with the murderer.

**Murderer (German: Mörder)**:
The suspect who ends up alone with the victim in the same area once the puzzle is solved.
_Avoid_: Killer, culprit

## Solving

**Clue (German: Hinweis)**:
A statement about a character's position relative to areas, objects or other characters; every clue must be true in the solution.
_Avoid_: Hint

**Placement (German: Platzierung)**:
Putting a character on a cell.

**Exclusion Mark (German: X-Markierung)**:
A note on a cell recording that no character can be there; it has no effect on correctness.
_Avoid_: Cross, note

**Candidate mark (German: Kandidat)**:
A note on a cell recording that a character might be there; several characters may mark the same cell, and it has no effect on correctness or blocking.
_Avoid_: Pencil mark, guess

**Solution (German: Lösung)**:
The placement of every character, including the victim, such that each row and each column holds at most one character and all clues are true.
_Avoid_: Answer

**Submission (German: Abgabe)**:
Handing in the map with every character placed for checking; a wrong one reports incorrect placements.

**Reveal (German: Auflösung)**:
Showing the murderer once a submission is correct.

## Key terms (German: Schlüsselwörter)

**Beside (German: Neben)**:
Directly adjacent up, down, left or right, and in the same area.
_Avoid_: Next to, diagonal

**In front of (German: Vor)**:
Used with a border object: on any cell touching it (two cells, or one at the edge of the map).

**Direction (German: Himmelsrichtung)**:
The cardinal directions north, south, east and west, alone or combined (e.g. northeast), relative to a referenced character or object. Each one is strict (north is above, east is to the right) and leaves the other axis free unless combined.
_Avoid_: Directly above, directly below

**Only person (German: Einzige Person)**:
No other character shares the described object or condition.

**Alone (German: Allein)**:
The character is the only one in the relevant area.

**Alone with (German: Allein mit)**:
The only characters in the relevant area are the ones named or described.

## Rules

- Each row and each column holds at most one character, the victim included.
- Every clue is a rule, never a hint; the map (areas, objects) is evidence.
- An area may hold any number of characters, including none.
- The area with the victim holds exactly one other character: the murderer.
- The murderer is found last, after the map is solved.
