import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedInputButtonSize { large, medium, responsive }

const double _responsiveBreakpoint = 1280;
const String _defaultClearButtonLabel = '\uC9C0\uC6B0\uAE30';

class SeedInputButton extends StatelessWidget {
  const SeedInputButton({
    super.key,
    this.value,
    this.placeholder,
    this.child,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.suffix,
    this.showClearButton = false,
    this.clearButtonLabel = _defaultClearButtonLabel,
    this.clearButtonIcon,
    this.onClear,
    this.onPressed,
    this.size = SeedInputButtonSize.large,
    this.enabled = true,
    this.readOnly = false,
    this.invalid = false,
    this.semanticLabel,
    this.width,
    this.height,
    this.borderRadius,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          value == null || child == null,
          'Provide either value or child, not both.',
        );

  final String? value;
  final String? placeholder;
  final Widget? child;
  final Widget? prefixIcon;
  final String? prefix;
  final Widget? suffixIcon;
  final String? suffix;
  final bool showClearButton;
  final String clearButtonLabel;
  final Widget? clearButtonIcon;
  final VoidCallback? onClear;
  final VoidCallback? onPressed;
  final SeedInputButtonSize size;
  final bool enabled;
  final bool readOnly;
  final bool invalid;
  final String? semanticLabel;
  final double? width;
  final double? height;
  final double? borderRadius;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final _SeedInputButtonMetrics metrics = _SeedInputButtonMetrics.resolve(
      size,
      radii,
      screenWidth,
    );
    final bool isDisabled = !enabled;
    final bool isReadOnly = readOnly && !isDisabled;
    final bool interactive = !isDisabled && !isReadOnly && onPressed != null;
    final Color backgroundColor =
        isDisabled || isReadOnly ? colors.bgDisabled : colors.bgTransparent;
    final Color pressedBackgroundColor = isDisabled || isReadOnly
        ? colors.bgDisabled
        : colors.bgTransparentPressed;
    final Color valueColor = isDisabled ? colors.fgDisabled : colors.fgNeutral;
    final Color placeholderColor =
        isDisabled ? colors.fgDisabled : colors.fgPlaceholder;
    final Color prefixTextColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Color suffixTextColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Color prefixIconColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralMuted;
    final Color suffixIconColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralMuted;
    final BorderRadius resolvedRadius =
        BorderRadius.circular(borderRadius ?? metrics.radius);
    final bool hasValue = value != null;
    final String resolvedSemanticLabel =
        semanticLabel ?? (hasValue ? value! : (placeholder ?? ''));
    final bool showClear = showClearButton && !isDisabled && !isReadOnly;

    Widget buildIcon(Widget iconWidget, Color color, double iconSize) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: color, size: iconSize),
            child: iconWidget,
          ),
        ),
      );
    }

    Widget buildPassive(Widget widget) {
      return IgnorePointer(
        child: ExcludeSemantics(child: widget),
      );
    }

    Widget valueWidget;
    if (child != null) {
      valueWidget = DefaultTextStyle(
        style: metrics.textStyle.copyWith(color: valueColor),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: child!,
      );
    } else {
      valueWidget = Text(
        hasValue ? value! : (placeholder ?? ''),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: metrics.textStyle.copyWith(
          color: hasValue ? valueColor : placeholderColor,
        ),
      );
    }

    final List<Widget> rowChildren = <Widget>[
      if (prefixIcon != null)
        buildPassive(buildIcon(prefixIcon!, prefixIconColor, metrics.iconSize)),
      if (prefix != null)
        buildPassive(
          Text(
            prefix!,
            maxLines: 1,
            softWrap: false,
            style: metrics.textStyle.copyWith(color: prefixTextColor),
          ),
        ),
      Expanded(child: buildPassive(valueWidget)),
      if (showClear)
        SeedPressSurface(
          key: const ValueKey<String>('seed_input_button_clear_button'),
          onTap: onClear,
          enabled: true,
          backgroundColor: colors.bgTransparent,
          pressedBackgroundColor: colors.bgTransparent,
          borderRadius: BorderRadius.circular(radii.full),
          padding: EdgeInsets.zero,
          semanticLabel: clearButtonLabel,
          isButton: true,
          child: SizedBox(
            width: metrics.clearButtonSize,
            height: metrics.clearButtonSize,
            child: Center(
              child: clearButtonIcon == null
                  ? Icon(
                      Icons.cancel,
                      size: metrics.clearButtonSize,
                      color: colors.fgNeutralSubtle,
                    )
                  : IconTheme(
                      data: IconThemeData(
                        color: colors.fgNeutralSubtle,
                        size: metrics.clearButtonSize,
                      ),
                      child: clearButtonIcon!,
                    ),
            ),
          ),
        ),
      if (suffix != null)
        buildPassive(
          Text(
            suffix!,
            maxLines: 1,
            softWrap: false,
            style: metrics.textStyle.copyWith(color: suffixTextColor),
          ),
        ),
      if (suffixIcon != null)
        buildPassive(buildIcon(suffixIcon!, suffixIconColor, metrics.iconSize)),
    ];

    final Widget root = SizedBox(
      width: width,
      height: height ?? metrics.height,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: SeedPressSurface(
              key: const ValueKey<String>('seed_input_button_surface'),
              onTap: interactive ? onPressed : null,
              enabled: !isDisabled && !isReadOnly,
              backgroundColor: backgroundColor,
              pressedBackgroundColor: pressedBackgroundColor,
              borderRadius: resolvedRadius,
              border: Border.all(
                color: colors.strokeNeutralWeak,
                width: 1,
              ),
              padding: EdgeInsets.zero,
              semanticLabel: resolvedSemanticLabel,
              isButton: true,
              focusNode: focusNode,
              autofocus: autofocus,
              cursor: isDisabled
                  ? SystemMouseCursors.forbidden
                  : isReadOnly
                      ? SystemMouseCursors.basic
                      : null,
              child: const SizedBox.expand(),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.paddingX),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: metrics.gap,
                children: rowChildren,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                key: const ValueKey<String>(
                  'seed_input_button_invalid_stroke',
                ),
                duration: SeedMotion.d2,
                curve: SeedMotion.easing,
                decoration: BoxDecoration(
                  borderRadius: resolvedRadius,
                  border: Border.all(
                    color: invalid
                        ? colors.strokeCriticalSolid
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: root,
    );
  }
}

class _SeedInputButtonMetrics {
  const _SeedInputButtonMetrics({
    required this.height,
    required this.gap,
    required this.radius,
    required this.paddingX,
    required this.textStyle,
    required this.iconSize,
    required this.clearButtonSize,
  });

  final double height;
  final double gap;
  final double radius;
  final double paddingX;
  final TextStyle textStyle;
  final double iconSize;
  final double clearButtonSize;

  static _SeedInputButtonMetrics resolve(
    SeedInputButtonSize size,
    SeedRadii radii,
    double screenWidth,
  ) {
    final SeedInputButtonSize resolvedSize =
        size == SeedInputButtonSize.responsive
            ? (screenWidth >= _responsiveBreakpoint
                ? SeedInputButtonSize.medium
                : SeedInputButtonSize.large)
            : size;
    switch (resolvedSize) {
      case SeedInputButtonSize.large:
      case SeedInputButtonSize.responsive:
        return _SeedInputButtonMetrics(
          height: 52,
          gap: 10,
          radius: radii.r3,
          paddingX: 16,
          textStyle: SeedTypography.fromScale(
            5,
            weight: SeedTypography.regular,
          ),
          iconSize: 20,
          clearButtonSize: 22,
        );
      case SeedInputButtonSize.medium:
        return _SeedInputButtonMetrics(
          height: 40,
          gap: 8,
          radius: radii.r2,
          paddingX: 14,
          textStyle: SeedTypography.fromScale(
            4,
            weight: SeedTypography.regular,
          ),
          iconSize: 16,
          clearButtonSize: 18,
        );
    }
  }
}
