import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _menuSheetMaxWidth = 480;
const double _menuSheetMaxHeightFraction = 0.9;
const double _contentPaddingX = 16;
const double _contentPaddingTop = 24;
const double _contentPaddingBottom = 16;
const double _headerGap = 4;
const double _headerPaddingBottom = 16;
const double _listGap = 10;
const double _footerPaddingTop = 10;
const double _itemMinHeight = 52;
const double _itemPaddingX = 16;
const double _itemPaddingY = 14;
const double _itemGap = 14;
const double _itemContentGap = 2;
const double _prefixIconSize = 22;
const double _closeButtonMinHeight = 52;
const double _closeButtonPaddingX = 20;
const double _closeButtonPaddingY = 14;
const double _closeButtonContentHeight = 24;
const double _dividerWidth = 1;
const double _compactScrollThreshold = 220;
const double _handleVisualWidth = 36;
const double _handleVisualHeight = 4;
const double _handleVisualTop = 6;
const double _handleTargetSize = 44;

enum SeedMenuSheetTone { neutral, critical }

enum SeedMenuSheetLabelAlign { left, center }

Future<T?> showSeedMenuSheet<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  String? title,
  String? description,
  List<Widget> groups = const <Widget>[],
  SeedMenuSheetLabelAlign labelAlign = SeedMenuSheetLabelAlign.left,
  bool showHandle = false,
  bool showCloseButton = true,
  String closeButtonLabel = '닫기',
  String? closeButtonSemanticLabel,
  VoidCallback? onClose,
  Widget? footer,
  String? semanticLabel,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = true,
  double maxWidth = _menuSheetMaxWidth,
  double maxHeightFraction = _menuSheetMaxHeightFraction,
  Color? barrierColor,
  Color? backgroundColor,
  String? barrierLabel,
  RouteSettings? routeSettings,
}) {
  assert(maxWidth > 0);
  assert(maxHeightFraction > 0 && maxHeightFraction <= 1);
  final SeedColors themeColors = SeedColors.of(context);
  final String resolvedBarrierLabel = barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: barrierColor ?? themeColors.bgOverlay,
    barrierLabel: resolvedBarrierLabel,
    routeSettings: routeSettings,
    constraints: BoxConstraints(maxWidth: maxWidth),
    sheetAnimationStyle: const AnimationStyle(
      duration: SeedMotion.sheetEnter,
      reverseDuration: SeedMotion.sheetExit,
      curve: SeedMotion.enterExpressive,
      reverseCurve: SeedMotion.exit,
    ),
    builder: (BuildContext sheetContext) {
      if (builder != null) {
        return builder(sheetContext);
      }
      return SeedMenuSheet(
        title: title,
        description: description,
        groups: groups,
        labelAlign: labelAlign,
        showHandle: showHandle,
        showCloseButton: showCloseButton,
        closeButtonLabel: closeButtonLabel,
        closeButtonSemanticLabel: closeButtonSemanticLabel,
        onClose: onClose,
        footer: footer,
        semanticLabel: semanticLabel,
        maxWidth: maxWidth,
        maxHeightFraction: maxHeightFraction,
        backgroundColor: backgroundColor,
      );
    },
  );
}

class SeedMenuSheet extends StatelessWidget {
  const SeedMenuSheet({
    super.key,
    this.title,
    this.description,
    this.groups = const <Widget>[],
    this.labelAlign = SeedMenuSheetLabelAlign.left,
    this.showHandle = false,
    this.showCloseButton = true,
    this.closeButtonLabel = '닫기',
    this.closeButtonSemanticLabel,
    this.onClose,
    this.footer,
    this.semanticLabel,
    this.maxWidth = _menuSheetMaxWidth,
    this.maxHeightFraction = _menuSheetMaxHeightFraction,
    this.backgroundColor,
  })  : assert(maxWidth > 0),
        assert(maxHeightFraction > 0 && maxHeightFraction <= 1);

  final String? title;
  final String? description;
  final List<Widget> groups;
  final SeedMenuSheetLabelAlign labelAlign;
  final bool showHandle;
  final bool showCloseButton;
  final String closeButtonLabel;
  final String? closeButtonSemanticLabel;
  final VoidCallback? onClose;
  final Widget? footer;
  final String? semanticLabel;
  final double maxWidth;
  final double maxHeightFraction;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final double maxHeightByFraction = media.size.height * maxHeightFraction;
    final double maxHeightByInsets =
        media.size.height - media.padding.top - media.viewInsets.bottom;
    final double resolvedMaxHeight =
        math.max(0, math.min(maxHeightByFraction, maxHeightByInsets));
    final bool hasHeader = title != null || description != null;
    final Widget? resolvedFooter = footer ??
        (showCloseButton
            ? _SeedMenuSheetCloseButton(
                label: closeButtonLabel,
                semanticLabel: closeButtonSemanticLabel,
                onTap: () {
                  onClose?.call();
                  Navigator.of(context).maybePop();
                },
              )
            : null);

    Widget? header;
    if (hasHeader) {
      final List<Widget> headerChildren = <Widget>[];
      if (title != null) {
        headerChildren.add(
          Semantics(
            header: true,
            child: Text(
              title!,
              textAlign: TextAlign.center,
              style: typography.buttonLarge.copyWith(color: colors.fgNeutral),
            ),
          ),
        );
      }
      if (title != null && description != null) {
        headerChildren.add(const SizedBox(height: _headerGap));
      }
      if (description != null) {
        headerChildren.add(
          Text(
            description!,
            textAlign: TextAlign.center,
            style: typography.bodySmall.copyWith(color: colors.fgNeutralMuted),
          ),
        );
      }
      header = Padding(
        padding: const EdgeInsets.only(bottom: _headerPaddingBottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: headerChildren,
        ),
      );
    }

    Widget buildListColumn() {
      final List<Widget> listChildren = <Widget>[];
      for (int index = 0; index < groups.length; index++) {
        if (index > 0) {
          listChildren.add(const SizedBox(height: _listGap));
        }
        listChildren.add(groups[index]);
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: listChildren,
      );
    }

    final bool compactScroll = resolvedMaxHeight < _compactScrollThreshold;
    Widget content;
    if (compactScroll) {
      final List<Widget> compactChildren = <Widget>[];
      if (header != null) {
        compactChildren.add(header);
      }
      if (groups.isNotEmpty) {
        compactChildren.add(buildListColumn());
      }
      if (resolvedFooter != null) {
        compactChildren.add(
          Padding(
            padding: const EdgeInsets.only(top: _footerPaddingTop),
            child: resolvedFooter,
          ),
        );
      }
      content = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: compactChildren,
        ),
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (header != null) header,
          if (groups.isNotEmpty)
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(child: buildListColumn()),
            ),
          if (resolvedFooter != null)
            Padding(
              padding: const EdgeInsets.only(top: _footerPaddingTop),
              child: resolvedFooter,
            ),
        ],
      );
    }

    final Widget sheetBody = Padding(
      padding: EdgeInsets.fromLTRB(
        _contentPaddingX,
        _contentPaddingTop,
        _contentPaddingX,
        _contentPaddingBottom + media.padding.bottom,
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: _SeedMenuSheetLabelAlignScope(
          labelAlign: labelAlign,
          child: content,
        ),
      ),
    );
    final Widget sheet = Material(
      color: backgroundColor ?? colors.bgLayerFloating,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(radii.r5),
        ),
      ),
      child: Stack(
        children: <Widget>[
          sheetBody,
          if (showHandle)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(child: _SeedMenuSheetHandle()),
            ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: media.padding.left,
        right: media.padding.right,
        bottom: media.viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: resolvedMaxHeight,
        ),
        child: sheet,
      ),
    );
  }
}

class _SeedMenuSheetHandle extends StatefulWidget {
  const _SeedMenuSheetHandle();

  @override
  State<_SeedMenuSheetHandle> createState() => _SeedMenuSheetHandleState();
}

class _SeedMenuSheetHandleState extends State<_SeedMenuSheetHandle> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() => _hovered = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Color handleColor = (_pressed || _hovered)
        ? colors.palette.gray500
        : colors.palette.gray400;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: SizedBox(
          width: _handleTargetSize,
          height: _handleTargetSize,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: _handleVisualTop),
              child: AnimatedContainer(
                duration: SeedMotion.colorTransition,
                curve: SeedMotion.easing,
                width: _handleVisualWidth,
                height: _handleVisualHeight,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(radii.full),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SeedMenuSheetGroup extends StatelessWidget {
  const SeedMenuSheetGroup({
    super.key,
    required this.children,
    this.labelAlign,
  });

  final List<Widget> children;
  final SeedMenuSheetLabelAlign? labelAlign;

  @override
  Widget build(BuildContext context) {
    final SeedRadii radii = SeedRadii.of(context);
    final SeedMenuSheetLabelAlign parentAlign =
        _SeedMenuSheetLabelAlignScope.maybeOf(context) ??
            SeedMenuSheetLabelAlign.left;
    final SeedMenuSheetLabelAlign resolvedAlign = labelAlign ?? parentAlign;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radii.r4),
      child: _SeedMenuSheetLabelAlignScope(
        labelAlign: resolvedAlign,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int index = 0; index < children.length; index++)
              _SeedMenuSheetItemPosition(
                isFirst: index == 0,
                isLast: index == children.length - 1,
                child: children[index],
              ),
          ],
        ),
      ),
    );
  }
}

class SeedMenuSheetItem extends StatefulWidget {
  const SeedMenuSheetItem({
    super.key,
    required this.label,
    this.description,
    this.prefixIcon,
    this.tone = SeedMenuSheetTone.neutral,
    this.labelAlign,
    this.onTap,
    this.enabled = true,
    this.selected = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final String? description;
  final Widget? prefixIcon;
  final SeedMenuSheetTone tone;
  final SeedMenuSheetLabelAlign? labelAlign;
  final VoidCallback? onTap;
  final bool enabled;
  final bool selected;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedMenuSheetItem> createState() => _SeedMenuSheetItemState();
}

class _SeedMenuSheetItemState extends State<SeedMenuSheetItem> {
  bool _pressed = false;
  bool _hovered = false;
  double _pressedScale = SeedMotion.pressScale;

  void _handlePressStateChanged(bool pressed) {
    if (!mounted) {
      return;
    }
    double scale = 1;
    if (pressed && !MediaQuery.disableAnimationsOf(context)) {
      final RenderObject? renderObject = context.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        scale = SeedMotion.scaleForSize(renderObject.size);
      } else {
        scale = SeedMotion.pressScale;
      }
    }
    setState(() {
      _pressed = pressed;
      _pressedScale = scale;
    });
  }

  void _handleHoverChanged(bool hovered) {
    if (_hovered != hovered) {
      setState(() => _hovered = hovered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedMenuSheetItemPosition? position =
        _SeedMenuSheetItemPosition.maybeOf(context);
    final bool isFirst = position?.isFirst ?? true;
    final bool isLast = position?.isLast ?? true;
    final SeedMenuSheetLabelAlign inheritedAlign =
        _SeedMenuSheetLabelAlignScope.maybeOf(context) ??
            SeedMenuSheetLabelAlign.left;
    final SeedMenuSheetLabelAlign resolvedAlign =
        widget.labelAlign ?? inheritedAlign;
    final bool centered = resolvedAlign == SeedMenuSheetLabelAlign.center;
    final bool interactive = widget.enabled;
    final Color toneColor = !interactive
        ? colors.fgDisabled
        : widget.tone == SeedMenuSheetTone.critical
            ? colors.fgCritical
            : colors.fgNeutral;
    final Color descriptionColor =
        interactive ? colors.fgNeutralSubtle : colors.fgDisabled;
    final bool highlighted =
        (_pressed || (_hovered && interactive)) && interactive;
    final Color backgroundColor =
        highlighted ? colors.bgNeutralWeakPressed : colors.bgNeutralWeak;
    final Radius cornerRadius = Radius.circular(radii.r4);
    final BorderRadius borderRadius = BorderRadius.only(
      topLeft: isFirst ? cornerRadius : Radius.zero,
      topRight: isFirst ? cornerRadius : Radius.zero,
      bottomLeft: isLast ? cornerRadius : Radius.zero,
      bottomRight: isLast ? cornerRadius : Radius.zero,
    );
    final BoxBorder? divider = isLast
        ? null
        : Border(
            bottom: BorderSide(
              color: colors.strokeNeutralMuted,
              width: _dividerWidth,
            ),
          );
    final TextStyle labelStyle = typography.body.copyWith(color: toneColor);
    final TextStyle descriptionStyle = typography.caption.copyWith(
      fontWeight: SeedTypography.medium,
      color: descriptionColor,
    );

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          centered ? MainAxisAlignment.center : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (widget.prefixIcon != null) ...<Widget>[
          SizedBox(
            width: _prefixIconSize,
            height: _prefixIconSize,
            child: IconTheme(
              data: IconThemeData(color: toneColor, size: _prefixIconSize),
              child: Center(child: widget.prefixIcon),
            ),
          ),
          const SizedBox(width: _itemGap),
        ],
        Flexible(
          fit: FlexFit.loose,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.label,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: labelStyle,
              ),
              if (widget.description != null) ...<Widget>[
                const SizedBox(height: _itemContentGap),
                Text(
                  widget.description!,
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                  style: descriptionStyle,
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final double targetScale = _pressed && !reduceMotion ? _pressedScale : 1;
    final Widget scaledContent = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: targetScale),
      duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: content,
    );

    Widget result = MouseRegion(
      onEnter: (_) => _handleHoverChanged(true),
      onExit: (_) => _handleHoverChanged(false),
      child: SeedPressSurface(
        onTap: interactive ? (widget.onTap ?? () {}) : null,
        enabled: interactive,
        scaleOnPress: false,
        backgroundColor: backgroundColor,
        pressedBackgroundColor: colors.bgNeutralWeakPressed,
        borderRadius: borderRadius,
        border: divider,
        padding: const EdgeInsets.symmetric(
          horizontal: _itemPaddingX,
          vertical: _itemPaddingY,
        ),
        minHeight: _itemMinHeight,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusRingInside: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onPressStateChanged: _handlePressStateChanged,
        child: scaledContent,
      ),
    );
    if (widget.selected) {
      result = Semantics(selected: true, child: result);
    }
    return result;
  }
}

class _SeedMenuSheetCloseButton extends StatefulWidget {
  const _SeedMenuSheetCloseButton({
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  State<_SeedMenuSheetCloseButton> createState() =>
      _SeedMenuSheetCloseButtonState();
}

class _SeedMenuSheetCloseButtonState extends State<_SeedMenuSheetCloseButton> {
  bool _hovered = false;

  void _handleHoverChanged(bool hovered) {
    if (_hovered != hovered) {
      setState(() => _hovered = hovered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final Color backgroundColor =
        _hovered ? colors.bgNeutralWeakPressed : colors.bgNeutralWeak;
    return MouseRegion(
      onEnter: (_) => _handleHoverChanged(true),
      onExit: (_) => _handleHoverChanged(false),
      child: SeedPressSurface(
        onTap: widget.onTap,
        backgroundColor: backgroundColor,
        pressedBackgroundColor: colors.bgNeutralWeakPressed,
        borderRadius: BorderRadius.circular(radii.r3),
        padding: const EdgeInsets.symmetric(
          horizontal: _closeButtonPaddingX,
          vertical: _closeButtonPaddingY,
        ),
        minHeight: _closeButtonMinHeight,
        isButton: true,
        semanticLabel: widget.semanticLabel,
        child: SizedBox(
          height: _closeButtonContentHeight,
          child: Center(
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: typography.body.copyWith(
                fontWeight: SeedTypography.medium,
                color: colors.fgNeutral,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedMenuSheetLabelAlignScope extends InheritedWidget {
  const _SeedMenuSheetLabelAlignScope({
    required this.labelAlign,
    required super.child,
  });

  final SeedMenuSheetLabelAlign labelAlign;

  static SeedMenuSheetLabelAlign? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedMenuSheetLabelAlignScope>()
        ?.labelAlign;
  }

  @override
  bool updateShouldNotify(covariant _SeedMenuSheetLabelAlignScope oldWidget) {
    return labelAlign != oldWidget.labelAlign;
  }
}

class _SeedMenuSheetItemPosition extends InheritedWidget {
  const _SeedMenuSheetItemPosition({
    required this.isFirst,
    required this.isLast,
    required super.child,
  });

  final bool isFirst;
  final bool isLast;

  static _SeedMenuSheetItemPosition? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedMenuSheetItemPosition>();
  }

  @override
  bool updateShouldNotify(covariant _SeedMenuSheetItemPosition oldWidget) {
    return isFirst != oldWidget.isFirst || isLast != oldWidget.isLast;
  }
}
