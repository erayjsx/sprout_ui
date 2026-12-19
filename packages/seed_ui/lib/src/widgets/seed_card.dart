import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import 'seed_press_surface.dart';

class SeedCard extends StatelessWidget {
  const SeedCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.width,
    this.height,
    this.backgroundColor,
    this.pressedBackgroundColor,
    this.borderColor,
    this.borderWidth = 0,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.scaleOnPress = true,
    this.semanticLabel,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? pressedBackgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final Clip clipBehavior;
  final bool scaleOnPress;
  final String? semanticLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Color resolvedBackground = backgroundColor ?? colors.bgLayerFloating;
    final Color resolvedPressedBackground =
        pressedBackgroundColor ?? colors.bgLayerFloatingPressed;
    final Color resolvedBorder = borderColor ?? colors.strokeNeutralWeak;
    final BorderRadius resolvedRadius =
        borderRadius ?? BorderRadius.circular(radii.r4);
    final BoxBorder? border = borderWidth > 0
        ? Border.all(color: resolvedBorder, width: borderWidth)
        : null;
    final bool interactive = enabled && (onTap != null || onLongPress != null);

    Widget card;
    if (interactive) {
      card = SeedPressSurface(
        onTap: onTap,
        onLongPress: onLongPress,
        enabled: enabled,
        backgroundColor: resolvedBackground,
        pressedBackgroundColor: resolvedPressedBackground,
        borderRadius: resolvedRadius,
        border: border,
        padding: padding,
        scaleOnPress: scaleOnPress,
        semanticLabel: semanticLabel,
        clipBehavior: clipBehavior,
        child: child,
      );
    } else {
      card = Container(
        clipBehavior: clipBehavior,
        decoration: BoxDecoration(
          color: resolvedBackground,
          borderRadius: resolvedRadius,
        ),
        foregroundDecoration: border == null
            ? null
            : BoxDecoration(
                border: border,
                borderRadius: resolvedRadius,
              ),
        padding: padding,
        child: child,
      );
      card = Semantics(
        container: true,
        label: semanticLabel,
        child: card,
      );
    }

    if (width != null || height != null) {
      card = SizedBox(width: width, height: height, child: card);
    }
    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }
    return card;
  }
}
