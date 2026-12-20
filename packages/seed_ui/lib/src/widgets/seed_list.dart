import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _itemPaddingX = 16;
const double _itemPaddingY = 12;
const double _itemMarginX = 6;
const double _bodyGap = 2;
const double _bodyPaddingRight = 10;
const double _prefixPaddingRight = 12;
const double _suffixGap = 4;
const double _prefixIconSize = 22;
const double _suffixIconSize = 18;
const double _prefixAvatarSize = 48;
const double _headerPaddingX = 16;
const double _headerPaddingY = 8;
const double _headerGap = 10;
const double _collapsedScale = 1;
const double _defaultPressedScale = SeedMotion.pressScale;

enum SeedListItemAlign { center, top }

enum SeedListScaleScope { content, root }

enum SeedListHeaderVariant { mediumWeak, boldSolid }

class SeedList extends StatelessWidget {
  const SeedList({
    super.key,
    this.children = const <Widget>[],
    this.itemBorderRadius,
    this.semanticLabel,
  });

  final List<Widget> children;
  final double? itemBorderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    final Widget scoped = _SeedListItemBorderRadiusScope(
      borderRadius: itemBorderRadius,
      child: column,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: scoped,
    );
  }
}

class SeedListHeader extends StatelessWidget {
  const SeedListHeader({
    super.key,
    this.title,
    this.label,
    this.child,
    this.trailing,
    this.suffix,
    this.action,
    this.trailingText,
    this.variant = SeedListHeaderVariant.mediumWeak,
    this.semanticLabel,
  })  : assert(
          title == null || label == null,
          'Provide either title or label, not both.',
        ),
        assert(
          child == null || (title == null && label == null),
          'Provide either child or title/label, not both.',
        ),
        assert(
          trailing == null || (suffix == null && action == null),
          'Provide only one of trailing, suffix, or action.',
        ),
        assert(
          suffix == null || action == null,
          'Provide only one of trailing, suffix, or action.',
        );

  final String? title;
  final String? label;
  final Widget? child;
  final Widget? trailing;
  final Widget? suffix;
  final Widget? action;
  final String? trailingText;
  final SeedListHeaderVariant variant;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool bold = variant == SeedListHeaderVariant.boldSolid;
    final Color contentColor = bold ? colors.fgNeutral : colors.fgNeutralSubtle;
    final TextStyle textStyle =
        (bold ? typography.labelStrong : typography.label)
            .copyWith(color: contentColor);
    final String? resolvedTitle = title ?? label;

    Widget? titleWidget;
    if (child != null) {
      titleWidget = DefaultTextStyle(style: textStyle, child: child!);
    } else if (resolvedTitle != null) {
      titleWidget = Text(resolvedTitle, style: textStyle);
    }

    final Widget? trailingWidget = trailing ?? suffix ?? action;
    final List<Widget> trailingChildren = <Widget>[];
    if (trailingWidget != null) {
      trailingChildren.add(trailingWidget);
    }
    if (trailingText != null) {
      trailingChildren.add(Text(trailingText!, style: textStyle));
    }
    Widget? rightWidget;
    if (trailingChildren.length == 1) {
      rightWidget = trailingChildren.first;
    } else if (trailingChildren.length > 1) {
      final List<Widget> spaced = <Widget>[];
      for (int index = 0; index < trailingChildren.length; index++) {
        if (index > 0) {
          spaced.add(const SizedBox(width: _headerGap));
        }
        spaced.add(trailingChildren[index]);
      }
      rightWidget = Row(mainAxisSize: MainAxisSize.min, children: spaced);
    }

    final List<Widget> rowChildren = <Widget>[];
    if (titleWidget != null) {
      rowChildren.add(Expanded(child: titleWidget));
    }
    if (rightWidget != null) {
      if (rowChildren.isNotEmpty) {
        rowChildren.add(const SizedBox(width: _headerGap));
      }
      rowChildren.add(rightWidget);
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      header: true,
      label: semanticLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _headerPaddingX,
          vertical: _headerPaddingY,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: rowChildren,
        ),
      ),
    );
  }
}

class SeedListItem extends StatefulWidget {
  const SeedListItem({
    super.key,
    this.title,
    this.label,
    this.titleWidget,
    this.description,
    this.detail,
    this.descriptionWidget,
    this.prefix,
    this.leading,
    this.prefixIcon,
    this.prefixAvatar,
    this.suffix,
    this.trailing,
    this.action,
    this.trailingText,
    this.suffixIcon,
    this.onTap,
    this.onPressed,
    this.onLongPress,
    this.enabled = true,
    this.highlighted = false,
    this.selected = false,
    this.align = SeedListItemAlign.center,
    this.scaleScope = SeedListScaleScope.content,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.borderRadius,
    this.padding,
  })  : assert(
          title == null || label == null,
          'Provide either title or label, not both.',
        ),
        assert(
          titleWidget == null || (title == null && label == null),
          'Provide either titleWidget or title/label, not both.',
        ),
        assert(
          title != null || label != null || titleWidget != null,
          'SeedListItem requires a title, label, or titleWidget.',
        ),
        assert(
          description == null || detail == null,
          'Provide either description or detail, not both.',
        ),
        assert(
          descriptionWidget == null || (description == null && detail == null),
          'Provide either descriptionWidget or description/detail, not both.',
        ),
        assert(
          (prefix == null ? 0 : 1) +
                  (leading == null ? 0 : 1) +
                  (prefixIcon == null ? 0 : 1) +
                  (prefixAvatar == null ? 0 : 1) <=
              1,
          'Provide only one prefix slot source.',
        ),
        assert(
          suffix == null || (trailing == null && action == null),
          'Provide only one of suffix, trailing, or action.',
        ),
        assert(
          trailing == null || action == null,
          'Provide only one of suffix, trailing, or action.',
        );

  final String? title;
  final String? label;
  final Widget? titleWidget;
  final String? description;
  final String? detail;
  final Widget? descriptionWidget;
  final Widget? prefix;
  final Widget? leading;
  final Widget? prefixIcon;
  final Widget? prefixAvatar;
  final Widget? suffix;
  final Widget? trailing;
  final Widget? action;
  final String? trailingText;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final bool enabled;
  final bool highlighted;
  final bool selected;
  final SeedListItemAlign align;
  final SeedListScaleScope scaleScope;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  @override
  State<SeedListItem> createState() => _SeedListItemState();
}

class _SeedListItemState extends State<SeedListItem> {
  final GlobalKey _rootKey = GlobalKey();
  bool _pressed = false;
  bool _hovered = false;
  double _pressedScale = _defaultPressedScale;

  bool get _hasCallback =>
      widget.onTap != null ||
      widget.onPressed != null ||
      widget.onLongPress != null;

  bool get _interactive =>
      widget.enabled &&
      (widget.onTap != null ||
          widget.onPressed != null ||
          widget.onLongPress != null);

  @override
  void didUpdateWidget(covariant SeedListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive) {
      _pressed = false;
      _hovered = false;
      _pressedScale = _defaultPressedScale;
    }
  }

  void _handlePressStateChanged(bool pressed) {
    if (!mounted) {
      return;
    }
    if (pressed) {
      double scale = _defaultPressedScale;
      if (widget.scaleScope == SeedListScaleScope.content &&
          widget.enabled &&
          !MediaQuery.disableAnimationsOf(context)) {
        final RenderObject? renderObject =
            _rootKey.currentContext?.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          scale = SeedMotion.scaleForSize(renderObject.size);
        }
      }
      setState(() {
        _pressed = true;
        _pressedScale = scale;
      });
    } else if (_pressed) {
      setState(() {
        _pressed = false;
      });
    }
  }

  void _handleHoverChanged(bool hovered) {
    if (!mounted || !_interactive) {
      return;
    }
    if (_hovered != hovered) {
      setState(() {
        _hovered = hovered;
      });
    }
  }

  Widget _buildPrefix(Widget prefixWidget, Color iconColor) {
    final Widget content;
    if (widget.prefixIcon != null) {
      content = SizedBox(
        width: _prefixIconSize,
        height: _prefixIconSize,
        child: IconTheme(
          data: IconThemeData(
            color: iconColor,
            size: _prefixIconSize,
          ),
          child: ClipRect(
            child: Center(child: prefixWidget),
          ),
        ),
      );
    } else if (widget.prefixAvatar != null) {
      content = SizedBox(
        width: _prefixAvatarSize,
        height: _prefixAvatarSize,
        child: prefixWidget,
      );
    } else {
      content = IconTheme(
        data: IconThemeData(
          color: iconColor,
          size: _prefixIconSize,
        ),
        child: prefixWidget,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(right: _prefixPaddingRight),
      child: content,
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required SeedTypography typography,
    required Color titleColor,
    required Color detailColor,
  }) {
    final TextStyle titleStyle = typography.body.copyWith(color: titleColor);
    final TextStyle detailStyle =
        typography.caption.copyWith(color: detailColor);
    final String? resolvedTitle = widget.title ?? widget.label;
    final String? resolvedDetail = widget.description ?? widget.detail;

    final Widget titleContent;
    if (widget.titleWidget != null) {
      titleContent = DefaultTextStyle(
        style: titleStyle,
        child: widget.titleWidget!,
      );
    } else {
      titleContent = Text(resolvedTitle!, style: titleStyle);
    }

    Widget? detailContent;
    if (widget.descriptionWidget != null) {
      detailContent = DefaultTextStyle(
        style: detailStyle,
        child: widget.descriptionWidget!,
      );
    } else if (resolvedDetail != null) {
      detailContent = Text(resolvedDetail, style: detailStyle);
    }

    final List<Widget> bodyChildren = <Widget>[titleContent];
    if (detailContent != null) {
      bodyChildren.add(const SizedBox(height: _bodyGap));
      bodyChildren.add(detailContent);
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: _bodyPaddingRight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: bodyChildren,
        ),
      ),
    );
  }

  Widget? _buildSuffix(
    BuildContext context, {
    required SeedTypography typography,
    required Color iconColor,
  }) {
    final Widget? slotWidget =
        widget.suffix ?? widget.trailing ?? widget.action;
    if (slotWidget == null &&
        widget.trailingText == null &&
        widget.suffixIcon == null) {
      return null;
    }
    final TextStyle suffixTextStyle =
        typography.body.copyWith(color: SeedColors.of(context).fgNeutralSubtle);
    final List<Widget> children = <Widget>[];
    if (slotWidget != null) {
      children.add(slotWidget);
    }
    if (widget.trailingText != null) {
      children.add(Text(widget.trailingText!, style: suffixTextStyle));
    }
    if (widget.suffixIcon != null) {
      children.add(
        SizedBox(
          width: _suffixIconSize,
          height: _suffixIconSize,
          child: IconTheme(
            data: IconThemeData(
              color: iconColor,
              size: _suffixIconSize,
            ),
            child: ClipRect(
              child: Center(child: widget.suffixIcon!),
            ),
          ),
        ),
      );
    }
    Widget content;
    if (children.length == 1) {
      content = children.first;
    } else {
      final List<Widget> spaced = <Widget>[];
      for (int index = 0; index < children.length; index++) {
        if (index > 0) {
          spaced.add(const SizedBox(width: _suffixGap));
        }
        spaced.add(children[index]);
      }
      content = Row(mainAxisSize: MainAxisSize.min, children: spaced);
    }
    return DefaultTextStyle(
      style: suffixTextStyle,
      child: IconTheme(
        data: IconThemeData(
          color: iconColor,
          size: _suffixIconSize,
        ),
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool interactive = _interactive;
    final bool highlighted = widget.highlighted || widget.selected;
    final double? scopedRadius =
        _SeedListItemBorderRadiusScope.maybeOf(context);
    final double resolvedRadius =
        widget.borderRadius ?? scopedRadius ?? radii.r25;
    final bool active = interactive && (_pressed || _hovered);
    final Color backgroundColor = active
        ? (highlighted
            ? colors.bgBrandWeakPressed
            : colors.bgTransparentPressed)
        : (highlighted ? colors.bgBrandWeak : colors.bgTransparent);
    final Color titleColor =
        widget.enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color detailColor =
        widget.enabled ? colors.fgNeutralSubtle : colors.fgDisabled;
    final Color prefixIconColor =
        widget.enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color suffixIconColor =
        widget.enabled ? colors.fgNeutralSubtle : colors.fgDisabled;

    final Widget? prefixWidget = widget.prefix ??
        widget.leading ??
        widget.prefixIcon ??
        widget.prefixAvatar;
    final Widget? suffixWidget = _buildSuffix(
      context,
      typography: typography,
      iconColor: suffixIconColor,
    );

    final List<Widget> rowChildren = <Widget>[];
    if (prefixWidget != null) {
      rowChildren.add(_buildPrefix(prefixWidget, prefixIconColor));
    }
    rowChildren.add(
      _buildBody(
        context,
        typography: typography,
        titleColor: titleColor,
        detailColor: detailColor,
      ),
    );
    if (suffixWidget != null) {
      rowChildren.add(suffixWidget);
    }

    final Widget row = Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: widget.align == SeedListItemAlign.top
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: rowChildren,
    );

    final Widget content;
    if (widget.scaleScope == SeedListScaleScope.content) {
      final double targetScale =
          _pressed && !reduceMotion ? _pressedScale : _collapsedScale;
      content = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: _collapsedScale, end: targetScale),
        duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
        curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
        builder: (BuildContext context, double scale, Widget? child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: row,
      );
    } else {
      content = row;
    }

    final Widget paddedContent = Padding(
      padding: widget.padding ??
          const EdgeInsets.symmetric(
            horizontal: _itemPaddingX,
            vertical: _itemPaddingY,
          ),
      child: content,
    );

    final Widget background = AnimatedPositioned(
      duration: reduceMotion ? Duration.zero : SeedMotion.d3,
      curve: SeedMotion.easing,
      top: 0,
      bottom: 0,
      left: active ? _itemMarginX : 0,
      right: active ? _itemMarginX : 0,
      child: IgnorePointer(
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
          curve: SeedMotion.easing,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(active ? resolvedRadius : 0),
          ),
        ),
      ),
    );

    final Widget stack = Stack(
      key: _rootKey,
      children: <Widget>[
        background,
        paddedContent,
      ],
    );

    final VoidCallback? effectiveOnTap =
        interactive ? (widget.onTap ?? widget.onPressed) : null;
    final VoidCallback? effectiveOnLongPress =
        interactive ? widget.onLongPress : null;
    final MouseCursor? cursor =
        !widget.enabled && _hasCallback ? SystemMouseCursors.forbidden : null;

    Widget result = MouseRegion(
      onEnter: (_) => _handleHoverChanged(true),
      onExit: (_) => _handleHoverChanged(false),
      child: SeedPressSurface(
        onTap: effectiveOnTap,
        onLongPress: effectiveOnLongPress,
        enabled: widget.enabled,
        scaleOnPress: widget.scaleScope == SeedListScaleScope.root,
        backgroundColor: Colors.transparent,
        pressedBackgroundColor: Colors.transparent,
        borderRadius: BorderRadius.circular(resolvedRadius),
        padding: EdgeInsets.zero,
        semanticLabel: widget.semanticLabel,
        isButton: interactive,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: cursor,
        onPressStateChanged: interactive ? _handlePressStateChanged : null,
        child: stack,
      ),
    );

    if (widget.selected) {
      result = Semantics(selected: true, child: result);
    }
    return result;
  }
}

class _SeedListItemBorderRadiusScope extends InheritedWidget {
  const _SeedListItemBorderRadiusScope({
    required this.borderRadius,
    required super.child,
  });

  final double? borderRadius;

  static double? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedListItemBorderRadiusScope>()
        ?.borderRadius;
  }

  @override
  bool updateShouldNotify(covariant _SeedListItemBorderRadiusScope oldWidget) {
    return oldWidget.borderRadius != borderRadius;
  }
}
