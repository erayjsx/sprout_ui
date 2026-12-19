import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedMannerTempLevel { l1, l2, l3, l4, l5, l6, l7, l8, l9, l10 }

const double _mannerTempGap = 4;
const double _mannerTempEmoteSize = 32;
const double _mannerTempEmoteBleed = 4;
const double _mannerTempEmoteLayoutSize =
    _mannerTempEmoteSize - _mannerTempEmoteBleed * 2;
const double _badgeMinHeight = 20;
const double _badgePaddingX = 6;
const double _badgePaddingY = 2;
const int _badgeLabelScale = 1;
const int _mannerTempLabelScale = 5;

SeedMannerTempLevel seedMannerTempToLevel(double temperature) {
  if (temperature.isNaN) {
    throw ArgumentError.value(
        temperature, 'temperature', 'Invalid manner temperature');
  }
  if (temperature < 30) {
    return SeedMannerTempLevel.l1;
  }
  if (temperature < 36) {
    return SeedMannerTempLevel.l2;
  }
  if (temperature < 36.5) {
    return SeedMannerTempLevel.l3;
  }
  if (temperature < 37) {
    return SeedMannerTempLevel.l4;
  }
  if (temperature < 40) {
    return SeedMannerTempLevel.l5;
  }
  if (temperature < 45) {
    return SeedMannerTempLevel.l6;
  }
  if (temperature < 55) {
    return SeedMannerTempLevel.l7;
  }
  if (temperature < 65) {
    return SeedMannerTempLevel.l8;
  }
  if (temperature < 80) {
    return SeedMannerTempLevel.l9;
  }
  return SeedMannerTempLevel.l10;
}

String _formatMannerTemperature(double temperature) {
  if (temperature.isFinite && temperature == temperature.roundToDouble()) {
    return '${temperature.toInt()}°C';
  }
  return '$temperature°C';
}

IconData _emoteIconForLevel(SeedMannerTempLevel level) {
  switch (level) {
    case SeedMannerTempLevel.l1:
      return Icons.sentiment_very_dissatisfied;
    case SeedMannerTempLevel.l2:
      return Icons.sentiment_dissatisfied;
    case SeedMannerTempLevel.l3:
    case SeedMannerTempLevel.l4:
      return Icons.sentiment_neutral;
    case SeedMannerTempLevel.l5:
    case SeedMannerTempLevel.l6:
      return Icons.sentiment_satisfied;
    case SeedMannerTempLevel.l7:
    case SeedMannerTempLevel.l8:
      return Icons.sentiment_satisfied_alt;
    case SeedMannerTempLevel.l9:
    case SeedMannerTempLevel.l10:
      return Icons.sentiment_very_satisfied;
  }
}

extension SeedMannerTempLevelColors on SeedMannerTempLevel {
  Color textColor(SeedColors colors) {
    switch (this) {
      case SeedMannerTempLevel.l1:
        return colors.mannerTempL1Text;
      case SeedMannerTempLevel.l2:
        return colors.mannerTempL2Text;
      case SeedMannerTempLevel.l3:
        return colors.mannerTempL3Text;
      case SeedMannerTempLevel.l4:
        return colors.mannerTempL4Text;
      case SeedMannerTempLevel.l5:
        return colors.mannerTempL5Text;
      case SeedMannerTempLevel.l6:
        return colors.mannerTempL6Text;
      case SeedMannerTempLevel.l7:
        return colors.mannerTempL7Text;
      case SeedMannerTempLevel.l8:
        return colors.mannerTempL8Text;
      case SeedMannerTempLevel.l9:
        return colors.mannerTempL9Text;
      case SeedMannerTempLevel.l10:
        return colors.mannerTempL10Text;
    }
  }

  Color backgroundColor(SeedColors colors) {
    switch (this) {
      case SeedMannerTempLevel.l1:
        return colors.mannerTempL1Bg;
      case SeedMannerTempLevel.l2:
        return colors.mannerTempL2Bg;
      case SeedMannerTempLevel.l3:
        return colors.mannerTempL3Bg;
      case SeedMannerTempLevel.l4:
        return colors.mannerTempL4Bg;
      case SeedMannerTempLevel.l5:
        return colors.mannerTempL5Bg;
      case SeedMannerTempLevel.l6:
        return colors.mannerTempL6Bg;
      case SeedMannerTempLevel.l7:
        return colors.mannerTempL7Bg;
      case SeedMannerTempLevel.l8:
        return colors.mannerTempL8Bg;
      case SeedMannerTempLevel.l9:
        return colors.mannerTempL9Bg;
      case SeedMannerTempLevel.l10:
        return colors.mannerTempL10Bg;
    }
  }
}

class SeedMannerTemp extends StatelessWidget {
  const SeedMannerTemp({
    super.key,
    required this.temperature,
    this.level,
    this.emote,
    this.showEmote = true,
    this.semanticLabel,
  });

  final double temperature;
  final SeedMannerTempLevel? level;
  final Widget? emote;
  final bool showEmote;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedMannerTempLevel resolvedLevel =
        level ?? seedMannerTempToLevel(temperature);
    final Color textColor = resolvedLevel.textColor(colors);
    final TextStyle labelStyle = SeedTypography.fromScale(
      _mannerTempLabelScale,
      weight: SeedTypography.bold,
    ).copyWith(color: textColor);
    final Widget label = Text(
      _formatMannerTemperature(temperature),
      style: labelStyle,
    );
    final Widget emoteWidget = emote ??
        Icon(
          _emoteIconForLevel(resolvedLevel),
          size: _mannerTempEmoteSize,
          color: textColor,
        );
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        label,
        if (showEmote) ...<Widget>[
          const SizedBox(width: _mannerTempGap),
          ExcludeSemantics(
            child: SizedBox(
              width: _mannerTempEmoteLayoutSize,
              height: _mannerTempEmoteLayoutSize,
              child: OverflowBox(
                minWidth: _mannerTempEmoteSize,
                maxWidth: _mannerTempEmoteSize,
                minHeight: _mannerTempEmoteSize,
                maxHeight: _mannerTempEmoteSize,
                alignment: Alignment.center,
                child: IconTheme(
                  data: IconThemeData(
                    color: textColor,
                    size: _mannerTempEmoteSize,
                  ),
                  child: SizedBox(
                    width: _mannerTempEmoteSize,
                    height: _mannerTempEmoteSize,
                    child: Center(child: emoteWidget),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: content,
    );
  }
}

class SeedMannerTempBadge extends StatelessWidget {
  const SeedMannerTempBadge({
    super.key,
    required this.temperature,
    this.level,
    this.semanticLabel,
  });

  final double temperature;
  final SeedMannerTempLevel? level;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedMannerTempLevel resolvedLevel =
        level ?? seedMannerTempToLevel(temperature);
    final TextStyle labelStyle = SeedTypography.fromScale(
      _badgeLabelScale,
      weight: SeedTypography.bold,
    ).copyWith(color: resolvedLevel.textColor(colors));
    final Widget badge = Container(
      constraints: const BoxConstraints(minHeight: _badgeMinHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: _badgePaddingX,
        vertical: _badgePaddingY,
      ),
      decoration: BoxDecoration(
        color: resolvedLevel.backgroundColor(colors),
        borderRadius: BorderRadius.circular(radii.full),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          _formatMannerTemperature(temperature),
          style: labelStyle,
          textAlign: TextAlign.center,
        ),
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: badge,
    );
  }
}
