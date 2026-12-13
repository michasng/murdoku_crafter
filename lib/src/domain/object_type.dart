import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'grammatical_gender.dart';
import 'object_variant.dart';

const _largeChestFootprint = [
  CellOffset.zero,
  CellOffset(columnDelta: 1, rowDelta: 0),
];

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
    otherVariants: [
      ObjectVariant('poppy'),
      ObjectVariant('pink_tulip'),
      ObjectVariant('lily_of_the_valley'),
      ObjectVariant('cornflower'),
      ObjectVariant('blue_orchid'),
      ObjectVariant('allium'),
      ObjectVariant('azure_bluet'),
      ObjectVariant('orange_tulip'),
      ObjectVariant('white_tulip'),
      ObjectVariant('red_tulip'),
      ObjectVariant('oxeye_daisy'),
    ],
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
    otherVariants: [
      ObjectVariant('rail_east_west'),
      ObjectVariant('rail_north_east'),
      ObjectVariant('rail_north_west'),
      ObjectVariant('rail_south_east'),
      ObjectVariant('rail_south_west'),
    ],
  ),

  /// A bed (occupiable, spanning two adjacent cells: head at the anchor and
  /// foot south in the default orientation).
  bed(
    germanNoun: 'Bett',
    gender: .neuter,
    isOccupiable: true,
    defaultTextureName: 'red_bed_head_south',
    defaultFootprint: [
      CellOffset.zero,
      CellOffset(columnDelta: 0, rowDelta: 1),
    ],
    isRotatable: true,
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
    otherVariants: [ObjectVariant('bookshelf_empty')],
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
    otherVariants: [ObjectVariant('furnace_on')],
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
    otherVariants: [ObjectVariant('sticky_piston')],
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
    otherVariants: [ObjectVariant('redstone_lamp_on')],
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
    otherVariants: [
      ObjectVariant('copper_ore'),
      ObjectVariant('iron_ore'),
      ObjectVariant('gold_ore'),
      ObjectVariant('redstone_ore'),
      ObjectVariant('emerald_ore'),
      ObjectVariant('lapis_ore'),
      ObjectVariant('diamond_ore'),
      ObjectVariant('deepslate_coal_ore'),
      ObjectVariant('deepslate_copper_ore'),
      ObjectVariant('deepslate_iron_ore'),
      ObjectVariant('deepslate_gold_ore'),
      ObjectVariant('deepslate_redstone_ore'),
      ObjectVariant('deepslate_emerald_ore'),
      ObjectVariant('deepslate_lapis_ore'),
      ObjectVariant('deepslate_diamond_ore'),
      ObjectVariant('nether_gold_ore'),
    ],
  ),

  /// A wooden chest (non-occupiable).
  chest(
    germanNoun: 'Holztruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'chest',
    otherVariants: [
      ObjectVariant(
        'large_chest',
        footprint: _largeChestFootprint,
        partTextureNames: ['large_chest_left', 'large_chest_right'],
      ),
    ],
  ),

  /// A Christmas chest (non-occupiable).
  christmasChest(
    germanNoun: 'Weihnachtstruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'christmas_chest',
    otherVariants: [
      ObjectVariant(
        'large_christmas_chest',
        footprint: _largeChestFootprint,
        partTextureNames: [
          'large_christmas_chest_left',
          'large_christmas_chest_right',
        ],
      ),
    ],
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
    this.otherVariants = const [],
    this.isBorderObject = false,
    this.defaultFootprint = const [CellOffset.zero],
    this.isRotatable = false,
  });

  /// The default orientation in which every object's [footprint] is defined.
  static const defaultOrientation = CardinalDirection.south;

  /// The German noun shown in the app, e.g. "Fass".
  final String germanNoun;

  /// The grammatical gender of [germanNoun].
  final GrammaticalGender gender;

  /// Whether a character may stand on a cell holding this object.
  final bool isOccupiable;

  /// The file name, without extension, of the PNG texture of the
  /// [defaultVariant], also its ID.
  final String defaultTextureName;

  /// The variants besides the [defaultVariant], in picker order.
  final List<ObjectVariant> otherVariants;

  /// Whether this object sits on a wall edge instead of inside a cell.
  final bool isBorderObject;

  /// The local cell offsets of each part of the [defaultVariant] in
  /// [defaultOrientation], with index 0 as the anchor cell.
  final List<CellOffset> defaultFootprint;

  /// Whether the user may rotate this object's multi-cell variants; others
  /// always face [defaultOrientation].
  final bool isRotatable;

  /// The variant a newly placed object has unless another is chosen.
  ObjectVariant get defaultVariant =>
      ObjectVariant(defaultTextureName, footprint: defaultFootprint);

  /// Every variant in picker order, starting with the [defaultVariant].
  List<ObjectVariant> get variants => [defaultVariant, ...otherVariants];

  /// The variant of this type with [id], or null if there is none.
  ObjectVariant? variantWithId(String id) =>
      variants.where((variant) => variant.id == id).firstOrNull;

  /// How a cell stores [variant] of this type: null for the [defaultVariant].
  ObjectVariant? storedVariant(ObjectVariant variant) =>
      variant == defaultVariant ? null : variant;
}
