import 'cardinal_direction.dart';
import 'cell_offset.dart';
import 'grammatical_gender.dart';
import 'object_variant.dart';

enum ObjectType {
  cobweb(
    germanNoun: 'Spinnennetz',
    gender: .neuter,
    isOccupiable: true,
    defaultTextureName: 'cobweb',
  ),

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

  mushroom(
    germanNoun: 'Pilz',
    gender: .masculine,
    isOccupiable: true,
    defaultTextureName: 'brown_mushroom',
    otherVariants: [ObjectVariant('red_mushroom')],
  ),

  torch(
    germanNoun: 'Fackel',
    gender: .feminine,
    isOccupiable: true,
    defaultTextureName: 'torch',
  ),

  minecart(
    germanNoun: 'Lore',
    gender: .feminine,
    isOccupiable: true,
    defaultTextureName: 'minecart',
  ),

  boat(
    germanNoun: 'Boot',
    gender: .neuter,
    isOccupiable: true,
    defaultTextureName: 'boat',
  ),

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

  barrel(
    germanNoun: 'Fass',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'barrel',
  ),

  melon(
    germanNoun: 'Melone',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'melon',
  ),

  pumpkin(
    germanNoun: 'Kürbis',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'pumpkin',
    otherVariants: [
      ObjectVariant('carved_pumpkin'),
      ObjectVariant('jack_o_lantern'),
    ],
  ),

  cactus(
    germanNoun: 'Kaktus',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'cactus',
  ),

  cake(
    germanNoun: 'Kuchen',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'cake',
  ),

  bookshelf(
    germanNoun: 'Bücherregal',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'bookshelf',
    otherVariants: [ObjectVariant('bookshelf_empty')],
  ),

  craftingTable(
    germanNoun: 'Werkbank',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'crafting_table',
  ),

  furnace(
    germanNoun: 'Ofen',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'furnace',
    otherVariants: [ObjectVariant('furnace_on')],
  ),

  glowstone(
    germanNoun: 'Leuchtstein',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'glowstone',
  ),

  piston(
    germanNoun: 'Kolben',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'piston',
    otherVariants: [ObjectVariant('sticky_piston')],
  ),

  redstoneBlock(
    germanNoun: 'Redstone-Block',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'redstone_block',
  ),

  redstoneLamp(
    germanNoun: 'Redstone-Lampe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'redstone_lamp',
    otherVariants: [ObjectVariant('redstone_lamp_on')],
  ),

  tnt(
    germanNoun: 'TNT',
    gender: .neuter,
    isOccupiable: false,
    defaultTextureName: 'tnt',
  ),

  goldBlock(
    germanNoun: 'Goldblock',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'gold_block',
  ),

  seaLantern(
    germanNoun: 'Seelaterne',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'sea_lantern',
  ),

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
      ObjectVariant('nether_quartz_ore'),
      ObjectVariant('ancient_debris'),
    ],
  ),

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

  enderChest(
    germanNoun: 'Endertruhe',
    gender: .feminine,
    isOccupiable: false,
    defaultTextureName: 'ender_chest',
  ),

  endPortalFrame(
    germanNoun: 'Endportalrahmen',
    gender: .masculine,
    isOccupiable: false,
    defaultTextureName: 'end_portal_frame',
    otherVariants: [ObjectVariant('end_portal_frame_eye')],
  ),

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

  static const defaultOrientation = CardinalDirection.south;

  static const _largeChestFootprint = [
    CellOffset.zero,
    CellOffset(columnDelta: 1, rowDelta: 0),
  ];

  final String germanNoun;

  final GrammaticalGender gender;

  final bool isOccupiable;

  final String defaultTextureName;

  final List<ObjectVariant> otherVariants;

  final bool isBorderObject;

  final List<CellOffset> defaultFootprint;

  final bool isRotatable;

  ObjectVariant get defaultVariant =>
      ObjectVariant(defaultTextureName, footprint: defaultFootprint);

  List<ObjectVariant> get variants => [defaultVariant, ...otherVariants];

  ObjectVariant? variantWithId(String id) =>
      variants.where((variant) => variant.id == id).firstOrNull;

  ObjectVariant? storedVariant(ObjectVariant variant) =>
      variant == defaultVariant ? null : variant;
}
