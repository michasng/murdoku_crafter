const _liquidFrameDuration = Duration(milliseconds: 100);
const _magmaFrameDuration = Duration(milliseconds: 400);

/// A tileable texture that fills a room on the map, ordered by material
/// family.
enum RoomTexture {
  bretterEiche('bretter_eiche'),
  bretterFichte('bretter_fichte'),
  bretterBirke('bretter_birke'),
  bretterTropen('bretter_tropen'),
  bretterAkazie('bretter_akazie'),
  bretterSchwarzeiche('bretter_schwarzeiche'),
  bretterMangrove('bretter_mangrove'),
  bretterBambus('bretter_bambus'),
  bretterPappel('bretter_pappel'),
  bretterWirr('bretter_wirr'),
  stein('stein'),
  bruchstein('bruchstein'),
  bruchsteinBemoost('bruchstein_bemoost'),
  steinziegel('steinziegel'),
  steinziegelBemoost('steinziegel_bemoost'),
  steinziegelRissig('steinziegel_rissig'),
  andesit('andesit'),
  diorit('diorit'),
  granit('granit'),
  tuff('tuff'),
  tiefenschiefer('tiefenschiefer'),
  tiefenschieferfliesen('tiefenschieferfliesen'),
  schwarzstein('schwarzstein'),
  ziegel('ziegel'),
  lehmziegel('lehmziegel'),
  grundgestein('grundgestein'),
  grasEbene('gras_ebene'),
  grasWald('gras_wald'),
  grasLichterWald('gras_lichter_wald'),
  grasDschungel('gras_dschungel'),
  grasBleicherGarten('gras_bleicher_garten'),
  grasSavanne('gras_savanne'),
  grasSumpf('gras_sumpf'),
  grasTaiga('gras_taiga'),
  wasser('wasser', frameDuration: _liquidFrameDuration),
  wasserSumpf('wasser_sumpf', frameDuration: _liquidFrameDuration),

  wasserTropen('wasser_tropen', frameDuration: _liquidFrameDuration),
  lava('lava', frameDuration: _liquidFrameDuration),
  magma('magma', frameDuration: _magmaFrameDuration),
  erde('erde'),
  trampelpfad('trampelpfad'),
  schlamm('schlamm'),
  ton('ton'),
  kies('kies'),
  sand('sand'),
  schnee('schnee'),
  packeis('packeis'),
  netherrack('netherrack'),
  netherziegel('netherziegel'),
  netherziegelRissig('netherziegel_rissig'),
  seelensand('seelensand'),
  wirrnylium('wirrnylium'),
  obsidian('obsidian'),
  endstein('endstein'),
  endsteinziegel('endsteinziegel'),
  myzel('myzel'),
  schwamm('schwamm'),
  heuballen('heuballen'),
  honig('honig');

  /// The texture used for new rooms and as fallback for unknown IDs.
  static const defaultTexture = grasWald;

  const RoomTexture(this.assetName, {this.frameDuration});

  /// The file name of the texture image in assets/rooms, without extension.
  final String assetName;

  /// How long each frame of an animated spritesheet shows; null for static
  /// textures.
  final Duration? frameDuration;
}
