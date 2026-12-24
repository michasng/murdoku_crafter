# Murdoku

Murdoku is a logic puzzle inspired by Sudoku and Cluedo: persons are placed on a crime-scene grid so that every clue holds, and the murderer is deduced from the result. The app (making and playing puzzles) is in German; each term lists its German counterpart.

## Puzzle

**Puzzle (German: Rätsel)**:
One complete Murdoku to solve, consisting of a grid and a set of persons with clues.
_Avoid_: Level, case

**Valid puzzle (German: Gültiges Rätsel)**:
A puzzle with exactly one solution.

**Grid (German: Raster)**:
The crime scene: a rectangle of cells. Its areas can form any shape within it.
_Avoid_: Board, map, Karte

**Cell (German: Feld)**:
Any position on the grid. It may belong to an area; only then can it hold a person, at most one.
_Avoid_: Square, tile

**Row (German: Zeile)**:
A horizontal line of cells on the grid; a vertical edge object belongs to the row it spans, while a horizontal edge object belongs to no row.

**Column (German: Spalte)**:
A vertical line of cells on the grid; a horizontal edge object belongs to the column it spans, while a vertical edge object belongs to no column.

**Area definition (German: Bereichsdefinition)**:
A reusable area palette entry defining a name, texture and grammatical gender; painting it on the grid creates one or more areas.
_Avoid_: Area type, area template, room definition, Raumdefinition

**Area (German: Bereich)**:
A connected region of cells sharing the same area definition; it may represent a place inside or outside, such as a kitchen or a forest. Multiple areas with the same area definition are numbered on the grid.
_Avoid_: Room, zone, Raum

**Area edge (German: Rand eines Bereichs)**:
Any side of a cell in an area that does not border another cell of the same area, including sides on the edge of the grid.
_Avoid_: Wall, room border, Wand, Raumgrenze

**Area corner (German: Ecke eines Bereichs)**:
A cell with area edges on at least two perpendicular sides.

**Edge of the grid (German: Rand des Rasters)**:
One of the four sides of the grid, whether or not its cells belong to an area.

**Corner of the grid (German: Ecke des Rasters)**:
One of the four corner cells of the grid, whether or not it belongs to an area.

**Object (German: Objekt)**:
Something shown on the grid, such as a flower, rail, chest, furnace or window; clues may refer to it. Either occupiable, non-occupiable, or an edge object.
_Avoid_: Item, furniture, Gegenstand

**Occupiable object (German: Besetzbares Objekt)**:
An object whose cell can still hold a person, such as a flower, rail or bed.

**Non-occupiable object (German: Nicht besetzbares Objekt)**:
An object that makes its cell unusable for any person, such as a chest, furnace or ore.

**Edge object (German: Randobjekt)**:
An object that sits on an area edge instead of a cell, such as a window; it cannot be occupied.
_Avoid_: Border object, Grenzobjekt

**Multi-cell object (German: Mehrfeld-Objekt)**:
An object that spans multiple adjacent cells in one area, such as a bed or a large chest. Placed and erased as a whole, and treated as one object by clues.

**Object variant (German: Objekt-Variante)**:
A purely visual alternative appearance (and, for large chests, footprint) of an object type, such as different ores or rail directions. Never distinguished by clues.

**Blocked cell (German: Blockiertes Feld)**:
A cell in a row or column where another person is already placed, so no further person can be placed there.
_Avoid_: Occupied cell, Gesperrtes Feld

## People

**Person (German: Person)**:
Someone who must be placed on the grid; a person has exactly one clue and exactly one gender, chosen randomly when the person is created.
_Avoid_: Character, figure, player

**Skin (German: Skin)**:
The pixel-art image of a person, identified by its file name; shown as a square cutout of its top in menus and print, and in full when the person stands on the grid. A person without a skin (old puzzles) wears the Steve skin.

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
The person who was killed; placed on the grid like any other person; their clue is fixed to the single condition "allein mit einem Verdächtigen", written "allein mit der Person, die den Mord begangen hat".

**Murderer (German: Mörder)**:
The suspect who ends up alone with the victim in the same area once the puzzle is solved.
_Avoid_: Killer, culprit

## Solving

**Clue (German: Hinweis)**:
Everything known about a person's position: any number of conditions, all of which must be true in the solution. A new person's clue has no conditions.
_Avoid_: Hint

**Condition (German: Bedingung)**:
One independent statement in a clue about the person's position relative to areas, objects, area edges or other persons; it may be unique and/or negated. Some conditions refer to several objects, areas or persons: where only one of them can apply at a time, one of them must hold ("auf einer Blume oder einer Schiene"); otherwise all of them ("neben einer Holztruhe und einem Ofen"). Negated, none of them may hold ("nicht neben einer Holztruhe oder einem Ofen"); a negated "allein mit" is the plain opposite of its affirmative statement. Some conditions can never be unique or never be negated.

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
Handing in the grid with every person placed for checking; a wrong one reports incorrect placements.

**Solution path (German: Lösungsweg)**:
The ordered solution steps that lead from the empty grid to the solution, containing only steps that a later step relies on.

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
Used with an edge object: on any cell touching it (two cells, or one where the other side is outside the grid or has no area).

**Direction (German: Himmelsrichtung)**:
The cardinal directions north, south, east and west, alone or combined (e.g. northeast), relative to one referenced person, suspect or object. Each one is strict (north is above, east is to the right) and leaves the other axis free unless combined. A person on a multi-cell object is not in any direction of that same object. Because an edge object sits on an area edge rather than inside a cell, every cell on one side of that edge is strictly in that direction from it (including cells directly in front of it).
_Avoid_: Directly above, directly below

**Unique (German: Einzigartig)**:
No other person meets the same condition; written "die einzige Person ...".
_Avoid_: Only person

**Alone (German: Allein)**:
No other person is in the person's area. Unless the person is "alone with" other persons, in which case there are no additional persons that are not mentioned.

**Not (German: Nicht)**:
Negates one condition, e.g. "nicht auf einer Blume oder einer Schiene".

**A suspect (German: Ein Verdächtiger)**:
Stands in for a named person in a clue: holds if it holds for at least one suspect other than the person themself.

**A man / A woman (German: Ein Mann / Eine Frau)**:
Stands in for a named person in a clue: holds for at least one other person of that gender, the victim included.

## App

**Group (German: Gruppe)**:
A named collection of **Puzzles** shown as a single entry at the top level of the puzzle menu; a puzzle belongs to at most one group, and groups cannot contain other groups.
_Avoid_: Folder, directory, Ordner, Verzeichnis

**Color scheme (German: Farbschema)**:
A predefined pastel set of colors used to theme the app or an individual puzzle.
_Avoid_: Palette, theme, Farbpalette

**Selection Preview (German: Auswahl-Vorschau)**:
The badge over the grid in the editor and play screens showing the image and name of the selected tool — an area, an object, a person or the eraser.

**Cursor preview (German: Cursor-Vorschau)**:
The semi-transparent image on the grid at the hovered cell, showing exactly what a click would add or remove — the selected area, object, person or mark, or whatever the eraser would erase. Never shown when a click would change nothing.
_Avoid_: Ghost, hover preview

**Solution preview (German: Lösungsvorschau)**:
Live solver feedback in the editor showing each person's deduced placement, blocked cells, candidate marks, and clue diagnostics while editing.
_Avoid_: Editor preview

**Print preview (German: Druckvorschau)**:
An in-app preview of the A4 pages to be printed for the selected puzzles, shown before confirming or canceling a print.

**Help (German: Hilfe)**:
An in-app reference of printable A4 pages explaining Murdoku's rules.

**Object legend (German: Objektlegende)**:
The key printed beside the grid on a puzzle sheet, grouping the grid's occupiable and non-occupiable objects with their used object variants and German names.

**Sketch grid (German: Skizzenraster)**:
A minimal grayscale version of the grid without textures, area names, or row and column numbers, showing area edges, and hinting at objects, used for paper note-taking.
_Avoid_: Sketch map, Skizzenkarte, scratch grid, sketch pad

**Unreadable puzzle (German: Unlesbares Rätsel)**:
A saved **Puzzle** that cannot be opened as-is, either because it uses an outdated or unsupported format or because its saved data is broken.
_Avoid_: Invalid puzzle, Ungültiges Rätsel, corrupted puzzle

## Rules

- Each row and each column holds at most one person, the victim included.
- Every clue is a rule, never a hint; the grid (areas, objects) is evidence.
- An area may hold any number of persons, including none.
- No person can be beside another person, since neighboring cells share a row or column; "beside" only ever refers to objects.
- Clues refer to objects by type only: "an ore" means any ore on the grid, regardless of variant.
- The area with the victim holds exactly one other person: the murderer.
- The murderer is found last, after the grid is solved.
