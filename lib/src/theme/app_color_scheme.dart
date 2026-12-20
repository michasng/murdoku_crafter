import 'package:material_ui/material_ui.dart';

enum AppColorScheme {
  dustyRoseCream(
    displayName: 'Altrosa-Creme',
    background: Color(0xFFF5ECE6),
    surface: Color(0xFFFFFAF7),
    text: Color(0xFF4B3A3D),
    primary: Color(0xFFA85C70),
    secondary: Color(0xFFF0D2D9),
    destructive: Color(0xFFA3403B),
  ),

  cherryMint(
    displayName: 'Kirsch-Minze',
    background: Color(0xFFF3F6F3),
    surface: Color(0xFFFCFEFC),
    text: Color(0xFF3A2B31),
    primary: Color(0xFFB54A63),
    secondary: Color(0xFFC5E6D6),
    destructive: Color(0xFFA83542),
  ),

  coralSky(
    displayName: 'Koralle-Himmel',
    background: Color(0xFFEEF3F7),
    surface: Color(0xFFFAFDFE),
    text: Color(0xFF313946),
    primary: Color(0xFFC96052),
    secondary: Color(0xFFC6DFF5),
    destructive: Color(0xFFA83842),
  ),

  terracottaSand(
    displayName: 'Terrakotta-Sand',
    background: Color(0xFFF3E8D6),
    surface: Color(0xFFFFFAF2),
    text: Color(0xFF4A3B36),
    primary: Color(0xFFB85C3C),
    secondary: Color(0xFFF3CDB5),
    destructive: Color(0xFFA93F45),
  ),

  apricotLavender(
    displayName: 'Aprikose-Lavendel',
    background: Color(0xFFF3EFF7),
    surface: Color(0xFFFCF9FE),
    text: Color(0xFF3E3342),
    primary: Color(0xFFC4733B),
    secondary: Color(0xFFDFD1F0),
    destructive: Color(0xFFA93F48),
  ),

  honeyCocoa(
    displayName: 'Honig-Kakao',
    background: Color(0xFFF6EBD9),
    surface: Color(0xFFFFFBF3),
    text: Color(0xFF4A3B36),
    primary: Color(0xFF9C6224),
    secondary: Color(0xFFF6DB98),
    destructive: Color(0xFFA93F45),
  ),

  ochreSlate(
    displayName: 'Ocker-Schiefer',
    background: Color(0xFFECEFF3),
    surface: Color(0xFFF9FBFD),
    text: Color(0xFF2D353E),
    primary: Color(0xFF9E7B27),
    secondary: Color(0xFFCAD7E6),
    destructive: Color(0xFFA84246),
  ),

  sageOat(
    displayName: 'Salbei-Hafer',
    background: Color(0xFFEEEADF),
    surface: Color(0xFFFBFAF5),
    text: Color(0xFF38413A),
    primary: Color(0xFF5B7C60),
    secondary: Color(0xFFD3E2CB),
    destructive: Color(0xFFB04F47),
  ),

  pinePeach(
    displayName: 'Kiefer-Pfirsich',
    background: Color(0xFFF6EFEA),
    surface: Color(0xFFFFFBF8),
    text: Color(0xFF2B3830),
    primary: Color(0xFF3B664C),
    secondary: Color(0xFFF6D1BC),
    destructive: Color(0xFFA63E44),
  ),

  eucalyptusLilac(
    displayName: 'Eukalyptus-Flieder',
    background: Color(0xFFF1EEF5),
    surface: Color(0xFFFAF9FD),
    text: Color(0xFF2F3B3A),
    primary: Color(0xFF3E7F74),
    secondary: Color(0xFFE0D1EA),
    destructive: Color(0xFFA9424E),
  ),

  tealButter(
    displayName: 'Petrol-Butter',
    background: Color(0xFFF4EEDB),
    surface: Color(0xFFFFFCF3),
    text: Color(0xFF3B4540),
    primary: Color(0xFF3D7F6D),
    secondary: Color(0xFFF5E2A3),
    destructive: Color(0xFFB0454B),
  ),

  cobaltLemon(
    displayName: 'Kobalt-Zitrone',
    background: Color(0xFFF7F5E6),
    surface: Color(0xFFFFFEF8),
    text: Color(0xFF293447),
    primary: Color(0xFF45699E),
    secondary: Color(0xFFF4E7A4),
    destructive: Color(0xFFA94048),
  ),

  slateBlueLinen(
    displayName: 'Schieferblau-Leinen',
    background: Color(0xFFF0ECE4),
    surface: Color(0xFFFCFBF8),
    text: Color(0xFF2F3B44),
    primary: Color(0xFF4C7391),
    secondary: Color(0xFFD3E2EC),
    destructive: Color(0xFFB0504A),
  ),

  midnightRose(
    displayName: 'Mitternacht-Rosé',
    background: Color(0xFFF3ECEF),
    surface: Color(0xFFFCF9FA),
    text: Color(0xFF252A3D),
    primary: Color(0xFF3E4C7A),
    secondary: Color(0xFFECD0DA),
    destructive: Color(0xFFA63D49),
  ),

  plumSage(
    displayName: 'Pflaume-Salbei',
    background: Color(0xFFECF0EA),
    surface: Color(0xFFF9FBF8),
    text: Color(0xFF372A38),
    primary: Color(0xFF77476E),
    secondary: Color(0xFFCEDEC8),
    destructive: Color(0xFFA63C48),
  ),

  graphiteApricot(
    displayName: 'Graphit-Aprikose',
    background: Color(0xFFE9EBEF),
    surface: Color(0xFFF8F9FA),
    text: Color(0xFF282D34),
    primary: Color(0xFF48515C),
    secondary: Color(0xFFF1D4BE),
    destructive: Color(0xFFA84248),
  );

  const AppColorScheme({
    required this.displayName,
    required this.background,
    required this.surface,
    required this.text,
    required this.primary,
    required this.secondary,
    required this.destructive,
  });

  final String displayName;

  final Color background;

  final Color surface;

  final Color text;

  final Color primary;

  final Color secondary;

  final Color destructive;
}
