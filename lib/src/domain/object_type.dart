import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'grammatical_gender.dart';

const _singleCellFootprint = [CellOffset.zero];

/// A kind of object placed on the map.
enum ObjectType {
  /// A chair (occupiable).
  chair(
    germanNoun: 'Stuhl',
    gender: .masculine,
    isOccupiable: true,
    hasConnectedTextures: false,
  ),

  /// A carpet (occupiable, with connected textures).
  carpet(
    germanNoun: 'Teppich',
    gender: .masculine,
    isOccupiable: true,
    hasConnectedTextures: true,
  ),

  /// A table (non-occupiable, with connected textures).
  table(
    germanNoun: 'Tisch',
    gender: .masculine,
    isOccupiable: false,
    hasConnectedTextures: true,
  ),

  /// A plant (non-occupiable).
  plant(
    germanNoun: 'Pflanze',
    gender: .feminine,
    isOccupiable: false,
    hasConnectedTextures: false,
  ),

  /// A shelf (non-occupiable).
  shelf(
    germanNoun: 'Regal',
    gender: .neuter,
    isOccupiable: false,
    hasConnectedTextures: false,
  ),

  /// A bed (occupiable, spanning two adjacent cells: head at the anchor and
  /// foot south in the default orientation).
  bed(
    germanNoun: 'Bett',
    gender: .neuter,
    isOccupiable: true,
    hasConnectedTextures: false,
    footprint: [CellOffset.zero, CellOffset(columnDelta: 0, rowDelta: 1)],
  ),

  /// A window (border object sitting on a wall, non-occupiable).
  window(
    germanNoun: 'Fenster',
    gender: .neuter,
    isOccupiable: false,
    hasConnectedTextures: false,
    isBorderObject: true,
  ),

  /// A door (border object sitting on a wall, non-occupiable).
  door(
    germanNoun: 'Tür',
    gender: .feminine,
    isOccupiable: false,
    hasConnectedTextures: false,
    isBorderObject: true,
  );

  const ObjectType({
    required this.germanNoun,
    required this.gender,
    required this.isOccupiable,
    required this.hasConnectedTextures,
    this.isBorderObject = false,
    this.footprint = _singleCellFootprint,
  });

  /// The default orientation in which every object's [footprint] is defined.
  static const defaultOrientation = CardinalDirection.south;

  /// The German noun shown in the app, e.g. "Stuhl".
  final String germanNoun;

  /// The grammatical gender of [germanNoun].
  final GrammaticalGender gender;

  /// Whether a character may stand on a cell holding this object.
  final bool isOccupiable;

  /// Whether neighboring cells holding this object type are drawn as one
  /// continuous surface.
  final bool hasConnectedTextures;

  /// Whether this object sits on a wall edge instead of inside a cell.
  final bool isBorderObject;

  /// The local cell offsets of each part in [defaultOrientation], with index 0
  /// as the anchor cell.
  final List<CellOffset> footprint;

  /// Whether this object spans more than one cell.
  bool get isMultiCell => footprint.length > 1;
}
