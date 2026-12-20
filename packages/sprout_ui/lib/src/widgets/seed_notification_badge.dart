import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedNotificationBadgeSize { small, large }

enum SeedNotificationBadgeTone { brand }

const double _dotSize = 6;
const double _largeMinWidth = 18;
const double _largeMinHeight = 18;
const double _largePaddingX = 4;
const double _largePaddingY = 0;
const int _maxLabelLength = 4;

class SeedNotificationBadge extends StatelessWidget {
  const SeedNotificationBadge({
    super.key,
    this.label,
    this.count,
    this.maxCount = 999,
    this.size = SeedNotificationBadgeSize.large,
    this.tone = SeedNotificationBadgeTone.brand,
    this.semanticLabel,
  })  : assert(label == null || count == null,
            'Provide either label or count, not both.'),
        assert(label == null || label.length <= _maxLabelLength,
            'SeedNotificationBadge label supports at most 4 characters.'),
        assert(maxCount >= 1, 'maxCount must be greater than zero.'),
        assert(count == null || count >= 0,
            'SeedNotificationBadge count must not be negative.'),
        assert(
          size != SeedNotificationBadgeSize.large ||
              label != null ||
              count != null,
          'Large SeedNotificationBadge requires a label or count.',
        );

  final String? label;
  final int? count;
  final int maxCount;
  final SeedNotificationBadgeSize size;
  final SeedNotificationBadgeTone tone;
  final String? semanticLabel;

  String? _resolvedLabel() {
    if (count != null) {
      final int value = count!;
      if (value <= 0) {
        return null;
      }
      final String formatted =
          value > maxCount ? '$maxCount+' : value.toString();
      if (formatted.length > _maxLabelLength) {
        return '${formatted.substring(0, _maxLabelLength - 1)}+';
      }
      return formatted;
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Color backgroundColor = colors.bgBrandSolid;
    final Color labelColor = colors.fgOnBrandSolid;
    if (size == SeedNotificationBadgeSize.small) {
      final Widget dot = SizedBox(
        width: _dotSize,
        height: _dotSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(radii.full),
          ),
        ),
      );
      return Semantics(
        container: true,
        label: semanticLabel,
        child: dot,
      );
    }
    final String? text = _resolvedLabel();
    if (text == null) {
      return const SizedBox.shrink();
    }
    final TextStyle textStyle = SeedTypography.fromScale(
      1,
      weight: SeedTypography.bold,
    ).copyWith(color: labelColor);
    final Widget badge = Container(
      constraints: const BoxConstraints(
        minWidth: _largeMinWidth,
        minHeight: _largeMinHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _largePaddingX,
        vertical: _largePaddingY,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radii.full),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: textStyle,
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
