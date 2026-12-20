import 'package:material_ui/material_ui.dart';

@immutable
class SeedPalette extends ThemeExtension<SeedPalette> {
  const SeedPalette({
    required this.gray00,
    required this.gray100,
    required this.gray200,
    required this.gray300,
    required this.gray400,
    required this.gray500,
    required this.gray600,
    required this.gray700,
    required this.gray800,
    required this.gray900,
    required this.gray1000,
    required this.grayAlpha100,
    required this.grayAlpha200,
    required this.grayAlpha300,
    required this.grayAlpha400,
    required this.grayAlpha500,
    required this.grayAlpha600,
    required this.grayAlpha700,
    required this.grayAlpha800,
    required this.grayAlpha900,
    required this.grayAlpha1000,
    required this.carrot100,
    required this.carrot200,
    required this.carrot300,
    required this.carrot400,
    required this.carrot500,
    required this.carrot600,
    required this.carrot700,
    required this.carrot800,
    required this.carrot900,
    required this.carrot1000,
    required this.blue100,
    required this.blue200,
    required this.blue300,
    required this.blue400,
    required this.blue500,
    required this.blue600,
    required this.blue700,
    required this.blue800,
    required this.blue900,
    required this.blue1000,
    required this.red100,
    required this.red200,
    required this.red300,
    required this.red400,
    required this.red500,
    required this.red600,
    required this.red700,
    required this.red800,
    required this.red900,
    required this.red1000,
    required this.green100,
    required this.green200,
    required this.green300,
    required this.green400,
    required this.green500,
    required this.green600,
    required this.green700,
    required this.green800,
    required this.green900,
    required this.green1000,
    required this.yellow100,
    required this.yellow200,
    required this.yellow300,
    required this.yellow400,
    required this.yellow500,
    required this.yellow600,
    required this.yellow700,
    required this.yellow800,
    required this.yellow900,
    required this.yellow1000,
    required this.purple100,
    required this.purple200,
    required this.purple300,
    required this.purple400,
    required this.purple500,
    required this.purple600,
    required this.purple700,
    required this.purple800,
    required this.purple900,
    required this.purple1000,
    required this.staticBlack,
    required this.staticBlackAlpha100,
    required this.staticBlackAlpha200,
    required this.staticBlackAlpha300,
    required this.staticBlackAlpha400,
    required this.staticBlackAlpha500,
    required this.staticBlackAlpha600,
    required this.staticBlackAlpha700,
    required this.staticBlackAlpha800,
    required this.staticBlackAlpha900,
    required this.staticBlackAlpha1000,
    required this.staticWhite,
    required this.staticWhiteAlpha50,
    required this.staticWhiteAlpha100,
    required this.staticWhiteAlpha200,
    required this.staticWhiteAlpha300,
    required this.staticWhiteAlpha400,
    required this.staticWhiteAlpha500,
    required this.staticWhiteAlpha600,
    required this.staticWhiteAlpha700,
    required this.staticWhiteAlpha800,
    required this.staticWhiteAlpha900,
    required this.staticWhiteAlpha1000,
  });

  static const SeedPalette light = SeedPalette(
    gray00: Color(0xFFFFFFFF),
    gray100: Color(0xFFF7F8F9),
    gray200: Color(0xFFF3F4F5),
    gray300: Color(0xFFEEEFF1),
    gray400: Color(0xFFDCDEE3),
    gray500: Color(0xFFD1D3D8),
    gray600: Color(0xFFB0B3BA),
    gray700: Color(0xFF868B94),
    gray800: Color(0xFF555D6D),
    gray900: Color(0xFF2A3038),
    gray1000: Color(0xFF1A1C20),
    grayAlpha100: Color(0x08002040),
    grayAlpha200: Color(0x0D14273B),
    grayAlpha300: Color(0x11000F2D),
    grayAlpha400: Color(0x23000F33),
    grayAlpha500: Color(0x2F05102B),
    grayAlpha600: Color(0x4F000A20),
    grayAlpha700: Color(0x79000B1E),
    grayAlpha800: Color(0xAB010D25),
    grayAlpha900: Color(0xD5000711),
    grayAlpha1000: Color(0xE5000207),
    carrot100: Color(0xFFFFF2EC),
    carrot200: Color(0xFFFFE8DB),
    carrot300: Color(0xFFFFD5C0),
    carrot400: Color(0xFFFFB999),
    carrot500: Color(0xFFFF9364),
    carrot600: Color(0xFFFF6600),
    carrot700: Color(0xFFE14D00),
    carrot800: Color(0xFFB93901),
    carrot900: Color(0xFF862B00),
    carrot1000: Color(0xFF471601),
    blue100: Color(0xFFEFF6FF),
    blue200: Color(0xFFE2EDFC),
    blue300: Color(0xFFCBDFFA),
    blue400: Color(0xFFAACEFD),
    blue500: Color(0xFF85B8FD),
    blue600: Color(0xFF5E98FE),
    blue700: Color(0xFF217CF9),
    blue800: Color(0xFF135FCD),
    blue900: Color(0xFF0B4596),
    blue1000: Color(0xFF032451),
    red100: Color(0xFFFDF0F0),
    red200: Color(0xFFFDE7E7),
    red300: Color(0xFFFED4D2),
    red400: Color(0xFFFEB7B3),
    red500: Color(0xFFFE928D),
    red600: Color(0xFFFC6A66),
    red700: Color(0xFFFA342C),
    red800: Color(0xFFCA1D13),
    red900: Color(0xFF921708),
    red1000: Color(0xFF4A1209),
    green100: Color(0xFFEDFAF6),
    green200: Color(0xFFD9F6E9),
    green300: Color(0xFFB9E9D2),
    green400: Color(0xFF7DDCB3),
    green500: Color(0xFF42C593),
    green600: Color(0xFF10AB7D),
    green700: Color(0xFF079171),
    green800: Color(0xFF00745F),
    green900: Color(0xFF075445),
    green1000: Color(0xFF0A2B24),
    yellow100: Color(0xFFFFF7DE),
    yellow200: Color(0xFFFDEFB9),
    yellow300: Color(0xFFFBDC65),
    yellow400: Color(0xFFE9C647),
    yellow500: Color(0xFFD4AB28),
    yellow600: Color(0xFFC49725),
    yellow700: Color(0xFF9B7821),
    yellow800: Color(0xFF755B22),
    yellow900: Color(0xFF4F3E1F),
    yellow1000: Color(0xFF2C2512),
    purple100: Color(0xFFF5F3FE),
    purple200: Color(0xFFEFEAFE),
    purple300: Color(0xFFE1D8FF),
    purple400: Color(0xFFD0C0FF),
    purple500: Color(0xFFB8A1FF),
    purple600: Color(0xFF9F84FB),
    purple700: Color(0xFF8969EA),
    purple800: Color(0xFF6D50CB),
    purple900: Color(0xFF50379B),
    purple1000: Color(0xFF29175D),
    staticBlack: Color(0xFF000000),
    staticBlackAlpha100: Color(0x07000000),
    staticBlackAlpha200: Color(0x0C000000),
    staticBlackAlpha300: Color(0x10000000),
    staticBlackAlpha400: Color(0x21000000),
    staticBlackAlpha500: Color(0x2C000000),
    staticBlackAlpha600: Color(0x4C000000),
    staticBlackAlpha700: Color(0x74000000),
    staticBlackAlpha800: Color(0xA2000000),
    staticBlackAlpha900: Color(0xD0000000),
    staticBlackAlpha1000: Color(0xE3000000),
    staticWhite: Color(0xFFFFFFFF),
    staticWhiteAlpha50: Color(0x0DFFFFFF),
    staticWhiteAlpha100: Color(0x17FFFFFF),
    staticWhiteAlpha200: Color(0x20FFFFFF),
    staticWhiteAlpha300: Color(0x2EFFFFFF),
    staticWhiteAlpha400: Color(0x3DFFFFFF),
    staticWhiteAlpha500: Color(0x60FFFFFF),
    staticWhiteAlpha600: Color(0x8BFFFFFF),
    staticWhiteAlpha700: Color(0xB3FFFFFF),
    staticWhiteAlpha800: Color(0xDEFFFFFF),
    staticWhiteAlpha900: Color(0xEAFFFFFF),
    staticWhiteAlpha1000: Color(0xF4FFFFFF),
  );

  static const SeedPalette dark = SeedPalette(
    gray00: Color(0xFF000000),
    gray100: Color(0xFF16171B),
    gray200: Color(0xFF1D2025),
    gray300: Color(0xFF2B2E35),
    gray400: Color(0xFF393D46),
    gray500: Color(0xFF5B606A),
    gray600: Color(0xFF868B94),
    gray700: Color(0xFFB0B3BA),
    gray800: Color(0xFFDCDEE3),
    gray900: Color(0xFFE9EAEC),
    gray1000: Color(0xFFF3F4F5),
    grayAlpha100: Color(0x1BD0D9FF),
    grayAlpha200: Color(0x25C8DDFF),
    grayAlpha300: Color(0x35CFDDFF),
    grayAlpha400: Color(0x46D0DEFF),
    grayAlpha500: Color(0x6ADBE7FF),
    grayAlpha600: Color(0x94E7EFFF),
    grayAlpha700: Color(0xBAF1F5FF),
    grayAlpha800: Color(0xE3F7F9FF),
    grayAlpha900: Color(0xECFCFDFF),
    grayAlpha1000: Color(0xF5FDFEFF),
    carrot100: Color(0xFF31241F),
    carrot200: Color(0xFF4B291C),
    carrot300: Color(0xFF6B311C),
    carrot400: Color(0xFF923600),
    carrot500: Color(0xFFBD4201),
    carrot600: Color(0xFFE65200),
    carrot700: Color(0xFFFF6600),
    carrot800: Color(0xFFFF9E65),
    carrot900: Color(0xFFEECEBC),
    carrot1000: Color(0xFFF4EEEA),
    blue100: Color(0xFF202742),
    blue200: Color(0xFF1E3352),
    blue300: Color(0xFF1A4275),
    blue400: Color(0xFF0F559E),
    blue500: Color(0xFF1964D8),
    blue600: Color(0xFF1E82EB),
    blue700: Color(0xFF41A2F9),
    blue800: Color(0xFF83BCF9),
    blue900: Color(0xFFB9D7FB),
    blue1000: Color(0xFFE5F0FE),
    red100: Color(0xFF322323),
    red200: Color(0xFF4F2624),
    red300: Color(0xFF742826),
    red400: Color(0xFFA12621),
    red500: Color(0xFFCA2319),
    red600: Color(0xFFF73526),
    red700: Color(0xFFFF6E60),
    red800: Color(0xFFFFA299),
    red900: Color(0xFFF8C5C3),
    red1000: Color(0xFFFDF2F2),
    green100: Color(0xFF202926),
    green200: Color(0xFF20362E),
    green300: Color(0xFF20493B),
    green400: Color(0xFF19604C),
    green500: Color(0xFF117956),
    green600: Color(0xFF1B946D),
    green700: Color(0xFF22B27F),
    green800: Color(0xFF35CE9A),
    green900: Color(0xFF93E5C0),
    green1000: Color(0xFFD4F6EF),
    yellow100: Color(0xFF302819),
    yellow200: Color(0xFF413218),
    yellow300: Color(0xFF543E15),
    yellow400: Color(0xFF714E15),
    yellow500: Color(0xFF91601B),
    yellow600: Color(0xFFB6720D),
    yellow700: Color(0xFFCA901C),
    yellow800: Color(0xFFDAB156),
    yellow900: Color(0xFFE5D49B),
    yellow1000: Color(0xFFF7F0CD),
    purple100: Color(0xFF28213B),
    purple200: Color(0xFF3B2873),
    purple300: Color(0xFF443081),
    purple400: Color(0xFF5A3BB1),
    purple500: Color(0xFF764FD9),
    purple600: Color(0xFF8E6BEE),
    purple700: Color(0xFFA78DF0),
    purple800: Color(0xFFBEADF2),
    purple900: Color(0xFFD9CEFA),
    purple1000: Color(0xFFF0EDFC),
    staticBlack: Color(0xFF000000),
    staticBlackAlpha100: Color(0x07000000),
    staticBlackAlpha200: Color(0x0C000000),
    staticBlackAlpha300: Color(0x10000000),
    staticBlackAlpha400: Color(0x21000000),
    staticBlackAlpha500: Color(0x2C000000),
    staticBlackAlpha600: Color(0x4C000000),
    staticBlackAlpha700: Color(0x74000000),
    staticBlackAlpha800: Color(0xA2000000),
    staticBlackAlpha900: Color(0xD0000000),
    staticBlackAlpha1000: Color(0xE3000000),
    staticWhite: Color(0xFFFFFFFF),
    staticWhiteAlpha50: Color(0x0DFFFFFF),
    staticWhiteAlpha100: Color(0x17FFFFFF),
    staticWhiteAlpha200: Color(0x20FFFFFF),
    staticWhiteAlpha300: Color(0x2EFFFFFF),
    staticWhiteAlpha400: Color(0x3DFFFFFF),
    staticWhiteAlpha500: Color(0x60FFFFFF),
    staticWhiteAlpha600: Color(0x8BFFFFFF),
    staticWhiteAlpha700: Color(0xB3FFFFFF),
    staticWhiteAlpha800: Color(0xDEFFFFFF),
    staticWhiteAlpha900: Color(0xEAFFFFFF),
    staticWhiteAlpha1000: Color(0xF4FFFFFF),
  );

  static SeedPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static SeedPalette of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.extension<SeedPalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  final Color gray00;
  final Color gray100;
  final Color gray200;
  final Color gray300;
  final Color gray400;
  final Color gray500;
  final Color gray600;
  final Color gray700;
  final Color gray800;
  final Color gray900;
  final Color gray1000;
  final Color grayAlpha100;
  final Color grayAlpha200;
  final Color grayAlpha300;
  final Color grayAlpha400;
  final Color grayAlpha500;
  final Color grayAlpha600;
  final Color grayAlpha700;
  final Color grayAlpha800;
  final Color grayAlpha900;
  final Color grayAlpha1000;
  final Color carrot100;
  final Color carrot200;
  final Color carrot300;
  final Color carrot400;
  final Color carrot500;
  final Color carrot600;
  final Color carrot700;
  final Color carrot800;
  final Color carrot900;
  final Color carrot1000;
  final Color blue100;
  final Color blue200;
  final Color blue300;
  final Color blue400;
  final Color blue500;
  final Color blue600;
  final Color blue700;
  final Color blue800;
  final Color blue900;
  final Color blue1000;
  final Color red100;
  final Color red200;
  final Color red300;
  final Color red400;
  final Color red500;
  final Color red600;
  final Color red700;
  final Color red800;
  final Color red900;
  final Color red1000;
  final Color green100;
  final Color green200;
  final Color green300;
  final Color green400;
  final Color green500;
  final Color green600;
  final Color green700;
  final Color green800;
  final Color green900;
  final Color green1000;
  final Color yellow100;
  final Color yellow200;
  final Color yellow300;
  final Color yellow400;
  final Color yellow500;
  final Color yellow600;
  final Color yellow700;
  final Color yellow800;
  final Color yellow900;
  final Color yellow1000;
  final Color purple100;
  final Color purple200;
  final Color purple300;
  final Color purple400;
  final Color purple500;
  final Color purple600;
  final Color purple700;
  final Color purple800;
  final Color purple900;
  final Color purple1000;
  final Color staticBlack;
  final Color staticBlackAlpha100;
  final Color staticBlackAlpha200;
  final Color staticBlackAlpha300;
  final Color staticBlackAlpha400;
  final Color staticBlackAlpha500;
  final Color staticBlackAlpha600;
  final Color staticBlackAlpha700;
  final Color staticBlackAlpha800;
  final Color staticBlackAlpha900;
  final Color staticBlackAlpha1000;
  final Color staticWhite;
  final Color staticWhiteAlpha50;
  final Color staticWhiteAlpha100;
  final Color staticWhiteAlpha200;
  final Color staticWhiteAlpha300;
  final Color staticWhiteAlpha400;
  final Color staticWhiteAlpha500;
  final Color staticWhiteAlpha600;
  final Color staticWhiteAlpha700;
  final Color staticWhiteAlpha800;
  final Color staticWhiteAlpha900;
  final Color staticWhiteAlpha1000;

  @override
  SeedPalette copyWith({
    Color? gray00,
    Color? gray100,
    Color? gray200,
    Color? gray300,
    Color? gray400,
    Color? gray500,
    Color? gray600,
    Color? gray700,
    Color? gray800,
    Color? gray900,
    Color? gray1000,
    Color? grayAlpha100,
    Color? grayAlpha200,
    Color? grayAlpha300,
    Color? grayAlpha400,
    Color? grayAlpha500,
    Color? grayAlpha600,
    Color? grayAlpha700,
    Color? grayAlpha800,
    Color? grayAlpha900,
    Color? grayAlpha1000,
    Color? carrot100,
    Color? carrot200,
    Color? carrot300,
    Color? carrot400,
    Color? carrot500,
    Color? carrot600,
    Color? carrot700,
    Color? carrot800,
    Color? carrot900,
    Color? carrot1000,
    Color? blue100,
    Color? blue200,
    Color? blue300,
    Color? blue400,
    Color? blue500,
    Color? blue600,
    Color? blue700,
    Color? blue800,
    Color? blue900,
    Color? blue1000,
    Color? red100,
    Color? red200,
    Color? red300,
    Color? red400,
    Color? red500,
    Color? red600,
    Color? red700,
    Color? red800,
    Color? red900,
    Color? red1000,
    Color? green100,
    Color? green200,
    Color? green300,
    Color? green400,
    Color? green500,
    Color? green600,
    Color? green700,
    Color? green800,
    Color? green900,
    Color? green1000,
    Color? yellow100,
    Color? yellow200,
    Color? yellow300,
    Color? yellow400,
    Color? yellow500,
    Color? yellow600,
    Color? yellow700,
    Color? yellow800,
    Color? yellow900,
    Color? yellow1000,
    Color? purple100,
    Color? purple200,
    Color? purple300,
    Color? purple400,
    Color? purple500,
    Color? purple600,
    Color? purple700,
    Color? purple800,
    Color? purple900,
    Color? purple1000,
    Color? staticBlack,
    Color? staticBlackAlpha100,
    Color? staticBlackAlpha200,
    Color? staticBlackAlpha300,
    Color? staticBlackAlpha400,
    Color? staticBlackAlpha500,
    Color? staticBlackAlpha600,
    Color? staticBlackAlpha700,
    Color? staticBlackAlpha800,
    Color? staticBlackAlpha900,
    Color? staticBlackAlpha1000,
    Color? staticWhite,
    Color? staticWhiteAlpha50,
    Color? staticWhiteAlpha100,
    Color? staticWhiteAlpha200,
    Color? staticWhiteAlpha300,
    Color? staticWhiteAlpha400,
    Color? staticWhiteAlpha500,
    Color? staticWhiteAlpha600,
    Color? staticWhiteAlpha700,
    Color? staticWhiteAlpha800,
    Color? staticWhiteAlpha900,
    Color? staticWhiteAlpha1000,
  }) {
    return SeedPalette(
      gray00: gray00 ?? this.gray00,
      gray100: gray100 ?? this.gray100,
      gray200: gray200 ?? this.gray200,
      gray300: gray300 ?? this.gray300,
      gray400: gray400 ?? this.gray400,
      gray500: gray500 ?? this.gray500,
      gray600: gray600 ?? this.gray600,
      gray700: gray700 ?? this.gray700,
      gray800: gray800 ?? this.gray800,
      gray900: gray900 ?? this.gray900,
      gray1000: gray1000 ?? this.gray1000,
      grayAlpha100: grayAlpha100 ?? this.grayAlpha100,
      grayAlpha200: grayAlpha200 ?? this.grayAlpha200,
      grayAlpha300: grayAlpha300 ?? this.grayAlpha300,
      grayAlpha400: grayAlpha400 ?? this.grayAlpha400,
      grayAlpha500: grayAlpha500 ?? this.grayAlpha500,
      grayAlpha600: grayAlpha600 ?? this.grayAlpha600,
      grayAlpha700: grayAlpha700 ?? this.grayAlpha700,
      grayAlpha800: grayAlpha800 ?? this.grayAlpha800,
      grayAlpha900: grayAlpha900 ?? this.grayAlpha900,
      grayAlpha1000: grayAlpha1000 ?? this.grayAlpha1000,
      carrot100: carrot100 ?? this.carrot100,
      carrot200: carrot200 ?? this.carrot200,
      carrot300: carrot300 ?? this.carrot300,
      carrot400: carrot400 ?? this.carrot400,
      carrot500: carrot500 ?? this.carrot500,
      carrot600: carrot600 ?? this.carrot600,
      carrot700: carrot700 ?? this.carrot700,
      carrot800: carrot800 ?? this.carrot800,
      carrot900: carrot900 ?? this.carrot900,
      carrot1000: carrot1000 ?? this.carrot1000,
      blue100: blue100 ?? this.blue100,
      blue200: blue200 ?? this.blue200,
      blue300: blue300 ?? this.blue300,
      blue400: blue400 ?? this.blue400,
      blue500: blue500 ?? this.blue500,
      blue600: blue600 ?? this.blue600,
      blue700: blue700 ?? this.blue700,
      blue800: blue800 ?? this.blue800,
      blue900: blue900 ?? this.blue900,
      blue1000: blue1000 ?? this.blue1000,
      red100: red100 ?? this.red100,
      red200: red200 ?? this.red200,
      red300: red300 ?? this.red300,
      red400: red400 ?? this.red400,
      red500: red500 ?? this.red500,
      red600: red600 ?? this.red600,
      red700: red700 ?? this.red700,
      red800: red800 ?? this.red800,
      red900: red900 ?? this.red900,
      red1000: red1000 ?? this.red1000,
      green100: green100 ?? this.green100,
      green200: green200 ?? this.green200,
      green300: green300 ?? this.green300,
      green400: green400 ?? this.green400,
      green500: green500 ?? this.green500,
      green600: green600 ?? this.green600,
      green700: green700 ?? this.green700,
      green800: green800 ?? this.green800,
      green900: green900 ?? this.green900,
      green1000: green1000 ?? this.green1000,
      yellow100: yellow100 ?? this.yellow100,
      yellow200: yellow200 ?? this.yellow200,
      yellow300: yellow300 ?? this.yellow300,
      yellow400: yellow400 ?? this.yellow400,
      yellow500: yellow500 ?? this.yellow500,
      yellow600: yellow600 ?? this.yellow600,
      yellow700: yellow700 ?? this.yellow700,
      yellow800: yellow800 ?? this.yellow800,
      yellow900: yellow900 ?? this.yellow900,
      yellow1000: yellow1000 ?? this.yellow1000,
      purple100: purple100 ?? this.purple100,
      purple200: purple200 ?? this.purple200,
      purple300: purple300 ?? this.purple300,
      purple400: purple400 ?? this.purple400,
      purple500: purple500 ?? this.purple500,
      purple600: purple600 ?? this.purple600,
      purple700: purple700 ?? this.purple700,
      purple800: purple800 ?? this.purple800,
      purple900: purple900 ?? this.purple900,
      purple1000: purple1000 ?? this.purple1000,
      staticBlack: staticBlack ?? this.staticBlack,
      staticBlackAlpha100: staticBlackAlpha100 ?? this.staticBlackAlpha100,
      staticBlackAlpha200: staticBlackAlpha200 ?? this.staticBlackAlpha200,
      staticBlackAlpha300: staticBlackAlpha300 ?? this.staticBlackAlpha300,
      staticBlackAlpha400: staticBlackAlpha400 ?? this.staticBlackAlpha400,
      staticBlackAlpha500: staticBlackAlpha500 ?? this.staticBlackAlpha500,
      staticBlackAlpha600: staticBlackAlpha600 ?? this.staticBlackAlpha600,
      staticBlackAlpha700: staticBlackAlpha700 ?? this.staticBlackAlpha700,
      staticBlackAlpha800: staticBlackAlpha800 ?? this.staticBlackAlpha800,
      staticBlackAlpha900: staticBlackAlpha900 ?? this.staticBlackAlpha900,
      staticBlackAlpha1000: staticBlackAlpha1000 ?? this.staticBlackAlpha1000,
      staticWhite: staticWhite ?? this.staticWhite,
      staticWhiteAlpha50: staticWhiteAlpha50 ?? this.staticWhiteAlpha50,
      staticWhiteAlpha100: staticWhiteAlpha100 ?? this.staticWhiteAlpha100,
      staticWhiteAlpha200: staticWhiteAlpha200 ?? this.staticWhiteAlpha200,
      staticWhiteAlpha300: staticWhiteAlpha300 ?? this.staticWhiteAlpha300,
      staticWhiteAlpha400: staticWhiteAlpha400 ?? this.staticWhiteAlpha400,
      staticWhiteAlpha500: staticWhiteAlpha500 ?? this.staticWhiteAlpha500,
      staticWhiteAlpha600: staticWhiteAlpha600 ?? this.staticWhiteAlpha600,
      staticWhiteAlpha700: staticWhiteAlpha700 ?? this.staticWhiteAlpha700,
      staticWhiteAlpha800: staticWhiteAlpha800 ?? this.staticWhiteAlpha800,
      staticWhiteAlpha900: staticWhiteAlpha900 ?? this.staticWhiteAlpha900,
      staticWhiteAlpha1000: staticWhiteAlpha1000 ?? this.staticWhiteAlpha1000,
    );
  }

  @override
  SeedPalette lerp(covariant SeedPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return SeedPalette(
      gray00: Color.lerp(gray00, other.gray00, t)!,
      gray100: Color.lerp(gray100, other.gray100, t)!,
      gray200: Color.lerp(gray200, other.gray200, t)!,
      gray300: Color.lerp(gray300, other.gray300, t)!,
      gray400: Color.lerp(gray400, other.gray400, t)!,
      gray500: Color.lerp(gray500, other.gray500, t)!,
      gray600: Color.lerp(gray600, other.gray600, t)!,
      gray700: Color.lerp(gray700, other.gray700, t)!,
      gray800: Color.lerp(gray800, other.gray800, t)!,
      gray900: Color.lerp(gray900, other.gray900, t)!,
      gray1000: Color.lerp(gray1000, other.gray1000, t)!,
      grayAlpha100: Color.lerp(grayAlpha100, other.grayAlpha100, t)!,
      grayAlpha200: Color.lerp(grayAlpha200, other.grayAlpha200, t)!,
      grayAlpha300: Color.lerp(grayAlpha300, other.grayAlpha300, t)!,
      grayAlpha400: Color.lerp(grayAlpha400, other.grayAlpha400, t)!,
      grayAlpha500: Color.lerp(grayAlpha500, other.grayAlpha500, t)!,
      grayAlpha600: Color.lerp(grayAlpha600, other.grayAlpha600, t)!,
      grayAlpha700: Color.lerp(grayAlpha700, other.grayAlpha700, t)!,
      grayAlpha800: Color.lerp(grayAlpha800, other.grayAlpha800, t)!,
      grayAlpha900: Color.lerp(grayAlpha900, other.grayAlpha900, t)!,
      grayAlpha1000: Color.lerp(grayAlpha1000, other.grayAlpha1000, t)!,
      carrot100: Color.lerp(carrot100, other.carrot100, t)!,
      carrot200: Color.lerp(carrot200, other.carrot200, t)!,
      carrot300: Color.lerp(carrot300, other.carrot300, t)!,
      carrot400: Color.lerp(carrot400, other.carrot400, t)!,
      carrot500: Color.lerp(carrot500, other.carrot500, t)!,
      carrot600: Color.lerp(carrot600, other.carrot600, t)!,
      carrot700: Color.lerp(carrot700, other.carrot700, t)!,
      carrot800: Color.lerp(carrot800, other.carrot800, t)!,
      carrot900: Color.lerp(carrot900, other.carrot900, t)!,
      carrot1000: Color.lerp(carrot1000, other.carrot1000, t)!,
      blue100: Color.lerp(blue100, other.blue100, t)!,
      blue200: Color.lerp(blue200, other.blue200, t)!,
      blue300: Color.lerp(blue300, other.blue300, t)!,
      blue400: Color.lerp(blue400, other.blue400, t)!,
      blue500: Color.lerp(blue500, other.blue500, t)!,
      blue600: Color.lerp(blue600, other.blue600, t)!,
      blue700: Color.lerp(blue700, other.blue700, t)!,
      blue800: Color.lerp(blue800, other.blue800, t)!,
      blue900: Color.lerp(blue900, other.blue900, t)!,
      blue1000: Color.lerp(blue1000, other.blue1000, t)!,
      red100: Color.lerp(red100, other.red100, t)!,
      red200: Color.lerp(red200, other.red200, t)!,
      red300: Color.lerp(red300, other.red300, t)!,
      red400: Color.lerp(red400, other.red400, t)!,
      red500: Color.lerp(red500, other.red500, t)!,
      red600: Color.lerp(red600, other.red600, t)!,
      red700: Color.lerp(red700, other.red700, t)!,
      red800: Color.lerp(red800, other.red800, t)!,
      red900: Color.lerp(red900, other.red900, t)!,
      red1000: Color.lerp(red1000, other.red1000, t)!,
      green100: Color.lerp(green100, other.green100, t)!,
      green200: Color.lerp(green200, other.green200, t)!,
      green300: Color.lerp(green300, other.green300, t)!,
      green400: Color.lerp(green400, other.green400, t)!,
      green500: Color.lerp(green500, other.green500, t)!,
      green600: Color.lerp(green600, other.green600, t)!,
      green700: Color.lerp(green700, other.green700, t)!,
      green800: Color.lerp(green800, other.green800, t)!,
      green900: Color.lerp(green900, other.green900, t)!,
      green1000: Color.lerp(green1000, other.green1000, t)!,
      yellow100: Color.lerp(yellow100, other.yellow100, t)!,
      yellow200: Color.lerp(yellow200, other.yellow200, t)!,
      yellow300: Color.lerp(yellow300, other.yellow300, t)!,
      yellow400: Color.lerp(yellow400, other.yellow400, t)!,
      yellow500: Color.lerp(yellow500, other.yellow500, t)!,
      yellow600: Color.lerp(yellow600, other.yellow600, t)!,
      yellow700: Color.lerp(yellow700, other.yellow700, t)!,
      yellow800: Color.lerp(yellow800, other.yellow800, t)!,
      yellow900: Color.lerp(yellow900, other.yellow900, t)!,
      yellow1000: Color.lerp(yellow1000, other.yellow1000, t)!,
      purple100: Color.lerp(purple100, other.purple100, t)!,
      purple200: Color.lerp(purple200, other.purple200, t)!,
      purple300: Color.lerp(purple300, other.purple300, t)!,
      purple400: Color.lerp(purple400, other.purple400, t)!,
      purple500: Color.lerp(purple500, other.purple500, t)!,
      purple600: Color.lerp(purple600, other.purple600, t)!,
      purple700: Color.lerp(purple700, other.purple700, t)!,
      purple800: Color.lerp(purple800, other.purple800, t)!,
      purple900: Color.lerp(purple900, other.purple900, t)!,
      purple1000: Color.lerp(purple1000, other.purple1000, t)!,
      staticBlack: Color.lerp(staticBlack, other.staticBlack, t)!,
      staticBlackAlpha100:
          Color.lerp(staticBlackAlpha100, other.staticBlackAlpha100, t)!,
      staticBlackAlpha200:
          Color.lerp(staticBlackAlpha200, other.staticBlackAlpha200, t)!,
      staticBlackAlpha300:
          Color.lerp(staticBlackAlpha300, other.staticBlackAlpha300, t)!,
      staticBlackAlpha400:
          Color.lerp(staticBlackAlpha400, other.staticBlackAlpha400, t)!,
      staticBlackAlpha500:
          Color.lerp(staticBlackAlpha500, other.staticBlackAlpha500, t)!,
      staticBlackAlpha600:
          Color.lerp(staticBlackAlpha600, other.staticBlackAlpha600, t)!,
      staticBlackAlpha700:
          Color.lerp(staticBlackAlpha700, other.staticBlackAlpha700, t)!,
      staticBlackAlpha800:
          Color.lerp(staticBlackAlpha800, other.staticBlackAlpha800, t)!,
      staticBlackAlpha900:
          Color.lerp(staticBlackAlpha900, other.staticBlackAlpha900, t)!,
      staticBlackAlpha1000:
          Color.lerp(staticBlackAlpha1000, other.staticBlackAlpha1000, t)!,
      staticWhite: Color.lerp(staticWhite, other.staticWhite, t)!,
      staticWhiteAlpha50:
          Color.lerp(staticWhiteAlpha50, other.staticWhiteAlpha50, t)!,
      staticWhiteAlpha100:
          Color.lerp(staticWhiteAlpha100, other.staticWhiteAlpha100, t)!,
      staticWhiteAlpha200:
          Color.lerp(staticWhiteAlpha200, other.staticWhiteAlpha200, t)!,
      staticWhiteAlpha300:
          Color.lerp(staticWhiteAlpha300, other.staticWhiteAlpha300, t)!,
      staticWhiteAlpha400:
          Color.lerp(staticWhiteAlpha400, other.staticWhiteAlpha400, t)!,
      staticWhiteAlpha500:
          Color.lerp(staticWhiteAlpha500, other.staticWhiteAlpha500, t)!,
      staticWhiteAlpha600:
          Color.lerp(staticWhiteAlpha600, other.staticWhiteAlpha600, t)!,
      staticWhiteAlpha700:
          Color.lerp(staticWhiteAlpha700, other.staticWhiteAlpha700, t)!,
      staticWhiteAlpha800:
          Color.lerp(staticWhiteAlpha800, other.staticWhiteAlpha800, t)!,
      staticWhiteAlpha900:
          Color.lerp(staticWhiteAlpha900, other.staticWhiteAlpha900, t)!,
      staticWhiteAlpha1000:
          Color.lerp(staticWhiteAlpha1000, other.staticWhiteAlpha1000, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedPalette &&
        other.gray00 == gray00 &&
        other.gray100 == gray100 &&
        other.gray200 == gray200 &&
        other.gray300 == gray300 &&
        other.gray400 == gray400 &&
        other.gray500 == gray500 &&
        other.gray600 == gray600 &&
        other.gray700 == gray700 &&
        other.gray800 == gray800 &&
        other.gray900 == gray900 &&
        other.gray1000 == gray1000 &&
        other.grayAlpha100 == grayAlpha100 &&
        other.grayAlpha200 == grayAlpha200 &&
        other.grayAlpha300 == grayAlpha300 &&
        other.grayAlpha400 == grayAlpha400 &&
        other.grayAlpha500 == grayAlpha500 &&
        other.grayAlpha600 == grayAlpha600 &&
        other.grayAlpha700 == grayAlpha700 &&
        other.grayAlpha800 == grayAlpha800 &&
        other.grayAlpha900 == grayAlpha900 &&
        other.grayAlpha1000 == grayAlpha1000 &&
        other.carrot100 == carrot100 &&
        other.carrot200 == carrot200 &&
        other.carrot300 == carrot300 &&
        other.carrot400 == carrot400 &&
        other.carrot500 == carrot500 &&
        other.carrot600 == carrot600 &&
        other.carrot700 == carrot700 &&
        other.carrot800 == carrot800 &&
        other.carrot900 == carrot900 &&
        other.carrot1000 == carrot1000 &&
        other.blue100 == blue100 &&
        other.blue200 == blue200 &&
        other.blue300 == blue300 &&
        other.blue400 == blue400 &&
        other.blue500 == blue500 &&
        other.blue600 == blue600 &&
        other.blue700 == blue700 &&
        other.blue800 == blue800 &&
        other.blue900 == blue900 &&
        other.blue1000 == blue1000 &&
        other.red100 == red100 &&
        other.red200 == red200 &&
        other.red300 == red300 &&
        other.red400 == red400 &&
        other.red500 == red500 &&
        other.red600 == red600 &&
        other.red700 == red700 &&
        other.red800 == red800 &&
        other.red900 == red900 &&
        other.red1000 == red1000 &&
        other.green100 == green100 &&
        other.green200 == green200 &&
        other.green300 == green300 &&
        other.green400 == green400 &&
        other.green500 == green500 &&
        other.green600 == green600 &&
        other.green700 == green700 &&
        other.green800 == green800 &&
        other.green900 == green900 &&
        other.green1000 == green1000 &&
        other.yellow100 == yellow100 &&
        other.yellow200 == yellow200 &&
        other.yellow300 == yellow300 &&
        other.yellow400 == yellow400 &&
        other.yellow500 == yellow500 &&
        other.yellow600 == yellow600 &&
        other.yellow700 == yellow700 &&
        other.yellow800 == yellow800 &&
        other.yellow900 == yellow900 &&
        other.yellow1000 == yellow1000 &&
        other.purple100 == purple100 &&
        other.purple200 == purple200 &&
        other.purple300 == purple300 &&
        other.purple400 == purple400 &&
        other.purple500 == purple500 &&
        other.purple600 == purple600 &&
        other.purple700 == purple700 &&
        other.purple800 == purple800 &&
        other.purple900 == purple900 &&
        other.purple1000 == purple1000 &&
        other.staticBlack == staticBlack &&
        other.staticBlackAlpha100 == staticBlackAlpha100 &&
        other.staticBlackAlpha200 == staticBlackAlpha200 &&
        other.staticBlackAlpha300 == staticBlackAlpha300 &&
        other.staticBlackAlpha400 == staticBlackAlpha400 &&
        other.staticBlackAlpha500 == staticBlackAlpha500 &&
        other.staticBlackAlpha600 == staticBlackAlpha600 &&
        other.staticBlackAlpha700 == staticBlackAlpha700 &&
        other.staticBlackAlpha800 == staticBlackAlpha800 &&
        other.staticBlackAlpha900 == staticBlackAlpha900 &&
        other.staticBlackAlpha1000 == staticBlackAlpha1000 &&
        other.staticWhite == staticWhite &&
        other.staticWhiteAlpha50 == staticWhiteAlpha50 &&
        other.staticWhiteAlpha100 == staticWhiteAlpha100 &&
        other.staticWhiteAlpha200 == staticWhiteAlpha200 &&
        other.staticWhiteAlpha300 == staticWhiteAlpha300 &&
        other.staticWhiteAlpha400 == staticWhiteAlpha400 &&
        other.staticWhiteAlpha500 == staticWhiteAlpha500 &&
        other.staticWhiteAlpha600 == staticWhiteAlpha600 &&
        other.staticWhiteAlpha700 == staticWhiteAlpha700 &&
        other.staticWhiteAlpha800 == staticWhiteAlpha800 &&
        other.staticWhiteAlpha900 == staticWhiteAlpha900 &&
        other.staticWhiteAlpha1000 == staticWhiteAlpha1000;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        gray00,
        gray100,
        gray200,
        gray300,
        gray400,
        gray500,
        gray600,
        gray700,
        gray800,
        gray900,
        gray1000,
        grayAlpha100,
        grayAlpha200,
        grayAlpha300,
        grayAlpha400,
        grayAlpha500,
        grayAlpha600,
        grayAlpha700,
        grayAlpha800,
        grayAlpha900,
        grayAlpha1000,
        carrot100,
        carrot200,
        carrot300,
        carrot400,
        carrot500,
        carrot600,
        carrot700,
        carrot800,
        carrot900,
        carrot1000,
        blue100,
        blue200,
        blue300,
        blue400,
        blue500,
        blue600,
        blue700,
        blue800,
        blue900,
        blue1000,
        red100,
        red200,
        red300,
        red400,
        red500,
        red600,
        red700,
        red800,
        red900,
        red1000,
        green100,
        green200,
        green300,
        green400,
        green500,
        green600,
        green700,
        green800,
        green900,
        green1000,
        yellow100,
        yellow200,
        yellow300,
        yellow400,
        yellow500,
        yellow600,
        yellow700,
        yellow800,
        yellow900,
        yellow1000,
        purple100,
        purple200,
        purple300,
        purple400,
        purple500,
        purple600,
        purple700,
        purple800,
        purple900,
        purple1000,
        staticBlack,
        staticBlackAlpha100,
        staticBlackAlpha200,
        staticBlackAlpha300,
        staticBlackAlpha400,
        staticBlackAlpha500,
        staticBlackAlpha600,
        staticBlackAlpha700,
        staticBlackAlpha800,
        staticBlackAlpha900,
        staticBlackAlpha1000,
        staticWhite,
        staticWhiteAlpha50,
        staticWhiteAlpha100,
        staticWhiteAlpha200,
        staticWhiteAlpha300,
        staticWhiteAlpha400,
        staticWhiteAlpha500,
        staticWhiteAlpha600,
        staticWhiteAlpha700,
        staticWhiteAlpha800,
        staticWhiteAlpha900,
        staticWhiteAlpha1000,
      ]);
}

@immutable
class SeedColors extends ThemeExtension<SeedColors> {
  const SeedColors({
    required this.palette,
    required this.fgBrand,
    required this.fgBrandContrast,
    required this.fgCritical,
    required this.fgCriticalContrast,
    required this.fgDisabled,
    required this.fgInformative,
    required this.fgInformativeContrast,
    required this.fgNeutral,
    required this.fgNeutralInverted,
    required this.fgNeutralMuted,
    required this.fgNeutralSubtle,
    required this.fgOnBrandSolid,
    required this.fgOnCriticalSolid,
    required this.fgOnInformativeSolid,
    required this.fgOnNeutralSolid,
    required this.fgOnPositiveSolid,
    required this.fgOnWarningSolid,
    required this.fgPlaceholder,
    required this.fgPositive,
    required this.fgPositiveContrast,
    required this.fgWarning,
    required this.fgWarningContrast,
    required this.bgBrandSolid,
    required this.bgBrandSolidPressed,
    required this.bgBrandWeak,
    required this.bgBrandWeakPressed,
    required this.bgCriticalSolid,
    required this.bgCriticalSolidPressed,
    required this.bgCriticalWeak,
    required this.bgCriticalWeakPressed,
    required this.bgDisabled,
    required this.bgInformativeSolid,
    required this.bgInformativeSolidPressed,
    required this.bgInformativeWeak,
    required this.bgInformativeWeakPressed,
    required this.bgLayerBasement,
    required this.bgLayer,
    required this.bgLayerDefaultPressed,
    required this.bgLayerFloating,
    required this.bgLayerFloatingPressed,
    required this.bgMagicWeak,
    required this.bgNeutralInverted,
    required this.bgNeutralInvertedPressed,
    required this.bgNeutralMuted,
    required this.bgNeutralSolid,
    required this.bgNeutralSolidPressed,
    required this.bgNeutralSolidMuted,
    required this.bgNeutralSolidMutedPressed,
    required this.bgNeutralSubtle,
    required this.bgNeutralWeak,
    required this.bgNeutralWeakAlpha,
    required this.bgNeutralWeakAlphaPressed,
    required this.bgNeutralWeakPressed,
    required this.bgOverlay,
    required this.bgOverlayMuted,
    required this.bgPositiveSolid,
    required this.bgPositiveSolidPressed,
    required this.bgPositiveWeak,
    required this.bgPositiveWeakPressed,
    required this.bgTransparent,
    required this.bgTransparentPressed,
    required this.bgTransparentSelected,
    required this.bgTransparentSelectedPressed,
    required this.bgWarningSolid,
    required this.bgWarningSolidPressed,
    required this.bgWarningWeak,
    required this.bgWarningWeakPressed,
    required this.strokeBrandSolid,
    required this.strokeBrandWeak,
    required this.strokeCriticalSolid,
    required this.strokeCriticalWeak,
    required this.strokeFocusRing,
    required this.strokeInformativeSolid,
    required this.strokeInformativeWeak,
    required this.strokeNeutralContrast,
    required this.strokeNeutralMuted,
    required this.strokeNeutralSolid,
    required this.strokeNeutralSubtle,
    required this.strokeNeutralWeak,
    required this.strokePositiveSolid,
    required this.strokePositiveWeak,
    required this.strokeWarningSolid,
    required this.strokeWarningWeak,
    required this.mannerTempL1Bg,
    required this.mannerTempL1Text,
    required this.mannerTempL10Bg,
    required this.mannerTempL10Text,
    required this.mannerTempL2Bg,
    required this.mannerTempL2Text,
    required this.mannerTempL3Bg,
    required this.mannerTempL3Text,
    required this.mannerTempL4Bg,
    required this.mannerTempL4Text,
    required this.mannerTempL5Bg,
    required this.mannerTempL5Text,
    required this.mannerTempL6Bg,
    required this.mannerTempL6Text,
    required this.mannerTempL7Bg,
    required this.mannerTempL7Text,
    required this.mannerTempL8Bg,
    required this.mannerTempL8Text,
    required this.mannerTempL9Bg,
    required this.mannerTempL9Text,
    required this.bannerBlue,
    required this.bannerCoolGray,
    required this.bannerGreen,
    required this.bannerOrange,
    required this.bannerPink,
    required this.bannerPurple,
    required this.bannerRed,
    required this.bannerTeal,
    required this.bannerWarmGray,
    required this.bannerYellow,
  });

  static const SeedColors light = SeedColors(
    palette: SeedPalette.light,
    fgBrand: Color(0xFFFF6600),
    fgBrandContrast: Color(0xFFE14D00),
    fgCritical: Color(0xFFFA342C),
    fgCriticalContrast: Color(0xFF921708),
    fgDisabled: Color(0xFFD1D3D8),
    fgInformative: Color(0xFF217CF9),
    fgInformativeContrast: Color(0xFF0B4596),
    fgNeutral: Color(0xFF1A1C20),
    fgNeutralInverted: Color(0xFFFFFFFF),
    fgNeutralMuted: Color(0xFF555D6D),
    fgNeutralSubtle: Color(0xFF868B94),
    fgOnBrandSolid: Color(0xFFFFFFFF),
    fgOnCriticalSolid: Color(0xFFFFFFFF),
    fgOnInformativeSolid: Color(0xFFFFFFFF),
    fgOnNeutralSolid: Color(0xFFFFFFFF),
    fgOnPositiveSolid: Color(0xFFFFFFFF),
    fgOnWarningSolid: Color(0xD0000000),
    fgPlaceholder: Color(0xFFB0B3BA),
    fgPositive: Color(0xFF079171),
    fgPositiveContrast: Color(0xFF075445),
    fgWarning: Color(0xFF9B7821),
    fgWarningContrast: Color(0xFF4F3E1F),
    bgBrandSolid: Color(0xFFFF6600),
    bgBrandSolidPressed: Color(0xFFE14D00),
    bgBrandWeak: Color(0xFFFFF2EC),
    bgBrandWeakPressed: Color(0xFFFFE8DB),
    bgCriticalSolid: Color(0xFFFA342C),
    bgCriticalSolidPressed: Color(0xFFCA1D13),
    bgCriticalWeak: Color(0xFFFDF0F0),
    bgCriticalWeakPressed: Color(0xFFFDE7E7),
    bgDisabled: Color(0xFFF3F4F5),
    bgInformativeSolid: Color(0xFF217CF9),
    bgInformativeSolidPressed: Color(0xFF135FCD),
    bgInformativeWeak: Color(0xFFEFF6FF),
    bgInformativeWeakPressed: Color(0xFFE2EDFC),
    bgLayerBasement: Color(0xFFF3F4F5),
    bgLayer: Color(0xFFFFFFFF),
    bgLayerDefaultPressed: Color(0xFFF7F8F9),
    bgLayerFloating: Color(0xFFFFFFFF),
    bgLayerFloatingPressed: Color(0xFFF7F8F9),
    bgMagicWeak: Color(0xFFF9F2EE),
    bgNeutralInverted: Color(0xFF2A3038),
    bgNeutralInvertedPressed: Color(0xFF555D6D),
    bgNeutralMuted: Color(0xFFF7F8F9),
    bgNeutralSolid: Color(0xFF2A3038),
    bgNeutralSolidPressed: Color(0xFF555D6D),
    bgNeutralSolidMuted: Color(0xFF555D6D),
    bgNeutralSolidMutedPressed: Color(0xFF2A3038),
    bgNeutralSubtle: Color(0xFFFFFFFF),
    bgNeutralWeak: Color(0xFFF3F4F5),
    bgNeutralWeakAlpha: Color(0x0D14273B),
    bgNeutralWeakAlphaPressed: Color(0x11000F2D),
    bgNeutralWeakPressed: Color(0xFFEEEFF1),
    bgOverlay: Color(0x74000000),
    bgOverlayMuted: Color(0x2C000000),
    bgPositiveSolid: Color(0xFF079171),
    bgPositiveSolidPressed: Color(0xFF00745F),
    bgPositiveWeak: Color(0xFFEDFAF6),
    bgPositiveWeakPressed: Color(0xFFD9F6E9),
    bgTransparent: Color(0x00000000),
    bgTransparentPressed: Color(0x07000000),
    bgTransparentSelected: Color(0x0C000000),
    bgTransparentSelectedPressed: Color(0x10000000),
    bgWarningSolid: Color(0xFFFBDC65),
    bgWarningSolidPressed: Color(0xFFE9C647),
    bgWarningWeak: Color(0xFFFFF7DE),
    bgWarningWeakPressed: Color(0xFFFDEFB9),
    strokeBrandSolid: Color(0xFFE14D00),
    strokeBrandWeak: Color(0xFFFFD5C0),
    strokeCriticalSolid: Color(0xFFFA342C),
    strokeCriticalWeak: Color(0xFFFED4D2),
    strokeFocusRing: Color(0xFF5E98FE),
    strokeInformativeSolid: Color(0xFF217CF9),
    strokeInformativeWeak: Color(0xFFCBDFFA),
    strokeNeutralContrast: Color(0xFF1A1C20),
    strokeNeutralMuted: Color(0x10000000),
    strokeNeutralSolid: Color(0xFF555D6D),
    strokeNeutralSubtle: Color(0x0C000000),
    strokeNeutralWeak: Color(0x23000F33),
    strokePositiveSolid: Color(0xFF079171),
    strokePositiveWeak: Color(0xFFB9E9D2),
    strokeWarningSolid: Color(0xFF9B7821),
    strokeWarningWeak: Color(0xFFFBDC65),
    mannerTempL1Bg: Color(0xFFF1F2F3),
    mannerTempL1Text: Color(0xFF757B85),
    mannerTempL10Bg: Color(0xFFFFEBEE),
    mannerTempL10Text: Color(0xFFCB0123),
    mannerTempL2Bg: Color(0xFFF8F4EC),
    mannerTempL2Text: Color(0xFFAB863F),
    mannerTempL3Bg: Color(0xFFFFF5E5),
    mannerTempL3Text: Color(0xFFE08A00),
    mannerTempL4Bg: Color(0xFFFFF3E5),
    mannerTempL4Text: Color(0xFFF57E00),
    mannerTempL5Bg: Color(0xFFFFF1E5),
    mannerTempL5Text: Color(0xFFFF7300),
    mannerTempL6Bg: Color(0xFFFFF0E5),
    mannerTempL6Text: Color(0xFFFF6600),
    mannerTempL7Bg: Color(0xFFFFEFE5),
    mannerTempL7Text: Color(0xFFFF5100),
    mannerTempL8Bg: Color(0xFFFFEEE5),
    mannerTempL8Text: Color(0xFFFF3300),
    mannerTempL9Bg: Color(0xFFFDEDED),
    mannerTempL9Text: Color(0xFFE82C45),
    bannerBlue: Color(0xFFE1F7FF),
    bannerCoolGray: Color(0xFFEBF1F5),
    bannerGreen: Color(0xFFF0FBE5),
    bannerOrange: Color(0xFFFFF2E1),
    bannerPink: Color(0xFFFFEBF1),
    bannerPurple: Color(0xFFF5ECFF),
    bannerRed: Color(0xFFFFECEE),
    bannerTeal: Color(0xFFE6FAF6),
    bannerWarmGray: Color(0xFFF2F0EE),
    bannerYellow: Color(0xFFFFFAE1),
  );

  static const SeedColors dark = SeedColors(
    palette: SeedPalette.dark,
    fgBrand: Color(0xFFFF6600),
    fgBrandContrast: Color(0xFFFF6600),
    fgCritical: Color(0xFFFF6E60),
    fgCriticalContrast: Color(0xFFF8C5C3),
    fgDisabled: Color(0xFF5B606A),
    fgInformative: Color(0xFF41A2F9),
    fgInformativeContrast: Color(0xFFB9D7FB),
    fgNeutral: Color(0xFFF3F4F5),
    fgNeutralInverted: Color(0xFF16171B),
    fgNeutralMuted: Color(0xFFDCDEE3),
    fgNeutralSubtle: Color(0xFFB0B3BA),
    fgOnBrandSolid: Color(0xFFFFFFFF),
    fgOnCriticalSolid: Color(0xFFFFFFFF),
    fgOnInformativeSolid: Color(0xFFFFFFFF),
    fgOnNeutralSolid: Color(0xFF16171B),
    fgOnPositiveSolid: Color(0xFFFFFFFF),
    fgOnWarningSolid: Color(0xD0000000),
    fgPlaceholder: Color(0xFF868B94),
    fgPositive: Color(0xFF22B27F),
    fgPositiveContrast: Color(0xFF93E5C0),
    fgWarning: Color(0xFFCA901C),
    fgWarningContrast: Color(0xFFE5D49B),
    bgBrandSolid: Color(0xFFFF6600),
    bgBrandSolidPressed: Color(0xFFFF9E65),
    bgBrandWeak: Color(0xFF31241F),
    bgBrandWeakPressed: Color(0xFF4B291C),
    bgCriticalSolid: Color(0xFFF73526),
    bgCriticalSolidPressed: Color(0xFFFF6E60),
    bgCriticalWeak: Color(0xFF322323),
    bgCriticalWeakPressed: Color(0xFF4F2624),
    bgDisabled: Color(0xFF2B2E35),
    bgInformativeSolid: Color(0xFF1E82EB),
    bgInformativeSolidPressed: Color(0xFF41A2F9),
    bgInformativeWeak: Color(0xFF202742),
    bgInformativeWeakPressed: Color(0xFF1E3352),
    bgLayerBasement: Color(0xFF000000),
    bgLayer: Color(0xFF16171B),
    bgLayerDefaultPressed: Color(0xFF2B2E35),
    bgLayerFloating: Color(0xFF1D2025),
    bgLayerFloatingPressed: Color(0xFF2B2E35),
    bgMagicWeak: Color(0xFF201F1F),
    bgNeutralInverted: Color(0xFFF3F4F5),
    bgNeutralInvertedPressed: Color(0xFFDCDEE3),
    bgNeutralMuted: Color(0xFF1D2025),
    bgNeutralSolid: Color(0xFFF3F4F5),
    bgNeutralSolidPressed: Color(0xFFDCDEE3),
    bgNeutralSolidMuted: Color(0xFF393D46),
    bgNeutralSolidMutedPressed: Color(0xFF5B606A),
    bgNeutralSubtle: Color(0xFF16171B),
    bgNeutralWeak: Color(0xFF2B2E35),
    bgNeutralWeakAlpha: Color(0x25C8DDFF),
    bgNeutralWeakAlphaPressed: Color(0x35CFDDFF),
    bgNeutralWeakPressed: Color(0xFF393D46),
    bgOverlay: Color(0x74000000),
    bgOverlayMuted: Color(0x2C000000),
    bgPositiveSolid: Color(0xFF117956),
    bgPositiveSolidPressed: Color(0xFF1B946D),
    bgPositiveWeak: Color(0xFF202926),
    bgPositiveWeakPressed: Color(0xFF20362E),
    bgTransparent: Color(0x00FFFFFF),
    bgTransparentPressed: Color(0x0DFFFFFF),
    bgTransparentSelected: Color(0x17FFFFFF),
    bgTransparentSelectedPressed: Color(0x20FFFFFF),
    bgWarningSolid: Color(0xFFDAB156),
    bgWarningSolidPressed: Color(0xFFE5D49B),
    bgWarningWeak: Color(0xFF302819),
    bgWarningWeakPressed: Color(0xFF413218),
    strokeBrandSolid: Color(0xFFFF6600),
    strokeBrandWeak: Color(0xFF6B311C),
    strokeCriticalSolid: Color(0xFFFF6E60),
    strokeCriticalWeak: Color(0xFF742826),
    strokeFocusRing: Color(0xFF1E82EB),
    strokeInformativeSolid: Color(0xFF41A2F9),
    strokeInformativeWeak: Color(0xFF1A4275),
    strokeNeutralContrast: Color(0xFFF3F4F5),
    strokeNeutralMuted: Color(0x17FFFFFF),
    strokeNeutralSolid: Color(0xFFDCDEE3),
    strokeNeutralSubtle: Color(0x0DFFFFFF),
    strokeNeutralWeak: Color(0x46D0DEFF),
    strokePositiveSolid: Color(0xFF22B27F),
    strokePositiveWeak: Color(0xFF20493B),
    strokeWarningSolid: Color(0xFFCA901C),
    strokeWarningWeak: Color(0xFF543E15),
    mannerTempL1Bg: Color(0xFF292929),
    mannerTempL1Text: Color(0xFFB8B8B9),
    mannerTempL10Bg: Color(0xFF34040A),
    mannerTempL10Text: Color(0xFFFB6F82),
    mannerTempL2Bg: Color(0xFF332605),
    mannerTempL2Text: Color(0xFFF5DB97),
    mannerTempL3Bg: Color(0xFF372B01),
    mannerTempL3Text: Color(0xFFFDDA65),
    mannerTempL4Bg: Color(0xFF372301),
    mannerTempL4Text: Color(0xFFFBBE55),
    mannerTempL5Bg: Color(0xFF371F01),
    mannerTempL5Text: Color(0xFFFAAC4B),
    mannerTempL6Bg: Color(0xFF351B03),
    mannerTempL6Text: Color(0xFFFC9855),
    mannerTempL7Bg: Color(0xFF371701),
    mannerTempL7Text: Color(0xFFF97A25),
    mannerTempL8Bg: Color(0xFF380F00),
    mannerTempL8Text: Color(0xFFFE6A34),
    mannerTempL9Bg: Color(0xFF380500),
    mannerTempL9Text: Color(0xFFFE6A5D),
    bannerBlue: Color(0xFF0D2A3A),
    bannerCoolGray: Color(0xFF242C33),
    bannerGreen: Color(0xFF1E361C),
    bannerOrange: Color(0xFF42230A),
    bannerPink: Color(0xFF3B172C),
    bannerPurple: Color(0xFF2E1E45),
    bannerRed: Color(0xFF3A0F15),
    bannerTeal: Color(0xFF143633),
    bannerWarmGray: Color(0xFF2F2B27),
    bannerYellow: Color(0xFF3E2B00),
  );

  static SeedColors forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static SeedColors of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.extension<SeedColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  final SeedPalette palette;
  final Color fgBrand;
  final Color fgBrandContrast;
  final Color fgCritical;
  final Color fgCriticalContrast;
  final Color fgDisabled;
  final Color fgInformative;
  final Color fgInformativeContrast;
  final Color fgNeutral;
  final Color fgNeutralInverted;
  final Color fgNeutralMuted;
  final Color fgNeutralSubtle;
  final Color fgOnBrandSolid;
  final Color fgOnCriticalSolid;
  final Color fgOnInformativeSolid;
  final Color fgOnNeutralSolid;
  final Color fgOnPositiveSolid;
  final Color fgOnWarningSolid;
  final Color fgPlaceholder;
  final Color fgPositive;
  final Color fgPositiveContrast;
  final Color fgWarning;
  final Color fgWarningContrast;
  final Color bgBrandSolid;
  final Color bgBrandSolidPressed;
  final Color bgBrandWeak;
  final Color bgBrandWeakPressed;
  final Color bgCriticalSolid;
  final Color bgCriticalSolidPressed;
  final Color bgCriticalWeak;
  final Color bgCriticalWeakPressed;
  final Color bgDisabled;
  final Color bgInformativeSolid;
  final Color bgInformativeSolidPressed;
  final Color bgInformativeWeak;
  final Color bgInformativeWeakPressed;
  final Color bgLayerBasement;
  final Color bgLayer;
  final Color bgLayerDefaultPressed;
  final Color bgLayerFloating;
  final Color bgLayerFloatingPressed;
  final Color bgMagicWeak;
  final Color bgNeutralInverted;
  final Color bgNeutralInvertedPressed;
  final Color bgNeutralMuted;
  final Color bgNeutralSolid;
  final Color bgNeutralSolidPressed;
  final Color bgNeutralSolidMuted;
  final Color bgNeutralSolidMutedPressed;
  final Color bgNeutralSubtle;
  final Color bgNeutralWeak;
  final Color bgNeutralWeakAlpha;
  final Color bgNeutralWeakAlphaPressed;
  final Color bgNeutralWeakPressed;
  final Color bgOverlay;
  final Color bgOverlayMuted;
  final Color bgPositiveSolid;
  final Color bgPositiveSolidPressed;
  final Color bgPositiveWeak;
  final Color bgPositiveWeakPressed;
  final Color bgTransparent;
  final Color bgTransparentPressed;
  final Color bgTransparentSelected;
  final Color bgTransparentSelectedPressed;
  final Color bgWarningSolid;
  final Color bgWarningSolidPressed;
  final Color bgWarningWeak;
  final Color bgWarningWeakPressed;
  final Color strokeBrandSolid;
  final Color strokeBrandWeak;
  final Color strokeCriticalSolid;
  final Color strokeCriticalWeak;
  final Color strokeFocusRing;
  final Color strokeInformativeSolid;
  final Color strokeInformativeWeak;
  final Color strokeNeutralContrast;
  final Color strokeNeutralMuted;
  final Color strokeNeutralSolid;
  final Color strokeNeutralSubtle;
  final Color strokeNeutralWeak;
  final Color strokePositiveSolid;
  final Color strokePositiveWeak;
  final Color strokeWarningSolid;
  final Color strokeWarningWeak;
  final Color mannerTempL1Bg;
  final Color mannerTempL1Text;
  final Color mannerTempL10Bg;
  final Color mannerTempL10Text;
  final Color mannerTempL2Bg;
  final Color mannerTempL2Text;
  final Color mannerTempL3Bg;
  final Color mannerTempL3Text;
  final Color mannerTempL4Bg;
  final Color mannerTempL4Text;
  final Color mannerTempL5Bg;
  final Color mannerTempL5Text;
  final Color mannerTempL6Bg;
  final Color mannerTempL6Text;
  final Color mannerTempL7Bg;
  final Color mannerTempL7Text;
  final Color mannerTempL8Bg;
  final Color mannerTempL8Text;
  final Color mannerTempL9Bg;
  final Color mannerTempL9Text;
  final Color bannerBlue;
  final Color bannerCoolGray;
  final Color bannerGreen;
  final Color bannerOrange;
  final Color bannerPink;
  final Color bannerPurple;
  final Color bannerRed;
  final Color bannerTeal;
  final Color bannerWarmGray;
  final Color bannerYellow;

  Color get bgLayerDefault => bgLayer;

  @override
  SeedColors copyWith({
    SeedPalette? palette,
    Color? fgBrand,
    Color? fgBrandContrast,
    Color? fgCritical,
    Color? fgCriticalContrast,
    Color? fgDisabled,
    Color? fgInformative,
    Color? fgInformativeContrast,
    Color? fgNeutral,
    Color? fgNeutralInverted,
    Color? fgNeutralMuted,
    Color? fgNeutralSubtle,
    Color? fgOnBrandSolid,
    Color? fgOnCriticalSolid,
    Color? fgOnInformativeSolid,
    Color? fgOnNeutralSolid,
    Color? fgOnPositiveSolid,
    Color? fgOnWarningSolid,
    Color? fgPlaceholder,
    Color? fgPositive,
    Color? fgPositiveContrast,
    Color? fgWarning,
    Color? fgWarningContrast,
    Color? bgBrandSolid,
    Color? bgBrandSolidPressed,
    Color? bgBrandWeak,
    Color? bgBrandWeakPressed,
    Color? bgCriticalSolid,
    Color? bgCriticalSolidPressed,
    Color? bgCriticalWeak,
    Color? bgCriticalWeakPressed,
    Color? bgDisabled,
    Color? bgInformativeSolid,
    Color? bgInformativeSolidPressed,
    Color? bgInformativeWeak,
    Color? bgInformativeWeakPressed,
    Color? bgLayerBasement,
    Color? bgLayer,
    Color? bgLayerDefaultPressed,
    Color? bgLayerFloating,
    Color? bgLayerFloatingPressed,
    Color? bgMagicWeak,
    Color? bgNeutralInverted,
    Color? bgNeutralInvertedPressed,
    Color? bgNeutralMuted,
    Color? bgNeutralSolid,
    Color? bgNeutralSolidPressed,
    Color? bgNeutralSolidMuted,
    Color? bgNeutralSolidMutedPressed,
    Color? bgNeutralSubtle,
    Color? bgNeutralWeak,
    Color? bgNeutralWeakAlpha,
    Color? bgNeutralWeakAlphaPressed,
    Color? bgNeutralWeakPressed,
    Color? bgOverlay,
    Color? bgOverlayMuted,
    Color? bgPositiveSolid,
    Color? bgPositiveSolidPressed,
    Color? bgPositiveWeak,
    Color? bgPositiveWeakPressed,
    Color? bgTransparent,
    Color? bgTransparentPressed,
    Color? bgTransparentSelected,
    Color? bgTransparentSelectedPressed,
    Color? bgWarningSolid,
    Color? bgWarningSolidPressed,
    Color? bgWarningWeak,
    Color? bgWarningWeakPressed,
    Color? strokeBrandSolid,
    Color? strokeBrandWeak,
    Color? strokeCriticalSolid,
    Color? strokeCriticalWeak,
    Color? strokeFocusRing,
    Color? strokeInformativeSolid,
    Color? strokeInformativeWeak,
    Color? strokeNeutralContrast,
    Color? strokeNeutralMuted,
    Color? strokeNeutralSolid,
    Color? strokeNeutralSubtle,
    Color? strokeNeutralWeak,
    Color? strokePositiveSolid,
    Color? strokePositiveWeak,
    Color? strokeWarningSolid,
    Color? strokeWarningWeak,
    Color? mannerTempL1Bg,
    Color? mannerTempL1Text,
    Color? mannerTempL10Bg,
    Color? mannerTempL10Text,
    Color? mannerTempL2Bg,
    Color? mannerTempL2Text,
    Color? mannerTempL3Bg,
    Color? mannerTempL3Text,
    Color? mannerTempL4Bg,
    Color? mannerTempL4Text,
    Color? mannerTempL5Bg,
    Color? mannerTempL5Text,
    Color? mannerTempL6Bg,
    Color? mannerTempL6Text,
    Color? mannerTempL7Bg,
    Color? mannerTempL7Text,
    Color? mannerTempL8Bg,
    Color? mannerTempL8Text,
    Color? mannerTempL9Bg,
    Color? mannerTempL9Text,
    Color? bannerBlue,
    Color? bannerCoolGray,
    Color? bannerGreen,
    Color? bannerOrange,
    Color? bannerPink,
    Color? bannerPurple,
    Color? bannerRed,
    Color? bannerTeal,
    Color? bannerWarmGray,
    Color? bannerYellow,
  }) {
    return SeedColors(
      palette: palette ?? this.palette,
      fgBrand: fgBrand ?? this.fgBrand,
      fgBrandContrast: fgBrandContrast ?? this.fgBrandContrast,
      fgCritical: fgCritical ?? this.fgCritical,
      fgCriticalContrast: fgCriticalContrast ?? this.fgCriticalContrast,
      fgDisabled: fgDisabled ?? this.fgDisabled,
      fgInformative: fgInformative ?? this.fgInformative,
      fgInformativeContrast:
          fgInformativeContrast ?? this.fgInformativeContrast,
      fgNeutral: fgNeutral ?? this.fgNeutral,
      fgNeutralInverted: fgNeutralInverted ?? this.fgNeutralInverted,
      fgNeutralMuted: fgNeutralMuted ?? this.fgNeutralMuted,
      fgNeutralSubtle: fgNeutralSubtle ?? this.fgNeutralSubtle,
      fgOnBrandSolid: fgOnBrandSolid ?? this.fgOnBrandSolid,
      fgOnCriticalSolid: fgOnCriticalSolid ?? this.fgOnCriticalSolid,
      fgOnInformativeSolid: fgOnInformativeSolid ?? this.fgOnInformativeSolid,
      fgOnNeutralSolid: fgOnNeutralSolid ?? this.fgOnNeutralSolid,
      fgOnPositiveSolid: fgOnPositiveSolid ?? this.fgOnPositiveSolid,
      fgOnWarningSolid: fgOnWarningSolid ?? this.fgOnWarningSolid,
      fgPlaceholder: fgPlaceholder ?? this.fgPlaceholder,
      fgPositive: fgPositive ?? this.fgPositive,
      fgPositiveContrast: fgPositiveContrast ?? this.fgPositiveContrast,
      fgWarning: fgWarning ?? this.fgWarning,
      fgWarningContrast: fgWarningContrast ?? this.fgWarningContrast,
      bgBrandSolid: bgBrandSolid ?? this.bgBrandSolid,
      bgBrandSolidPressed: bgBrandSolidPressed ?? this.bgBrandSolidPressed,
      bgBrandWeak: bgBrandWeak ?? this.bgBrandWeak,
      bgBrandWeakPressed: bgBrandWeakPressed ?? this.bgBrandWeakPressed,
      bgCriticalSolid: bgCriticalSolid ?? this.bgCriticalSolid,
      bgCriticalSolidPressed:
          bgCriticalSolidPressed ?? this.bgCriticalSolidPressed,
      bgCriticalWeak: bgCriticalWeak ?? this.bgCriticalWeak,
      bgCriticalWeakPressed:
          bgCriticalWeakPressed ?? this.bgCriticalWeakPressed,
      bgDisabled: bgDisabled ?? this.bgDisabled,
      bgInformativeSolid: bgInformativeSolid ?? this.bgInformativeSolid,
      bgInformativeSolidPressed:
          bgInformativeSolidPressed ?? this.bgInformativeSolidPressed,
      bgInformativeWeak: bgInformativeWeak ?? this.bgInformativeWeak,
      bgInformativeWeakPressed:
          bgInformativeWeakPressed ?? this.bgInformativeWeakPressed,
      bgLayerBasement: bgLayerBasement ?? this.bgLayerBasement,
      bgLayer: bgLayer ?? this.bgLayer,
      bgLayerDefaultPressed:
          bgLayerDefaultPressed ?? this.bgLayerDefaultPressed,
      bgLayerFloating: bgLayerFloating ?? this.bgLayerFloating,
      bgLayerFloatingPressed:
          bgLayerFloatingPressed ?? this.bgLayerFloatingPressed,
      bgMagicWeak: bgMagicWeak ?? this.bgMagicWeak,
      bgNeutralInverted: bgNeutralInverted ?? this.bgNeutralInverted,
      bgNeutralInvertedPressed:
          bgNeutralInvertedPressed ?? this.bgNeutralInvertedPressed,
      bgNeutralMuted: bgNeutralMuted ?? this.bgNeutralMuted,
      bgNeutralSolid: bgNeutralSolid ?? this.bgNeutralSolid,
      bgNeutralSolidPressed:
          bgNeutralSolidPressed ?? this.bgNeutralSolidPressed,
      bgNeutralSolidMuted: bgNeutralSolidMuted ?? this.bgNeutralSolidMuted,
      bgNeutralSolidMutedPressed:
          bgNeutralSolidMutedPressed ?? this.bgNeutralSolidMutedPressed,
      bgNeutralSubtle: bgNeutralSubtle ?? this.bgNeutralSubtle,
      bgNeutralWeak: bgNeutralWeak ?? this.bgNeutralWeak,
      bgNeutralWeakAlpha: bgNeutralWeakAlpha ?? this.bgNeutralWeakAlpha,
      bgNeutralWeakAlphaPressed:
          bgNeutralWeakAlphaPressed ?? this.bgNeutralWeakAlphaPressed,
      bgNeutralWeakPressed: bgNeutralWeakPressed ?? this.bgNeutralWeakPressed,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      bgOverlayMuted: bgOverlayMuted ?? this.bgOverlayMuted,
      bgPositiveSolid: bgPositiveSolid ?? this.bgPositiveSolid,
      bgPositiveSolidPressed:
          bgPositiveSolidPressed ?? this.bgPositiveSolidPressed,
      bgPositiveWeak: bgPositiveWeak ?? this.bgPositiveWeak,
      bgPositiveWeakPressed:
          bgPositiveWeakPressed ?? this.bgPositiveWeakPressed,
      bgTransparent: bgTransparent ?? this.bgTransparent,
      bgTransparentPressed: bgTransparentPressed ?? this.bgTransparentPressed,
      bgTransparentSelected:
          bgTransparentSelected ?? this.bgTransparentSelected,
      bgTransparentSelectedPressed:
          bgTransparentSelectedPressed ?? this.bgTransparentSelectedPressed,
      bgWarningSolid: bgWarningSolid ?? this.bgWarningSolid,
      bgWarningSolidPressed:
          bgWarningSolidPressed ?? this.bgWarningSolidPressed,
      bgWarningWeak: bgWarningWeak ?? this.bgWarningWeak,
      bgWarningWeakPressed: bgWarningWeakPressed ?? this.bgWarningWeakPressed,
      strokeBrandSolid: strokeBrandSolid ?? this.strokeBrandSolid,
      strokeBrandWeak: strokeBrandWeak ?? this.strokeBrandWeak,
      strokeCriticalSolid: strokeCriticalSolid ?? this.strokeCriticalSolid,
      strokeCriticalWeak: strokeCriticalWeak ?? this.strokeCriticalWeak,
      strokeFocusRing: strokeFocusRing ?? this.strokeFocusRing,
      strokeInformativeSolid:
          strokeInformativeSolid ?? this.strokeInformativeSolid,
      strokeInformativeWeak:
          strokeInformativeWeak ?? this.strokeInformativeWeak,
      strokeNeutralContrast:
          strokeNeutralContrast ?? this.strokeNeutralContrast,
      strokeNeutralMuted: strokeNeutralMuted ?? this.strokeNeutralMuted,
      strokeNeutralSolid: strokeNeutralSolid ?? this.strokeNeutralSolid,
      strokeNeutralSubtle: strokeNeutralSubtle ?? this.strokeNeutralSubtle,
      strokeNeutralWeak: strokeNeutralWeak ?? this.strokeNeutralWeak,
      strokePositiveSolid: strokePositiveSolid ?? this.strokePositiveSolid,
      strokePositiveWeak: strokePositiveWeak ?? this.strokePositiveWeak,
      strokeWarningSolid: strokeWarningSolid ?? this.strokeWarningSolid,
      strokeWarningWeak: strokeWarningWeak ?? this.strokeWarningWeak,
      mannerTempL1Bg: mannerTempL1Bg ?? this.mannerTempL1Bg,
      mannerTempL1Text: mannerTempL1Text ?? this.mannerTempL1Text,
      mannerTempL10Bg: mannerTempL10Bg ?? this.mannerTempL10Bg,
      mannerTempL10Text: mannerTempL10Text ?? this.mannerTempL10Text,
      mannerTempL2Bg: mannerTempL2Bg ?? this.mannerTempL2Bg,
      mannerTempL2Text: mannerTempL2Text ?? this.mannerTempL2Text,
      mannerTempL3Bg: mannerTempL3Bg ?? this.mannerTempL3Bg,
      mannerTempL3Text: mannerTempL3Text ?? this.mannerTempL3Text,
      mannerTempL4Bg: mannerTempL4Bg ?? this.mannerTempL4Bg,
      mannerTempL4Text: mannerTempL4Text ?? this.mannerTempL4Text,
      mannerTempL5Bg: mannerTempL5Bg ?? this.mannerTempL5Bg,
      mannerTempL5Text: mannerTempL5Text ?? this.mannerTempL5Text,
      mannerTempL6Bg: mannerTempL6Bg ?? this.mannerTempL6Bg,
      mannerTempL6Text: mannerTempL6Text ?? this.mannerTempL6Text,
      mannerTempL7Bg: mannerTempL7Bg ?? this.mannerTempL7Bg,
      mannerTempL7Text: mannerTempL7Text ?? this.mannerTempL7Text,
      mannerTempL8Bg: mannerTempL8Bg ?? this.mannerTempL8Bg,
      mannerTempL8Text: mannerTempL8Text ?? this.mannerTempL8Text,
      mannerTempL9Bg: mannerTempL9Bg ?? this.mannerTempL9Bg,
      mannerTempL9Text: mannerTempL9Text ?? this.mannerTempL9Text,
      bannerBlue: bannerBlue ?? this.bannerBlue,
      bannerCoolGray: bannerCoolGray ?? this.bannerCoolGray,
      bannerGreen: bannerGreen ?? this.bannerGreen,
      bannerOrange: bannerOrange ?? this.bannerOrange,
      bannerPink: bannerPink ?? this.bannerPink,
      bannerPurple: bannerPurple ?? this.bannerPurple,
      bannerRed: bannerRed ?? this.bannerRed,
      bannerTeal: bannerTeal ?? this.bannerTeal,
      bannerWarmGray: bannerWarmGray ?? this.bannerWarmGray,
      bannerYellow: bannerYellow ?? this.bannerYellow,
    );
  }

  @override
  SeedColors lerp(covariant SeedColors? other, double t) {
    if (other == null) {
      return this;
    }
    return SeedColors(
      palette: palette.lerp(other.palette, t),
      fgBrand: Color.lerp(fgBrand, other.fgBrand, t)!,
      fgBrandContrast: Color.lerp(fgBrandContrast, other.fgBrandContrast, t)!,
      fgCritical: Color.lerp(fgCritical, other.fgCritical, t)!,
      fgCriticalContrast:
          Color.lerp(fgCriticalContrast, other.fgCriticalContrast, t)!,
      fgDisabled: Color.lerp(fgDisabled, other.fgDisabled, t)!,
      fgInformative: Color.lerp(fgInformative, other.fgInformative, t)!,
      fgInformativeContrast:
          Color.lerp(fgInformativeContrast, other.fgInformativeContrast, t)!,
      fgNeutral: Color.lerp(fgNeutral, other.fgNeutral, t)!,
      fgNeutralInverted:
          Color.lerp(fgNeutralInverted, other.fgNeutralInverted, t)!,
      fgNeutralMuted: Color.lerp(fgNeutralMuted, other.fgNeutralMuted, t)!,
      fgNeutralSubtle: Color.lerp(fgNeutralSubtle, other.fgNeutralSubtle, t)!,
      fgOnBrandSolid: Color.lerp(fgOnBrandSolid, other.fgOnBrandSolid, t)!,
      fgOnCriticalSolid:
          Color.lerp(fgOnCriticalSolid, other.fgOnCriticalSolid, t)!,
      fgOnInformativeSolid:
          Color.lerp(fgOnInformativeSolid, other.fgOnInformativeSolid, t)!,
      fgOnNeutralSolid:
          Color.lerp(fgOnNeutralSolid, other.fgOnNeutralSolid, t)!,
      fgOnPositiveSolid:
          Color.lerp(fgOnPositiveSolid, other.fgOnPositiveSolid, t)!,
      fgOnWarningSolid:
          Color.lerp(fgOnWarningSolid, other.fgOnWarningSolid, t)!,
      fgPlaceholder: Color.lerp(fgPlaceholder, other.fgPlaceholder, t)!,
      fgPositive: Color.lerp(fgPositive, other.fgPositive, t)!,
      fgPositiveContrast:
          Color.lerp(fgPositiveContrast, other.fgPositiveContrast, t)!,
      fgWarning: Color.lerp(fgWarning, other.fgWarning, t)!,
      fgWarningContrast:
          Color.lerp(fgWarningContrast, other.fgWarningContrast, t)!,
      bgBrandSolid: Color.lerp(bgBrandSolid, other.bgBrandSolid, t)!,
      bgBrandSolidPressed:
          Color.lerp(bgBrandSolidPressed, other.bgBrandSolidPressed, t)!,
      bgBrandWeak: Color.lerp(bgBrandWeak, other.bgBrandWeak, t)!,
      bgBrandWeakPressed:
          Color.lerp(bgBrandWeakPressed, other.bgBrandWeakPressed, t)!,
      bgCriticalSolid: Color.lerp(bgCriticalSolid, other.bgCriticalSolid, t)!,
      bgCriticalSolidPressed:
          Color.lerp(bgCriticalSolidPressed, other.bgCriticalSolidPressed, t)!,
      bgCriticalWeak: Color.lerp(bgCriticalWeak, other.bgCriticalWeak, t)!,
      bgCriticalWeakPressed:
          Color.lerp(bgCriticalWeakPressed, other.bgCriticalWeakPressed, t)!,
      bgDisabled: Color.lerp(bgDisabled, other.bgDisabled, t)!,
      bgInformativeSolid:
          Color.lerp(bgInformativeSolid, other.bgInformativeSolid, t)!,
      bgInformativeSolidPressed: Color.lerp(
          bgInformativeSolidPressed, other.bgInformativeSolidPressed, t)!,
      bgInformativeWeak:
          Color.lerp(bgInformativeWeak, other.bgInformativeWeak, t)!,
      bgInformativeWeakPressed: Color.lerp(
          bgInformativeWeakPressed, other.bgInformativeWeakPressed, t)!,
      bgLayerBasement: Color.lerp(bgLayerBasement, other.bgLayerBasement, t)!,
      bgLayer: Color.lerp(bgLayer, other.bgLayer, t)!,
      bgLayerDefaultPressed:
          Color.lerp(bgLayerDefaultPressed, other.bgLayerDefaultPressed, t)!,
      bgLayerFloating: Color.lerp(bgLayerFloating, other.bgLayerFloating, t)!,
      bgLayerFloatingPressed:
          Color.lerp(bgLayerFloatingPressed, other.bgLayerFloatingPressed, t)!,
      bgMagicWeak: Color.lerp(bgMagicWeak, other.bgMagicWeak, t)!,
      bgNeutralInverted:
          Color.lerp(bgNeutralInverted, other.bgNeutralInverted, t)!,
      bgNeutralInvertedPressed: Color.lerp(
          bgNeutralInvertedPressed, other.bgNeutralInvertedPressed, t)!,
      bgNeutralMuted: Color.lerp(bgNeutralMuted, other.bgNeutralMuted, t)!,
      bgNeutralSolid: Color.lerp(bgNeutralSolid, other.bgNeutralSolid, t)!,
      bgNeutralSolidPressed:
          Color.lerp(bgNeutralSolidPressed, other.bgNeutralSolidPressed, t)!,
      bgNeutralSolidMuted:
          Color.lerp(bgNeutralSolidMuted, other.bgNeutralSolidMuted, t)!,
      bgNeutralSolidMutedPressed: Color.lerp(
          bgNeutralSolidMutedPressed, other.bgNeutralSolidMutedPressed, t)!,
      bgNeutralSubtle: Color.lerp(bgNeutralSubtle, other.bgNeutralSubtle, t)!,
      bgNeutralWeak: Color.lerp(bgNeutralWeak, other.bgNeutralWeak, t)!,
      bgNeutralWeakAlpha:
          Color.lerp(bgNeutralWeakAlpha, other.bgNeutralWeakAlpha, t)!,
      bgNeutralWeakAlphaPressed: Color.lerp(
          bgNeutralWeakAlphaPressed, other.bgNeutralWeakAlphaPressed, t)!,
      bgNeutralWeakPressed:
          Color.lerp(bgNeutralWeakPressed, other.bgNeutralWeakPressed, t)!,
      bgOverlay: Color.lerp(bgOverlay, other.bgOverlay, t)!,
      bgOverlayMuted: Color.lerp(bgOverlayMuted, other.bgOverlayMuted, t)!,
      bgPositiveSolid: Color.lerp(bgPositiveSolid, other.bgPositiveSolid, t)!,
      bgPositiveSolidPressed:
          Color.lerp(bgPositiveSolidPressed, other.bgPositiveSolidPressed, t)!,
      bgPositiveWeak: Color.lerp(bgPositiveWeak, other.bgPositiveWeak, t)!,
      bgPositiveWeakPressed:
          Color.lerp(bgPositiveWeakPressed, other.bgPositiveWeakPressed, t)!,
      bgTransparent: Color.lerp(bgTransparent, other.bgTransparent, t)!,
      bgTransparentPressed:
          Color.lerp(bgTransparentPressed, other.bgTransparentPressed, t)!,
      bgTransparentSelected:
          Color.lerp(bgTransparentSelected, other.bgTransparentSelected, t)!,
      bgTransparentSelectedPressed: Color.lerp(
          bgTransparentSelectedPressed, other.bgTransparentSelectedPressed, t)!,
      bgWarningSolid: Color.lerp(bgWarningSolid, other.bgWarningSolid, t)!,
      bgWarningSolidPressed:
          Color.lerp(bgWarningSolidPressed, other.bgWarningSolidPressed, t)!,
      bgWarningWeak: Color.lerp(bgWarningWeak, other.bgWarningWeak, t)!,
      bgWarningWeakPressed:
          Color.lerp(bgWarningWeakPressed, other.bgWarningWeakPressed, t)!,
      strokeBrandSolid:
          Color.lerp(strokeBrandSolid, other.strokeBrandSolid, t)!,
      strokeBrandWeak: Color.lerp(strokeBrandWeak, other.strokeBrandWeak, t)!,
      strokeCriticalSolid:
          Color.lerp(strokeCriticalSolid, other.strokeCriticalSolid, t)!,
      strokeCriticalWeak:
          Color.lerp(strokeCriticalWeak, other.strokeCriticalWeak, t)!,
      strokeFocusRing: Color.lerp(strokeFocusRing, other.strokeFocusRing, t)!,
      strokeInformativeSolid:
          Color.lerp(strokeInformativeSolid, other.strokeInformativeSolid, t)!,
      strokeInformativeWeak:
          Color.lerp(strokeInformativeWeak, other.strokeInformativeWeak, t)!,
      strokeNeutralContrast:
          Color.lerp(strokeNeutralContrast, other.strokeNeutralContrast, t)!,
      strokeNeutralMuted:
          Color.lerp(strokeNeutralMuted, other.strokeNeutralMuted, t)!,
      strokeNeutralSolid:
          Color.lerp(strokeNeutralSolid, other.strokeNeutralSolid, t)!,
      strokeNeutralSubtle:
          Color.lerp(strokeNeutralSubtle, other.strokeNeutralSubtle, t)!,
      strokeNeutralWeak:
          Color.lerp(strokeNeutralWeak, other.strokeNeutralWeak, t)!,
      strokePositiveSolid:
          Color.lerp(strokePositiveSolid, other.strokePositiveSolid, t)!,
      strokePositiveWeak:
          Color.lerp(strokePositiveWeak, other.strokePositiveWeak, t)!,
      strokeWarningSolid:
          Color.lerp(strokeWarningSolid, other.strokeWarningSolid, t)!,
      strokeWarningWeak:
          Color.lerp(strokeWarningWeak, other.strokeWarningWeak, t)!,
      mannerTempL1Bg: Color.lerp(mannerTempL1Bg, other.mannerTempL1Bg, t)!,
      mannerTempL1Text:
          Color.lerp(mannerTempL1Text, other.mannerTempL1Text, t)!,
      mannerTempL10Bg: Color.lerp(mannerTempL10Bg, other.mannerTempL10Bg, t)!,
      mannerTempL10Text:
          Color.lerp(mannerTempL10Text, other.mannerTempL10Text, t)!,
      mannerTempL2Bg: Color.lerp(mannerTempL2Bg, other.mannerTempL2Bg, t)!,
      mannerTempL2Text:
          Color.lerp(mannerTempL2Text, other.mannerTempL2Text, t)!,
      mannerTempL3Bg: Color.lerp(mannerTempL3Bg, other.mannerTempL3Bg, t)!,
      mannerTempL3Text:
          Color.lerp(mannerTempL3Text, other.mannerTempL3Text, t)!,
      mannerTempL4Bg: Color.lerp(mannerTempL4Bg, other.mannerTempL4Bg, t)!,
      mannerTempL4Text:
          Color.lerp(mannerTempL4Text, other.mannerTempL4Text, t)!,
      mannerTempL5Bg: Color.lerp(mannerTempL5Bg, other.mannerTempL5Bg, t)!,
      mannerTempL5Text:
          Color.lerp(mannerTempL5Text, other.mannerTempL5Text, t)!,
      mannerTempL6Bg: Color.lerp(mannerTempL6Bg, other.mannerTempL6Bg, t)!,
      mannerTempL6Text:
          Color.lerp(mannerTempL6Text, other.mannerTempL6Text, t)!,
      mannerTempL7Bg: Color.lerp(mannerTempL7Bg, other.mannerTempL7Bg, t)!,
      mannerTempL7Text:
          Color.lerp(mannerTempL7Text, other.mannerTempL7Text, t)!,
      mannerTempL8Bg: Color.lerp(mannerTempL8Bg, other.mannerTempL8Bg, t)!,
      mannerTempL8Text:
          Color.lerp(mannerTempL8Text, other.mannerTempL8Text, t)!,
      mannerTempL9Bg: Color.lerp(mannerTempL9Bg, other.mannerTempL9Bg, t)!,
      mannerTempL9Text:
          Color.lerp(mannerTempL9Text, other.mannerTempL9Text, t)!,
      bannerBlue: Color.lerp(bannerBlue, other.bannerBlue, t)!,
      bannerCoolGray: Color.lerp(bannerCoolGray, other.bannerCoolGray, t)!,
      bannerGreen: Color.lerp(bannerGreen, other.bannerGreen, t)!,
      bannerOrange: Color.lerp(bannerOrange, other.bannerOrange, t)!,
      bannerPink: Color.lerp(bannerPink, other.bannerPink, t)!,
      bannerPurple: Color.lerp(bannerPurple, other.bannerPurple, t)!,
      bannerRed: Color.lerp(bannerRed, other.bannerRed, t)!,
      bannerTeal: Color.lerp(bannerTeal, other.bannerTeal, t)!,
      bannerWarmGray: Color.lerp(bannerWarmGray, other.bannerWarmGray, t)!,
      bannerYellow: Color.lerp(bannerYellow, other.bannerYellow, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedColors &&
        other.palette == palette &&
        other.fgBrand == fgBrand &&
        other.fgBrandContrast == fgBrandContrast &&
        other.fgCritical == fgCritical &&
        other.fgCriticalContrast == fgCriticalContrast &&
        other.fgDisabled == fgDisabled &&
        other.fgInformative == fgInformative &&
        other.fgInformativeContrast == fgInformativeContrast &&
        other.fgNeutral == fgNeutral &&
        other.fgNeutralInverted == fgNeutralInverted &&
        other.fgNeutralMuted == fgNeutralMuted &&
        other.fgNeutralSubtle == fgNeutralSubtle &&
        other.fgOnBrandSolid == fgOnBrandSolid &&
        other.fgOnCriticalSolid == fgOnCriticalSolid &&
        other.fgOnInformativeSolid == fgOnInformativeSolid &&
        other.fgOnNeutralSolid == fgOnNeutralSolid &&
        other.fgOnPositiveSolid == fgOnPositiveSolid &&
        other.fgOnWarningSolid == fgOnWarningSolid &&
        other.fgPlaceholder == fgPlaceholder &&
        other.fgPositive == fgPositive &&
        other.fgPositiveContrast == fgPositiveContrast &&
        other.fgWarning == fgWarning &&
        other.fgWarningContrast == fgWarningContrast &&
        other.bgBrandSolid == bgBrandSolid &&
        other.bgBrandSolidPressed == bgBrandSolidPressed &&
        other.bgBrandWeak == bgBrandWeak &&
        other.bgBrandWeakPressed == bgBrandWeakPressed &&
        other.bgCriticalSolid == bgCriticalSolid &&
        other.bgCriticalSolidPressed == bgCriticalSolidPressed &&
        other.bgCriticalWeak == bgCriticalWeak &&
        other.bgCriticalWeakPressed == bgCriticalWeakPressed &&
        other.bgDisabled == bgDisabled &&
        other.bgInformativeSolid == bgInformativeSolid &&
        other.bgInformativeSolidPressed == bgInformativeSolidPressed &&
        other.bgInformativeWeak == bgInformativeWeak &&
        other.bgInformativeWeakPressed == bgInformativeWeakPressed &&
        other.bgLayerBasement == bgLayerBasement &&
        other.bgLayer == bgLayer &&
        other.bgLayerDefaultPressed == bgLayerDefaultPressed &&
        other.bgLayerFloating == bgLayerFloating &&
        other.bgLayerFloatingPressed == bgLayerFloatingPressed &&
        other.bgMagicWeak == bgMagicWeak &&
        other.bgNeutralInverted == bgNeutralInverted &&
        other.bgNeutralInvertedPressed == bgNeutralInvertedPressed &&
        other.bgNeutralMuted == bgNeutralMuted &&
        other.bgNeutralSolid == bgNeutralSolid &&
        other.bgNeutralSolidPressed == bgNeutralSolidPressed &&
        other.bgNeutralSolidMuted == bgNeutralSolidMuted &&
        other.bgNeutralSolidMutedPressed == bgNeutralSolidMutedPressed &&
        other.bgNeutralSubtle == bgNeutralSubtle &&
        other.bgNeutralWeak == bgNeutralWeak &&
        other.bgNeutralWeakAlpha == bgNeutralWeakAlpha &&
        other.bgNeutralWeakAlphaPressed == bgNeutralWeakAlphaPressed &&
        other.bgNeutralWeakPressed == bgNeutralWeakPressed &&
        other.bgOverlay == bgOverlay &&
        other.bgOverlayMuted == bgOverlayMuted &&
        other.bgPositiveSolid == bgPositiveSolid &&
        other.bgPositiveSolidPressed == bgPositiveSolidPressed &&
        other.bgPositiveWeak == bgPositiveWeak &&
        other.bgPositiveWeakPressed == bgPositiveWeakPressed &&
        other.bgTransparent == bgTransparent &&
        other.bgTransparentPressed == bgTransparentPressed &&
        other.bgTransparentSelected == bgTransparentSelected &&
        other.bgTransparentSelectedPressed == bgTransparentSelectedPressed &&
        other.bgWarningSolid == bgWarningSolid &&
        other.bgWarningSolidPressed == bgWarningSolidPressed &&
        other.bgWarningWeak == bgWarningWeak &&
        other.bgWarningWeakPressed == bgWarningWeakPressed &&
        other.strokeBrandSolid == strokeBrandSolid &&
        other.strokeBrandWeak == strokeBrandWeak &&
        other.strokeCriticalSolid == strokeCriticalSolid &&
        other.strokeCriticalWeak == strokeCriticalWeak &&
        other.strokeFocusRing == strokeFocusRing &&
        other.strokeInformativeSolid == strokeInformativeSolid &&
        other.strokeInformativeWeak == strokeInformativeWeak &&
        other.strokeNeutralContrast == strokeNeutralContrast &&
        other.strokeNeutralMuted == strokeNeutralMuted &&
        other.strokeNeutralSolid == strokeNeutralSolid &&
        other.strokeNeutralSubtle == strokeNeutralSubtle &&
        other.strokeNeutralWeak == strokeNeutralWeak &&
        other.strokePositiveSolid == strokePositiveSolid &&
        other.strokePositiveWeak == strokePositiveWeak &&
        other.strokeWarningSolid == strokeWarningSolid &&
        other.strokeWarningWeak == strokeWarningWeak &&
        other.mannerTempL1Bg == mannerTempL1Bg &&
        other.mannerTempL1Text == mannerTempL1Text &&
        other.mannerTempL10Bg == mannerTempL10Bg &&
        other.mannerTempL10Text == mannerTempL10Text &&
        other.mannerTempL2Bg == mannerTempL2Bg &&
        other.mannerTempL2Text == mannerTempL2Text &&
        other.mannerTempL3Bg == mannerTempL3Bg &&
        other.mannerTempL3Text == mannerTempL3Text &&
        other.mannerTempL4Bg == mannerTempL4Bg &&
        other.mannerTempL4Text == mannerTempL4Text &&
        other.mannerTempL5Bg == mannerTempL5Bg &&
        other.mannerTempL5Text == mannerTempL5Text &&
        other.mannerTempL6Bg == mannerTempL6Bg &&
        other.mannerTempL6Text == mannerTempL6Text &&
        other.mannerTempL7Bg == mannerTempL7Bg &&
        other.mannerTempL7Text == mannerTempL7Text &&
        other.mannerTempL8Bg == mannerTempL8Bg &&
        other.mannerTempL8Text == mannerTempL8Text &&
        other.mannerTempL9Bg == mannerTempL9Bg &&
        other.mannerTempL9Text == mannerTempL9Text &&
        other.bannerBlue == bannerBlue &&
        other.bannerCoolGray == bannerCoolGray &&
        other.bannerGreen == bannerGreen &&
        other.bannerOrange == bannerOrange &&
        other.bannerPink == bannerPink &&
        other.bannerPurple == bannerPurple &&
        other.bannerRed == bannerRed &&
        other.bannerTeal == bannerTeal &&
        other.bannerWarmGray == bannerWarmGray &&
        other.bannerYellow == bannerYellow;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        palette,
        fgBrand,
        fgBrandContrast,
        fgCritical,
        fgCriticalContrast,
        fgDisabled,
        fgInformative,
        fgInformativeContrast,
        fgNeutral,
        fgNeutralInverted,
        fgNeutralMuted,
        fgNeutralSubtle,
        fgOnBrandSolid,
        fgOnCriticalSolid,
        fgOnInformativeSolid,
        fgOnNeutralSolid,
        fgOnPositiveSolid,
        fgOnWarningSolid,
        fgPlaceholder,
        fgPositive,
        fgPositiveContrast,
        fgWarning,
        fgWarningContrast,
        bgBrandSolid,
        bgBrandSolidPressed,
        bgBrandWeak,
        bgBrandWeakPressed,
        bgCriticalSolid,
        bgCriticalSolidPressed,
        bgCriticalWeak,
        bgCriticalWeakPressed,
        bgDisabled,
        bgInformativeSolid,
        bgInformativeSolidPressed,
        bgInformativeWeak,
        bgInformativeWeakPressed,
        bgLayerBasement,
        bgLayer,
        bgLayerDefaultPressed,
        bgLayerFloating,
        bgLayerFloatingPressed,
        bgMagicWeak,
        bgNeutralInverted,
        bgNeutralInvertedPressed,
        bgNeutralMuted,
        bgNeutralSolid,
        bgNeutralSolidPressed,
        bgNeutralSolidMuted,
        bgNeutralSolidMutedPressed,
        bgNeutralSubtle,
        bgNeutralWeak,
        bgNeutralWeakAlpha,
        bgNeutralWeakAlphaPressed,
        bgNeutralWeakPressed,
        bgOverlay,
        bgOverlayMuted,
        bgPositiveSolid,
        bgPositiveSolidPressed,
        bgPositiveWeak,
        bgPositiveWeakPressed,
        bgTransparent,
        bgTransparentPressed,
        bgTransparentSelected,
        bgTransparentSelectedPressed,
        bgWarningSolid,
        bgWarningSolidPressed,
        bgWarningWeak,
        bgWarningWeakPressed,
        strokeBrandSolid,
        strokeBrandWeak,
        strokeCriticalSolid,
        strokeCriticalWeak,
        strokeFocusRing,
        strokeInformativeSolid,
        strokeInformativeWeak,
        strokeNeutralContrast,
        strokeNeutralMuted,
        strokeNeutralSolid,
        strokeNeutralSubtle,
        strokeNeutralWeak,
        strokePositiveSolid,
        strokePositiveWeak,
        strokeWarningSolid,
        strokeWarningWeak,
        mannerTempL1Bg,
        mannerTempL1Text,
        mannerTempL10Bg,
        mannerTempL10Text,
        mannerTempL2Bg,
        mannerTempL2Text,
        mannerTempL3Bg,
        mannerTempL3Text,
        mannerTempL4Bg,
        mannerTempL4Text,
        mannerTempL5Bg,
        mannerTempL5Text,
        mannerTempL6Bg,
        mannerTempL6Text,
        mannerTempL7Bg,
        mannerTempL7Text,
        mannerTempL8Bg,
        mannerTempL8Text,
        mannerTempL9Bg,
        mannerTempL9Text,
        bannerBlue,
        bannerCoolGray,
        bannerGreen,
        bannerOrange,
        bannerPink,
        bannerPurple,
        bannerRed,
        bannerTeal,
        bannerWarmGray,
        bannerYellow,
      ]);
}
