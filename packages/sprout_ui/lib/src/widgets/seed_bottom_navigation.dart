import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedBottomNavigationBadgeSize { small, large }

const double _dimensionX1 = 4;
const double _dimensionX6 = 24;
const double _maxContentWidth = 480;
const double _defaultHeight = 56;
const double _iconSize = _dimensionX6;
const double _iconLabelGap = _dimensionX1;
const double _badgeSmallInsetEnd = 7;
const double _badgeSmallInsetTop = 7;
const double _badgeLargeInsetEnd = 8;
const double _badgeLargeInsetTop = 14;
const double _badgeSmallSize = 6;
const double _badgeLargeMinSize = 18;
const double _borderWidth = 1;
const int _badgeMaxCount = 99;

class SeedBottomNavigationBadge extends StatelessWidget {
  const SeedBottomNavigationBadge({
    super.key,
    this.size = SeedBottomNavigationBadgeSize.small,
    this.count,
    this.label,
    this.semanticLabel,
  })  : assert(
          size == SeedBottomNavigationBadgeSize.large ||
              (count == null && label == null),
          'Small badges do not accept count or label.',
        ),
        assert(
          size == SeedBottomNavigationBadgeSize.small ||
              count != null ||
              label != null,
          'Large badges require count or label.',
        );

  const SeedBottomNavigationBadge.small({
    super.key,
    this.semanticLabel,
  })  : size = SeedBottomNavigationBadgeSize.small,
        count = null,
        label = null;

  const SeedBottomNavigationBadge.large({
    super.key,
    this.count,
    this.label,
    this.semanticLabel,
  })  : assert(
          count != null || label != null,
          'Large badges require count or label.',
        ),
        size = SeedBottomNavigationBadgeSize.large;

  final SeedBottomNavigationBadgeSize size;
  final int? count;
  final String? label;
  final String? semanticLabel;

  String? get _resolvedLabel {
    if (label != null) {
      return label;
    }
    if (count == null || count! <= 0) {
      return null;
    }
    return count! > _badgeMaxCount ? '$_badgeMaxCount+' : '$count';
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    if (size == SeedBottomNavigationBadgeSize.small) {
      final Widget dot = Container(
        width: _badgeSmallSize,
        height: _badgeSmallSize,
        decoration: BoxDecoration(
          color: colors.bgBrandSolid,
          borderRadius: BorderRadius.circular(radii.full),
        ),
      );
      return semanticLabel == null
          ? dot
          : Semantics(label: semanticLabel, child: dot);
    }
    final String? resolvedLabel = _resolvedLabel;
    if (resolvedLabel == null) {
      return const SizedBox.shrink();
    }
    final TextStyle style = SeedTypography.fromScale(
      1,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgOnBrandSolid);
    final Widget badge = Container(
      constraints: const BoxConstraints(
        minWidth: _badgeLargeMinSize,
        minHeight: _badgeLargeMinSize,
      ),
      padding: const EdgeInsets.symmetric(horizontal: _dimensionX1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.bgBrandSolid,
        borderRadius: BorderRadius.circular(radii.full),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Text(
          resolvedLabel,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: style,
        ),
      ),
    );
    return semanticLabel == null
        ? badge
        : Semantics(label: semanticLabel, child: badge);
  }
}

class SeedBottomNavigationItem extends StatelessWidget {
  const SeedBottomNavigationItem({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.badge,
    this.enabled = true,
    this.semanticLabel,
    this.selected,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
  });

  final String value;
  final String label;
  final Widget icon;
  final Widget? selectedIcon;
  final Widget? badge;
  final bool enabled;
  final String? semanticLabel;
  final bool? selected;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return _SeedBottomNavigationItemButton(
      label: label,
      icon: icon,
      selectedIcon: selectedIcon,
      badge: badge,
      enabled: enabled,
      selected: selected ?? false,
      semanticLabel: semanticLabel,
      onTap: enabled ? onTap : null,
      focusNode: focusNode,
      autofocus: autofocus,
    );
  }
}

class SeedBottomNavigation extends StatefulWidget {
  const SeedBottomNavigation({
    super.key,
    required this.items,
    this.selectedValue,
    this.defaultValue,
    this.onValueChange,
    this.backgroundColor,
    this.borderColor,
    this.maxWidth = _maxContentWidth,
    this.includeSafeArea = true,
    this.height = _defaultHeight,
    this.semanticLabel,
  })  : assert(height > 0, 'SeedBottomNavigation height must be positive.'),
        assert(
          maxWidth == null || maxWidth > 0,
          'SeedBottomNavigation maxWidth must be positive.',
        );

  final List<SeedBottomNavigationItem> items;
  final String? selectedValue;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? maxWidth;
  final bool includeSafeArea;
  final double height;
  final String? semanticLabel;

  @override
  State<SeedBottomNavigation> createState() => _SeedBottomNavigationState();
}

class _SeedBottomNavigationState extends State<SeedBottomNavigation> {
  String? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(covariant SeedBottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue &&
        widget.selectedValue != null) {
      _uncontrolledValue = widget.selectedValue;
    }
  }

  String? get _fallbackValue {
    if (widget.items.isEmpty) {
      return null;
    }
    for (final SeedBottomNavigationItem item in widget.items) {
      if (item.enabled) {
        return item.value;
      }
    }
    return widget.items.first.value;
  }

  String? get _resolvedValue {
    final String? explicit = widget.selectedValue ?? _uncontrolledValue;
    if (explicit != null) {
      return explicit;
    }
    return _fallbackValue;
  }

  void _handleTap(SeedBottomNavigationItem item) {
    if (!item.enabled) {
      return;
    }
    final String? current = _resolvedValue;
    if (current != item.value) {
      if (widget.selectedValue == null) {
        setState(() {
          _uncontrolledValue = item.value;
        });
      }
      widget.onValueChange?.call(item.value);
    }
    item.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.items.length > 0, 'SeedBottomNavigation requires items.');
    final SeedColors colors = SeedColors.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final ThemeData theme = Theme.of(context);
    final bool isIOS = theme.platform == TargetPlatform.iOS;
    final double dividerWidth = isIOS
        ? _borderWidth / math.max(1, media.devicePixelRatio)
        : _borderWidth;
    final String? selected = _resolvedValue;
    final Color resolvedBackground = widget.backgroundColor ?? colors.bgLayer;
    final Color resolvedBorder =
        widget.borderColor ?? colors.strokeNeutralMuted;
    final bool includeSafeArea = widget.includeSafeArea;
    final double? effectiveMaxWidth = isIOS ? null : widget.maxWidth;

    final Widget row = SizedBox(
      height: widget.height,
      child: Row(
        children: <Widget>[
          for (final SeedBottomNavigationItem item in widget.items)
            Expanded(
              child: KeyedSubtree(
                key: ValueKey<String>(item.value),
                child: _SeedBottomNavigationItemButton(
                  label: item.label,
                  icon: item.icon,
                  selectedIcon: item.selectedIcon,
                  badge: item.badge,
                  enabled: item.enabled,
                  selected: selected == item.value,
                  semanticLabel: item.semanticLabel,
                  onTap: item.enabled ? () => _handleTap(item) : null,
                  focusNode: item.focusNode,
                  autofocus: item.autofocus,
                ),
              ),
            ),
        ],
      ),
    );

    final Widget constrained = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: effectiveMaxWidth ?? double.infinity,
      ),
      child: row,
    );

    final Widget content = includeSafeArea
        ? SafeArea(
            top: false,
            left: true,
            right: true,
            bottom: true,
            minimum: EdgeInsets.zero,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: constrained,
            ),
          )
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: constrained,
          );

    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.noScaling),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.navigation,
        label: widget.semanticLabel,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: resolvedBackground,
            border: Border(
              top: BorderSide(
                color: resolvedBorder,
                width: dividerWidth,
              ),
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}

class _SeedBottomNavigationItemButton extends StatelessWidget {
  const _SeedBottomNavigationItemButton({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.badge,
    required this.enabled,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    required this.focusNode,
    required this.autofocus,
  });

  final String label;
  final Widget icon;
  final Widget? selectedIcon;
  final Widget? badge;
  final bool enabled;
  final bool selected;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool disabled = !enabled;
    final Color contentColor = disabled
        ? colors.fgDisabled
        : selected
            ? colors.fgNeutral
            : colors.fgNeutralSubtle;
    final TextStyle labelStyle = SeedTypography.fromScale(
      3,
      weight: selected ? SeedTypography.bold : SeedTypography.medium,
    ).copyWith(color: contentColor);
    final Widget resolvedIcon =
        selected && selectedIcon != null ? selectedIcon! : icon;
    final Widget iconWidget = SizedBox(
      width: _iconSize,
      height: _iconSize,
      child: Center(
        child: IconTheme(
          data: IconThemeData(color: contentColor, size: _iconSize),
          child: resolvedIcon,
        ),
      ),
    );
    final Widget? currentBadge = badge;
    final bool largeBadge = currentBadge is SeedBottomNavigationBadge &&
        currentBadge.size == SeedBottomNavigationBadgeSize.large;
    final double badgeEndInset =
        largeBadge ? _badgeLargeInsetEnd : _badgeSmallInsetEnd;
    final double badgeTopInset =
        largeBadge ? _badgeLargeInsetTop : _badgeSmallInsetTop;
    final Widget iconWithBadge = SizedBox(
      width: _iconSize,
      height: _iconSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(child: iconWidget),
          if (badge != null)
            Positioned(
              left: _iconSize - badgeEndInset,
              top: badgeTopInset,
              child: FractionalTranslation(
                translation: const Offset(0, -1),
                child: ExcludeSemantics(child: badge!),
              ),
            ),
        ],
      ),
    );
    final Widget labelWidget = MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: labelStyle,
      ),
    );
    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        iconWithBadge,
        const SizedBox(height: _iconLabelGap),
        labelWidget,
      ],
    );
    final Widget surface = SeedPressSurface(
      onTap: disabled ? null : onTap,
      enabled: !disabled,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgLayerDefaultPressed,
      borderRadius: BorderRadius.circular(radii.r2),
      padding: EdgeInsets.zero,
      minHeight: _defaultHeight,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      child: column,
    );
    if (semanticLabel != null) {
      return Semantics(
        container: true,
        button: true,
        selected: selected,
        enabled: !disabled,
        focusable: !disabled,
        label: semanticLabel,
        excludeSemantics: true,
        onTap: disabled ? null : onTap,
        child: surface,
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      inMutuallyExclusiveGroup: true,
      child: surface,
    );
  }
}
