const _liquidFrameDuration = Duration(milliseconds: 100);
const _magmaFrameDuration = Duration(milliseconds: 400);

/// A tileable texture that fills an area on the map, ordered by material
/// family.
enum AreaTexture {
  //
  /// Oak planks.
  oakPlanks('oak_planks'),

  /// Spruce planks.
  sprucePlanks('spruce_planks'),

  /// Birch planks.
  birchPlanks('birch_planks'),

  /// Jungle planks.
  junglePlanks('jungle_planks'),

  /// Acacia planks.
  acaciaPlanks('acacia_planks'),

  /// Dark oak planks.
  darkOakPlanks('dark_oak_planks'),

  /// Mangrove planks.
  mangrovePlanks('mangrove_planks'),

  /// Bamboo planks.
  bambooPlanks('bamboo_planks'),

  /// Poplar planks.
  poplarPlanks('poplar_planks'),

  /// Warped planks.
  warpedPlanks('warped_planks'),

  //
  /// Stone.
  stone('stone'),

  /// Cobblestone.
  cobblestone('cobblestone'),

  /// Mossy cobblestone.
  mossyCobblestone('mossy_cobblestone'),

  /// Stone bricks.
  stoneBricks('stone_bricks'),

  /// Mossy stone bricks.
  mossyStoneBricks('mossy_stone_bricks'),

  /// Cracked stone bricks.
  crackedStoneBricks('cracked_stone_bricks'),

  /// Andesite.
  andesite('andesite'),

  /// Diorite.
  diorite('diorite'),

  /// Granite.
  granite('granite'),

  /// Tuff.
  tuff('tuff'),

  /// Deepslate top.
  deepslateTop('deepslate_top'),

  /// Deepslate tiles.
  deepslateTiles('deepslate_tiles'),

  /// Blackstone top.
  blackstoneTop('blackstone_top'),

  /// Bricks.
  bricks('bricks'),

  /// Mud bricks.
  mudBricks('mud_bricks'),

  /// Bedrock.
  bedrock('bedrock'),

  //
  /// Grass block top plains.
  grassBlockTopPlains('grass_block_top_plains'),

  /// Grass block top forest.
  grassBlockTopForest('grass_block_top_forest'),

  /// Grass block top dappled forest.
  grassBlockTopDappledForest('grass_block_top_dappled_forest'),

  /// Grass block top jungle.
  grassBlockTopJungle('grass_block_top_jungle'),

  /// Grass block top pale garden.
  grassBlockTopPaleGarden('grass_block_top_pale_garden'),

  /// Grass block top savanna.
  grassBlockTopSavanna('grass_block_top_savanna'),

  /// Grass block top swamp.
  grassBlockTopSwamp('grass_block_top_swamp'),

  /// Grass block top taiga.
  grassBlockTopTaiga('grass_block_top_taiga'),

  //
  /// Water still.
  waterStill('water_still', frameDuration: _liquidFrameDuration),

  /// Water still swamp.
  waterStillSwamp('water_still_swamp', frameDuration: _liquidFrameDuration),

  /// Water still tropical.
  waterStillTropical(
    'water_still_tropical',
    frameDuration: _liquidFrameDuration,
  ),

  /// Lava still.
  lavaStill('lava_still', frameDuration: _liquidFrameDuration),

  /// Magma.
  magma('magma', frameDuration: _magmaFrameDuration),

  //
  /// Dirt.
  dirt('dirt'),

  /// Dirt path top.
  dirtPathTop('dirt_path_top'),

  /// Mud.
  mud('mud'),

  /// Clay.
  clay('clay'),

  /// Gravel.
  gravel('gravel'),

  /// Sand.
  sand('sand'),

  /// Snow.
  snow('snow'),

  /// Packed ice.
  packedIce('packed_ice'),

  //
  /// Netherrack.
  netherrack('netherrack'),

  /// Nether bricks.
  netherBricks('nether_bricks'),

  /// Cracked nether bricks.
  crackedNetherBricks('cracked_nether_bricks'),

  /// Soul sand.
  soulSand('soul_sand'),

  /// Warped nylium.
  warpedNylium('warped_nylium'),

  /// Obsidian.
  obsidian('obsidian'),

  /// End stone.
  endStone('end_stone'),

  /// End stone bricks.
  endStoneBricks('end_stone_bricks'),

  /// Mycelium.
  myceliumTop('mycelium_top'),

  /// Sponge.
  sponge('sponge'),

  /// Hay block top.
  hayBlockTop('hay_block_top'),

  /// Honey block top.
  honeyBlockTop('honey_block_top');

  const AreaTexture(this.assetName, {this.frameDuration});

  /// The file name of the texture image in assets/textures, without extension.
  final String assetName;

  /// How long each frame of an animated spritesheet shows; null for static
  /// textures.
  final Duration? frameDuration;
}
