import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'grammatical_gender.dart';

const _singleCellFootprint = [CellOffset.zero];

/// A kind of object placed on the map.
enum ObjectType {
  /// A cobweb (occupiable).
  cobweb(
    germanNoun: 'Spinnennetz',
    gender: .neuter,
    isOccupiable: true,
    defaultTextureName: 'cobweb',
  ),

  /// A flower (occupiable).
  flower(
    germanNoun: 'Blume',
    gender: .feminine,
    isOccupiable: true,
    defaultTextureName: 'dandelion',
  ),

  /// A torch (occupiable).
  torch(
    germanNoun: 'Fackel',
    gender: .feminine,
    isOccupiable: true,
    defaultTextureName: 'torch',
  ),

  /// A rail (occupiable).
  rail(
    germanNoun: 'Schiene',
    gender: .feminine,
    isOccupiable: true,
    defaultTextureName: 'rail_north_south',
  ),

  /// A bed (occupiable, spanning two adjacent cells: head at the anchor and
  /// foot south in the default orientation).
  bed(
    germanNoun: 'Bett',
    gender: .neuter,
    isOccupiable: true,
    defaultTextureName: 'red_bed_head_south',
    footprint: [CellOffset.zero, CellOffset(columnDelta: 0, rowDelta: 1)],
  ),

  /// A barrel (non-occupiable).
  barrel(
    germanNoun: 'Fass',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'barrel',
  ),

  /// A cactus (non-occupiable).
  cactus(
    germanNoun: 'Kaktus',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'cactus',
  ),

  /// A cake (non-occupiable).
  cake(
    germanNoun: 'Kuchen',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'cake',
  ),

  /// A bookshelf (non-occupiable).
  bookshelf(
    germanNoun: 'Bücherregal',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'bookshelf',
  ),

  /// A crafting table (non-occupiable).
  craftingTable(
    germanNoun: 'Werkbank',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'crafting_table',
  ),

  /// A furnace (non-occupiable).
  furnace(
    germanNoun: 'Ofen',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'furnace',
  ),

  /// A glowstone (non-occupiable).
  glowstone(
    germanNoun: 'Leuchtstein',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'glowstone',
  ),

  /// A piston (non-occupiable).
  piston(
    germanNoun: 'Kolben',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'piston',
  ),

  /// A redstone block (non-occupiable).
  redstoneBlock(
    germanNoun: 'Redstone-Block',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'redstone_block',
  ),

  /// A redstone lamp (non-occupiable).
  redstoneLamp(
    germanNoun: 'Redstone-Lampe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'redstone_lamp',
  ),

  /// A TNT block (non-occupiable).
  tnt(
    germanNoun: 'TNT',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'tnt',
  ),

  /// An ore (non-occupiable).
  ore(
    germanNoun: 'Erz',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'coal_ore',
  ),

  /// A wooden chest (non-occupiable).
  chest(
    germanNoun: 'Holztruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'chest',
  ),

  /// A Christmas chest (non-occupiable).
  christmasChest(
    germanNoun: 'Weihnachtstruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'christmas_chest',
  ),

  /// An ender chest (non-occupiable).
  enderChest(
    germanNoun: 'Endertruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'ender_chest',
  ),

  /// A window (border object sitting on a wall, non-occupiable).
  window(
    germanNoun: 'Fenster',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'window_horizontal',
    isBorderObject: true,
  );

  const ObjectType({
    required this.germanNoun,
    required this.gender,
    required this.isOccupiable,
    required this.defaultTextureName,
    this.isBorderObject = false,
    this.footprint = _singleCellFootprint,
  });

  /// The default orientation in which every object's [footprint] is defined.
  static const defaultOrientation = CardinalDirection.south;

  /// The German noun shown in the app, e.g. "Fass".
  final String germanNoun;

  /// The grammatical gender of [germanNoun].
  final GrammaticalGender gender;

  /// Whether a character may stand on a cell holding this object.
  final bool isOccupiable;

  /// The file name, without extension, of the PNG texture shown for this
  /// object type unless a more specific one applies.
  final String defaultTextureName;

  /// Whether this object sits on a wall edge instead of inside a cell.
  final bool isBorderObject;

  /// The local cell offsets of each part in [defaultOrientation], with index 0
  /// as the anchor cell.
  final List<CellOffset> footprint;

  /// Whether this object spans more than one cell.
  bool get isMultiCell => footprint.length > 1;
}
