import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedCalloutTone {
  neutral,
  informative,
  positive,
  warning,
  critical,
  magic,
}

enum SeedCalloutVariant {
  display,
  actionable,
  dismissible,
}

const double _dimensionX3 = 12;
const double _dimensionX3_5 = 14;
const double _dimensionX4 = 16;
const double _dimensionX10 = 40;
const double _calloutMinHeight = 50;
const double _closeOuterSize = _dimensionX4;
const double _closeVisualRightInset = 2;

const Alignment _magicGradientBegin =
    Alignment(-0.9993908270190958, 0.03489949670250097);
const Alignment _magicGradientEnd =
    Alignment(0.9993908270190958, -0.03489949670250097);

const LinearGradient _magicGradientLight = LinearGradient(
  begin: _magicGradientBegin,
  end: _magicGradientEnd,
  colors: <Color>[
    Color(0xFFFEF6F7),
    Color(0xFFFEF0E7),
    Color(0xFFF9F7F5),
  ],
  stops: <double>[0, 0.8, 1],
);

const LinearGradient _magicGradientLightPressed = LinearGradient(
  begin: _magicGradientBegin,
  end: _magicGradientEnd,
  colors: <Color>[
    Color(0xFFFBF0F2),
    Color(0xFFFFE8DB),
    Color(0xFFF5F2EF),
  ],
  stops: <double>[0, 0.8, 1],
);

const LinearGradient _magicGradientDark = LinearGradient(
  begin: _magicGradientBegin,
  end: _magicGradientEnd,
  colors: <Color>[
    Color(0xFF2D252D),
    Color(0xFF3A312B),
    Color(0xFF333232),
  ],
  stops: <double>[0, 0.8, 1],
);

const LinearGradient _magicGradientDarkPressed = LinearGradient(
  begin: _magicGradientBegin,
  end: _magicGradientEnd,
  colors: <Color>[
    Color(0xFF3E333E),
    Color(0xFF51453E),
    Color(0xFF434242),
  ],
  stops: <double>[0, 0.8, 1],
);

LinearGradient _magicGradient({required bool dark, required bool pressed}) {
  if (dark) {
    return pressed ? _magicGradientDarkPressed : _magicGradientDark;
  }
  return pressed ? _magicGradientLightPressed : _magicGradientLight;
}

class SeedCallout extends StatefulWidget {
  const SeedCallout({
    super.key,
    this.title,
    this.description,
    this.content,
    this.child,
    this.prefixIcon,
    this.linkLabel,
    this.onLinkPressed,
    this.tone = SeedCalloutTone.neutral,
    this.variant = SeedCalloutVariant.display,
    this.onTap,
    this.onDismiss,
    this.onClose,
    this.suffixIcon,
    this.closeIcon,
    this.closeButtonSemanticLabel,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          content == null || child == null,
          'Provide either content or child, not both.',
        ),
        assert(
          description != null ||
              content != null ||
              child != null ||
              title != null ||
              linkLabel != null,
          'SeedCallout requires a title, description, content, child, or linkLabel.',
        ),
        assert(
          linkLabel != null || onLinkPressed == null,
          'onLinkPressed requires linkLabel.',
        );

  final String? title;
  final String? description;
  final Widget? content;
  final Widget? child;
  final Widget? prefixIcon;
  final String? linkLabel;
  final VoidCallback? onLinkPressed;
  final SeedCalloutTone tone;
  final SeedCalloutVariant variant;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final VoidCallback? onClose;
  final Widget? suffixIcon;
  final Widget? closeIcon;
  final String? closeButtonSemanticLabel;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedCallout> createState() => _SeedCalloutState();
}

class _SeedCalloutState extends State<SeedCallout> {
  bool _dismissed = false;

  void _handleDismiss() {
    if (_dismissed) {
      return;
    }
    setState(() {
      _dismissed = true;
    });
    widget.onDismiss?.call();
    widget.onClose?.call();
  }

  void _handleTap() {
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) {
      return const SizedBox.shrink();
    }
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final _SeedCalloutPalette palette = _resolvePalette(widget.tone, colors);
    final bool dismissible = widget.variant == SeedCalloutVariant.dismissible ||
        (widget.variant == SeedCalloutVariant.display &&
            (widget.onDismiss != null || widget.onClose != null));
    final bool actionable = !dismissible &&
        (widget.variant == SeedCalloutVariant.actionable ||
            (widget.variant == SeedCalloutVariant.display &&
                widget.onTap != null));
    final BorderRadius rootRadius = BorderRadius.circular(radii.r25);
    final TextStyle titleStyle =
        typography.labelStrong.copyWith(color: palette.contentColor);
    final TextStyle descriptionStyle =
        typography.bodySmall.copyWith(color: palette.contentColor);
    final Widget? customContent = widget.content ?? widget.child;
    final bool hasLink = widget.linkLabel != null;
    final bool hasInlineText =
        widget.title != null || widget.description != null || hasLink;
    final Widget? inlineText = hasInlineText
        ? Text.rich(
            TextSpan(
              style: descriptionStyle,
              children: <InlineSpan>[
                if (widget.title != null)
                  TextSpan(text: '${widget.title}  ', style: titleStyle),
                if (widget.description != null)
                  TextSpan(
                    text: hasLink
                        ? '${widget.description}  '
                        : widget.description,
                    style: descriptionStyle,
                  ),
                if (hasLink)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: _SeedCalloutLink(
                      label: widget.linkLabel!,
                      style: descriptionStyle.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: palette.contentColor,
                      ),
                      onPressed: widget.onLinkPressed,
                    ),
                  ),
              ],
            ),
            textAlign: TextAlign.start,
          )
        : null;
    final Widget contentWidget;
    if (inlineText != null && customContent != null) {
      contentWidget = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[inlineText, customContent],
      );
    } else if (inlineText != null) {
      contentWidget = inlineText;
    } else {
      contentWidget = customContent!;
    }
    final List<Widget> rowChildren = <Widget>[
      if (widget.prefixIcon != null) ...<Widget>[
        SizedBox(
          width: _dimensionX4,
          height: _dimensionX4,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: palette.contentColor,
                size: _dimensionX4,
              ),
              child: widget.prefixIcon!,
            ),
          ),
        ),
        const SizedBox(width: _dimensionX3),
      ],
      Expanded(child: contentWidget),
      if (actionable) ...<Widget>[
        const SizedBox(width: _dimensionX3),
        SizedBox(
          width: _dimensionX4,
          height: _dimensionX4,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: palette.contentColor,
                size: _dimensionX4,
              ),
              child: widget.suffixIcon ??
                  const Icon(Icons.chevron_right, size: _dimensionX4),
            ),
          ),
        ),
      ],
    ];
    final Widget row = Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: rowChildren,
    );
    final BoxDecoration rootDecoration = BoxDecoration(
      color: palette.isMagic ? null : palette.backgroundColor,
      gradient:
          palette.isMagic ? _magicGradient(dark: dark, pressed: false) : null,
      borderRadius: rootRadius,
    );
    if (dismissible) {
      final Widget closeButton = SeedPressSurface(
        onTap: _handleDismiss,
        backgroundColor: colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r2),
        minWidth: _dimensionX10,
        minHeight: _dimensionX10,
        padding: EdgeInsets.zero,
        isButton: true,
        semanticLabel: widget.closeButtonSemanticLabel ??
            MaterialLocalizations.of(context).closeButtonTooltip,
        child: SizedBox(
          width: _dimensionX10,
          height: _dimensionX10,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: palette.contentColor,
                size: _dimensionX4,
              ),
              child: widget.closeIcon ?? const Icon(Icons.close, size: 16),
            ),
          ),
        ),
      );
      const double rightPadding =
          _dimensionX3_5 + _dimensionX3 + _closeOuterSize;
      final Widget root = SizedBox(
        width: double.infinity,
        child: Semantics(
          container: true,
          label: widget.semanticLabel,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: _calloutMinHeight),
                decoration: rootDecoration,
                padding: EdgeInsets.fromLTRB(
                  _dimensionX3_5,
                  _dimensionX3_5,
                  rightPadding,
                  _dimensionX3_5,
                ),
                child: row,
              ),
              Positioned(
                right: _closeVisualRightInset,
                top: 0,
                bottom: 0,
                child: Center(child: closeButton),
              ),
            ],
          ),
        ),
      );
      return root;
    }
    if (actionable) {
      if (palette.isMagic) {
        return SizedBox(
          width: double.infinity,
          child: _SeedCalloutMagicSurface(
            onTap: _handleTap,
            borderRadius: rootRadius,
            padding: const EdgeInsets.all(_dimensionX3_5),
            minHeight: _calloutMinHeight,
            semanticLabel: widget.semanticLabel,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            child: row,
          ),
        );
      }
      return SizedBox(
        width: double.infinity,
        child: SeedPressSurface(
          onTap: _handleTap,
          backgroundColor: palette.backgroundColor,
          pressedBackgroundColor: palette.pressedBackgroundColor,
          borderRadius: rootRadius,
          padding: const EdgeInsets.all(_dimensionX3_5),
          minHeight: _calloutMinHeight,
          semanticLabel: widget.semanticLabel,
          isButton: true,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          cursor: SystemMouseCursors.click,
          child: row,
        ),
      );
    }
    final Widget root = SizedBox(
      width: double.infinity,
      child: Semantics(
        container: true,
        label: widget.semanticLabel,
        child: Container(
          constraints: const BoxConstraints(minHeight: _calloutMinHeight),
          decoration: rootDecoration,
          padding: const EdgeInsets.all(_dimensionX3_5),
          child: row,
        ),
      ),
    );
    return root;
  }
}

class _SeedCalloutMagicSurface extends StatefulWidget {
  const _SeedCalloutMagicSurface({
    required this.child,
    required this.onTap,
    required this.borderRadius,
    required this.padding,
    required this.minHeight,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<_SeedCalloutMagicSurface> createState() =>
      _SeedCalloutMagicSurfaceState();
}

class _SeedCalloutMagicSurfaceState extends State<_SeedCalloutMagicSurface> {
  bool _pressed = false;
  bool _hovered = false;

  void _handlePressStateChanged(bool pressed) {
    if (_pressed != pressed) {
      setState(() {
        _pressed = pressed;
      });
    }
  }

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool highlighted = _pressed || _hovered;
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: widget.onTap,
        backgroundColor: null,
        pressedBackgroundColor: null,
        borderRadius: widget.borderRadius,
        minHeight: widget.minHeight,
        padding: EdgeInsets.zero,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: SystemMouseCursors.click,
        onPressStateChanged: _handlePressStateChanged,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
          curve: SeedMotion.easing,
          constraints: BoxConstraints(minHeight: widget.minHeight),
          padding: widget.padding,
          decoration: BoxDecoration(
            gradient: _magicGradient(dark: dark, pressed: highlighted),
            borderRadius: widget.borderRadius,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _SeedCalloutLink extends StatefulWidget {
  const _SeedCalloutLink({
    required this.label,
    required this.style,
    required this.onPressed,
  });

  final String label;
  final TextStyle style;
  final VoidCallback? onPressed;

  @override
  State<_SeedCalloutLink> createState() => _SeedCalloutLinkState();
}

class _SeedCalloutLinkState extends State<_SeedCalloutLink> {
  bool _focused = false;

  void _handleFocusHighlight(bool focused) {
    if (_focused != focused) {
      setState(() {
        _focused = focused;
      });
    }
  }

  void _handlePressed() {
    if (widget.onPressed == null) {
      return;
    }
    SeedHaptics.tap();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: _handleFocusHighlight,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              _handlePressed();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (ButtonActivateIntent intent) {
              _handlePressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _handlePressed : null,
          child: CustomPaint(
            foregroundPainter: _focused && enabled
                ? _SeedCalloutFocusRingPainter(
                    color: colors.strokeFocusRing,
                    borderRadius: BorderRadius.circular(radii.r1),
                  )
                : null,
            child: Text(widget.label, style: widget.style),
          ),
        ),
      ),
    );
  }
}

class _SeedCalloutFocusRingPainter extends CustomPainter {
  const _SeedCalloutFocusRingPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

  static const double _strokeWidth = 2;
  static const double _offset = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = _offset + _strokeWidth / 2;
    final Rect rect = Rect.fromLTRB(
      -inset,
      -inset,
      size.width + inset,
      size.height + inset,
    );
    final BorderRadius ringRadius = BorderRadius.only(
      topLeft: Radius.circular(borderRadius.topLeft.x + inset),
      topRight: Radius.circular(borderRadius.topRight.x + inset),
      bottomLeft: Radius.circular(borderRadius.bottomLeft.x + inset),
      bottomRight: Radius.circular(borderRadius.bottomRight.x + inset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    canvas.drawRRect(ringRadius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(covariant _SeedCalloutFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class _SeedCalloutPalette {
  const _SeedCalloutPalette({
    this.backgroundColor,
    this.pressedBackgroundColor,
    required this.contentColor,
    this.isMagic = false,
  });

  final Color? backgroundColor;
  final Color? pressedBackgroundColor;
  final Color contentColor;
  final bool isMagic;
}

_SeedCalloutPalette _resolvePalette(
  SeedCalloutTone tone,
  SeedColors colors,
) {
  switch (tone) {
    case SeedCalloutTone.neutral:
      return _SeedCalloutPalette(
        backgroundColor: colors.bgNeutralWeak,
        pressedBackgroundColor: colors.bgNeutralWeakPressed,
        contentColor: colors.fgNeutral,
      );
    case SeedCalloutTone.informative:
      return _SeedCalloutPalette(
        backgroundColor: colors.bgInformativeWeak,
        pressedBackgroundColor: colors.bgInformativeWeakPressed,
        contentColor: colors.fgInformativeContrast,
      );
    case SeedCalloutTone.positive:
      return _SeedCalloutPalette(
        backgroundColor: colors.bgPositiveWeak,
        pressedBackgroundColor: colors.bgPositiveWeakPressed,
        contentColor: colors.fgPositiveContrast,
      );
    case SeedCalloutTone.warning:
      return _SeedCalloutPalette(
        backgroundColor: colors.bgWarningWeak,
        pressedBackgroundColor: colors.bgWarningWeakPressed,
        contentColor: colors.fgWarningContrast,
      );
    case SeedCalloutTone.critical:
      return _SeedCalloutPalette(
        backgroundColor: colors.bgCriticalWeak,
        pressedBackgroundColor: colors.bgCriticalWeakPressed,
        contentColor: colors.fgCriticalContrast,
      );
    case SeedCalloutTone.magic:
      return _SeedCalloutPalette(
        contentColor: colors.fgNeutral,
        isMagic: true,
      );
  }
}
