import 'package:material_ui/material_ui.dart';

@immutable
class SeedTypography extends ThemeExtension<SeedTypography> {
  const SeedTypography({
    this.screenTitle = const TextStyle(
      fontSize: 26,
      letterSpacing: 0,
      height: 35 / 26,
      fontWeight: SeedTypography.bold,
    ),
    this.sectionTitle = const TextStyle(
      fontSize: 22,
      letterSpacing: 0,
      height: 30 / 22,
      fontWeight: SeedTypography.bold,
    ),
    this.title = const TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      height: 22 / 16,
      fontWeight: SeedTypography.bold,
    ),
    this.articleBody = const TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      height: 24 / 16,
      fontWeight: SeedTypography.regular,
    ),
    this.articleNote = const TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      height: 22 / 14,
      fontWeight: SeedTypography.regular,
    ),
    this.body = const TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      height: 22 / 16,
      fontWeight: SeedTypography.regular,
    ),
    this.bodySmall = const TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      height: 19 / 14,
      fontWeight: SeedTypography.regular,
    ),
    this.label = const TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      height: 19 / 14,
      fontWeight: SeedTypography.medium,
    ),
    this.labelStrong = const TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      height: 19 / 14,
      fontWeight: SeedTypography.bold,
    ),
    this.caption = const TextStyle(
      fontSize: 13,
      letterSpacing: 0,
      height: 18 / 13,
      fontWeight: SeedTypography.regular,
    ),
    this.buttonLarge = const TextStyle(
      fontSize: 18,
      letterSpacing: 0,
      height: 24 / 18,
      fontWeight: SeedTypography.bold,
    ),
    this.buttonXSmall = const TextStyle(
      fontSize: 13,
      letterSpacing: 0,
      height: 18 / 13,
      fontWeight: SeedTypography.bold,
    ),
  });

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight bold = FontWeight.w700;

  static const List<double> _fontSizes = <double>[
    11,
    12,
    13,
    14,
    16,
    18,
    20,
    22,
    24,
    26,
    28,
    32,
    40,
    48,
  ];

  static const List<double> _lineHeights = <double>[
    15,
    16,
    18,
    19,
    22,
    24,
    27,
    30,
    32,
    35,
    38,
    42,
    52,
    60,
  ];

  static const SeedTypography standard = SeedTypography();

  static TextStyle fromScale(int scale, {FontWeight weight = regular}) {
    assert(scale >= 1 && scale <= 14);
    final double fontSize = _fontSizes[scale - 1];
    final double lineHeight = _lineHeights[scale - 1];
    return TextStyle(
      fontSize: fontSize,
      letterSpacing: 0,
      height: lineHeight / fontSize,
      fontWeight: weight,
    );
  }

  static SeedTypography of(BuildContext context) {
    return Theme.of(context).extension<SeedTypography>() ?? standard;
  }

  final TextStyle screenTitle;
  final TextStyle sectionTitle;
  final TextStyle title;
  final TextStyle articleBody;
  final TextStyle articleNote;
  final TextStyle body;
  final TextStyle bodySmall;
  final TextStyle label;
  final TextStyle labelStrong;
  final TextStyle caption;
  final TextStyle buttonLarge;
  final TextStyle buttonXSmall;

  @override
  SeedTypography copyWith({
    TextStyle? screenTitle,
    TextStyle? sectionTitle,
    TextStyle? title,
    TextStyle? articleBody,
    TextStyle? articleNote,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? labelStrong,
    TextStyle? caption,
    TextStyle? buttonLarge,
    TextStyle? buttonXSmall,
  }) {
    return SeedTypography(
      screenTitle: screenTitle ?? this.screenTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      title: title ?? this.title,
      articleBody: articleBody ?? this.articleBody,
      articleNote: articleNote ?? this.articleNote,
      body: body ?? this.body,
      bodySmall: bodySmall ?? this.bodySmall,
      label: label ?? this.label,
      labelStrong: labelStrong ?? this.labelStrong,
      caption: caption ?? this.caption,
      buttonLarge: buttonLarge ?? this.buttonLarge,
      buttonXSmall: buttonXSmall ?? this.buttonXSmall,
    );
  }

  @override
  SeedTypography lerp(covariant SeedTypography? other, double t) {
    if (other == null) {
      return this;
    }
    return SeedTypography(
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      articleBody: TextStyle.lerp(articleBody, other.articleBody, t)!,
      articleNote: TextStyle.lerp(articleNote, other.articleNote, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      labelStrong: TextStyle.lerp(labelStrong, other.labelStrong, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      buttonLarge: TextStyle.lerp(buttonLarge, other.buttonLarge, t)!,
      buttonXSmall: TextStyle.lerp(buttonXSmall, other.buttonXSmall, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedTypography &&
        other.screenTitle == screenTitle &&
        other.sectionTitle == sectionTitle &&
        other.title == title &&
        other.articleBody == articleBody &&
        other.articleNote == articleNote &&
        other.body == body &&
        other.bodySmall == bodySmall &&
        other.label == label &&
        other.labelStrong == labelStrong &&
        other.caption == caption &&
        other.buttonLarge == buttonLarge &&
        other.buttonXSmall == buttonXSmall;
  }

  @override
  int get hashCode => Object.hash(
        screenTitle,
        sectionTitle,
        title,
        articleBody,
        articleNote,
        body,
        bodySmall,
        label,
        labelStrong,
        caption,
        buttonLarge,
        buttonXSmall,
      );
}
