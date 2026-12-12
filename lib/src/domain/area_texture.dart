const _liquidFrameDuration = Duration(milliseconds: 100);
const _magmaFrameDuration = Duration(milliseconds: 400);

/// A tileable texture that fills an area on the map, ordered by material
/// family.
enum AreaTexture {
  oakPlanks('oak_planks'),
  sprucePlanks('spruce_planks'),
  birchPlanks('birch_planks'),
  junglePlanks('jungle_planks'),
  acaciaPlanks('acacia_planks'),
  darkOakPlanks('dark_oak_planks'),
  mangrovePlanks('mangrove_planks'),
  bambooPlanks('bamboo_planks'),
  poplarPlanks('poplar_planks'),
  warpedPlanks('warped_planks'),
  stone('stone'),
  cobblestone('cobblestone'),
  mossyCobblestone('mossy_cobblestone'),
  stoneBricks('stone_bricks'),
  mossyStoneBricks('mossy_stone_bricks'),
  crackedStoneBricks('cracked_stone_bricks'),
  andesite('andesite'),
  diorite('diorite'),
  granite('granite'),
  tuff('tuff'),
  deepslateTop('deepslate_top'),
  deepslateTiles('deepslate_tiles'),
  blackstoneTop('blackstone_top'),
  bricks('bricks'),
  mudBricks('mud_bricks'),
  bedrock('bedrock'),
  grassBlockTopPlains('grass_block_top_plains'),
  grassBlockTopForest('grass_block_top_forest'),
  grassBlockTopDappledForest('grass_block_top_dappled_forest'),
  grassBlockTopJungle('grass_block_top_jungle'),
  grassBlockTopPaleGarden('grass_block_top_pale_garden'),
  grassBlockTopSavanna('grass_block_top_savanna'),
  grassBlockTopSwamp('grass_block_top_swamp'),
  grassBlockTopTaiga('grass_block_top_taiga'),
  waterStill('water_still', frameDuration: _liquidFrameDuration),
  waterStillSwamp('water_still_swamp', frameDuration: _liquidFrameDuration),

  /// Water still tropical.
  waterStillTropical(
    'water_still_tropical',
    frameDuration: _liquidFrameDuration,
  ),
  lavaStill('lava_still', frameDuration: _liquidFrameDuration),
  magma('magma', frameDuration: _magmaFrameDuration),
  dirt('dirt'),
  dirtPathTop('dirt_path_top'),
  mud('mud'),
  clay('clay'),
  gravel('gravel'),
  sand('sand'),
  snow('snow'),
  packedIce('packed_ice'),
  netherrack('netherrack'),
  netherBricks('nether_bricks'),
  crackedNetherBricks('cracked_nether_bricks'),
  soulSand('soul_sand'),
  warpedNylium('warped_nylium'),
  obsidian('obsidian'),
  endStone('end_stone'),
  endStoneBricks('end_stone_bricks'),
  myceliumTop('mycelium_top'),
  sponge('sponge'),
  hayBlockTop('hay_block_top'),
  honeyBlockTop('honey_block_top');

  const AreaTexture(this.assetName, {this.frameDuration});

  /// The file name of the texture image in assets/textures, without extension.
  final String assetName;

  /// How long each frame of an animated spritesheet shows; null for static
  /// textures.
  final Duration? frameDuration;
}
