import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedPageBannerTone {
  neutral,
  informative,
  positive,
  warning,
  critical,
  magic,
}

enum SeedPageBannerVariant { weak, solid }

const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _dimensionX4 = 16;
const double _dimensionX10 = 40;
const double _lineHeightT3 = 18;
const double _lineHeightT4 = 19;
const double _iconTop = (_lineHeightT4 - _dimensionX4) / 2;
const double _trailingTop =
    _dimensionX2_5 + _lineHeightT4 / 2 - _dimensionX10 / 2;
const double _buttonPadding = (_dimensionX10 - _lineHeightT3) / 2;
const double _closeReservedWidth = 24;
const double _closeVisualRight =
    _dimensionX4 - (_dimensionX10 - _dimensionX4) / 2;
const double _actionVisualRight = _dimensionX4 - _buttonPadding;
const double _actionGap = _dimensionX1_5;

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

void _noop() {}

class SeedPageBannerButton extends StatelessWidget {
  const SeedPageBannerButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.enabled = true,
    this.color,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          label != null || child != null,
          'SeedPageBannerButton requires a label or child.',
        );

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final bool enabled;
  final Color? color;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Color resolvedColor =
        color ?? DefaultTextStyle.of(context).style.color ?? colors.fgNeutral;
    final TextStyle textStyle = SeedTypography.fromScale(
      3,
      weight: SeedTypography.bold,
    ).copyWith(color: resolvedColor);
    final bool effectiveEnabled = enabled;
    final VoidCallback? handleTap =
        effectiveEnabled ? (onPressed ?? _noop) : null;
    final Widget content = label != null
        ? Text(
            label!,
            style: textStyle,
            maxLines: 1,
            softWrap: false,
          )
        : DefaultTextStyle(
            style: textStyle,
            maxLines: 1,
            softWrap: false,
            child: child!,
          );
    return SeedPressSurface(
      onTap: handleTap,
      enabled: effectiveEnabled,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: BorderRadius.circular(radii.r1),
      padding: const EdgeInsets.all(_buttonPadding),
      minHeight: _dimensionX10,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: SystemMouseCursors.click,
      child: content,
    );
  }
}

class SeedPageBanner extends StatefulWidget {
  const SeedPageBanner({
    super.key,
    this.title,
    this.description,
    this.content,
    this.child,
    this.prefixIcon,
    this.suffix,
    this.suffixIcon,
    this.actionLabel,
    this.onAction,
    this.actionSemanticLabel,
    this.tone = SeedPageBannerTone.neutral,
    this.variant = SeedPageBannerVariant.weak,
    this.onTap,
    this.onDismiss,
    this.onClose,
    this.closeIcon,
    this.closeButtonSemanticLabel,
    this.open,
    this.defaultOpen = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
  })  : assert(
          content == null || child == null,
          'Provide either content or child, not both.',
        ),
        assert(
          title != null ||
              description != null ||
              content != null ||
              child != null,
          'SeedPageBanner requires a title, description, content, or child.',
        ),
        assert(
          suffix == null || actionLabel == null,
          'Provide either suffix or actionLabel, not both.',
        ),
        assert(
          actionLabel != null || onAction == null,
          'onAction requires actionLabel.',
        ),
        assert(
          tone != SeedPageBannerTone.magic ||
              variant == SeedPageBannerVariant.weak,
          'Magic tone is only available for the weak variant.',
        );

  final String? title;
  final String? description;
  final Widget? content;
  final Widget? child;
  final Widget? prefixIcon;
  final Widget? suffix;
  final Widget? suffixIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? actionSemanticLabel;
  final SeedPageBannerTone tone;
  final SeedPageBannerVariant variant;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final VoidCallback? onClose;
  final Widget? closeIcon;
  final String? closeButtonSemanticLabel;
  final bool? open;
  final bool defaultOpen;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;

  @override
  State<SeedPageBanner> createState() => _SeedPageBannerState();
}

class _SeedPageBannerState extends State<SeedPageBanner> {
  bool _open = true;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _open = widget.defaultOpen;
  }

  @override
  void didUpdateWidget(covariant SeedPageBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != null && widget.open != oldWidget.open && widget.open!) {
      _open = true;
    }
    if (widget.onTap == null && _pressed) {
      _pressed = false;
    }
  }

  bool get _isOpen => widget.open ?? _open;

  void _handleDismiss() {
    if (!widget.enabled || !_isOpen) {
      return;
    }
    if (widget.open == null) {
      setState(() {
        _open = false;
      });
    }
    widget.onDismiss?.call();
    widget.onClose?.call();
  }

  void _handleTap() {
    if (!widget.enabled) {
      return;
    }
    widget.onTap?.call();
  }

  void _handlePressStateChanged(bool pressed) {
    if (_pressed != pressed) {
      setState(() {
        _pressed = pressed;
      });
    }
  }

  double _measureActionWidth(BuildContext context, TextStyle style) {
    final String label = widget.actionLabel ?? '';
    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOpen) {
      return const SizedBox.shrink();
    }
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final _SeedPageBannerPalette palette =
        _resolvePalette(widget.tone, widget.variant, colors);
    final bool dismissible = widget.onDismiss != null || widget.onClose != null;
    final bool actionable = !dismissible && widget.onTap != null;
    final bool hasActionLabel = widget.actionLabel != null;
    final bool hasSuffix = widget.suffix != null;
    final TextStyle titleStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.bold,
    ).copyWith(color: palette.contentColor);
    final TextStyle descriptionStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.medium,
    ).copyWith(color: palette.contentColor);
    final bool hasInlineText =
        widget.title != null || widget.description != null;
    final Widget? inlineText = hasInlineText
        ? Text.rich(
            TextSpan(
              style: descriptionStyle,
              children: <InlineSpan>[
                if (widget.title != null)
                  TextSpan(text: '${widget.title}  ', style: titleStyle),
                if (widget.description != null)
                  TextSpan(
                    text: widget.description,
                    style: descriptionStyle,
                  ),
              ],
            ),
            textAlign: TextAlign.start,
          )
        : null;
    final Widget? customContent = widget.content ?? widget.child;
    final Widget bodyContent;
    if (inlineText != null && customContent != null) {
      bodyContent = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          inlineText,
          const SizedBox(height: _dimensionX1_5),
          customContent,
        ],
      );
    } else {
      bodyContent = inlineText ?? customContent!;
    }
    final Widget? prefix = widget.prefixIcon == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: _iconTop),
            child: SizedBox(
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
          );
    final Widget chevron = widget.suffixIcon ??
        const Icon(Icons.chevron_right, size: _dimensionX4);
    final TextStyle actionTextStyle = SeedTypography.fromScale(
      3,
      weight: SeedTypography.bold,
    ).copyWith(color: palette.contentColor);
    final double actionTextWidth =
        hasActionLabel ? _measureActionWidth(context, actionTextStyle) : 0;
    final double trailingReserve = (dismissible ? _closeReservedWidth : 0) +
        (hasActionLabel
            ? actionTextWidth +
                _actionGap +
                (dismissible ? _dimensionX10 + _actionGap : 0)
            : 0);
    final EdgeInsets bodyPadding = EdgeInsets.fromLTRB(
      _dimensionX4,
      _dimensionX2_5,
      _dimensionX4 + trailingReserve,
      _dimensionX2_5,
    );
    Widget buildBodyRow({required bool trailingChevron}) {
      return Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (prefix != null) ...<Widget>[
            prefix,
            const SizedBox(width: _dimensionX2),
          ],
          Expanded(child: bodyContent),
          if (hasSuffix) ...<Widget>[
            const SizedBox(width: _actionGap),
            widget.suffix!,
          ],
          if (trailingChevron) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(left: _dimensionX2, top: _iconTop),
              child: SizedBox(
                width: _dimensionX4,
                height: _dimensionX4,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: palette.contentColor,
                      size: _dimensionX4,
                    ),
                    child: chevron,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (actionable) {
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      final Widget row = Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _dimensionX4,
          vertical: _dimensionX2_5,
        ),
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? SeedMotion.pressScale : 1,
          duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
          curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
          child: buildBodyRow(trailingChevron: true),
        ),
      );
      final Widget content;
      if (palette.isMagic) {
        content = AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
          curve: SeedMotion.easing,
          decoration: BoxDecoration(
            gradient: _magicGradient(dark: dark, pressed: _pressed),
          ),
          child: row,
        );
      } else {
        content = row;
      }
      final Widget surface = SeedPressSurface(
        onTap: _handleTap,
        enabled: widget.enabled,
        scaleOnPress: false,
        backgroundColor: palette.isMagic ? null : palette.background,
        pressedBackgroundColor:
            palette.isMagic ? null : palette.pressedBackground,
        padding: EdgeInsets.zero,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: SystemMouseCursors.click,
        onPressStateChanged: _handlePressStateChanged,
        child: ExcludeSemantics(
          excluding: widget.semanticLabel != null,
          child: content,
        ),
      );
      return SizedBox(
        width: double.infinity,
        child: DefaultTextStyle(
          style: descriptionStyle,
          child: IconTheme(
            data: IconThemeData(
              color: palette.contentColor,
              size: _dimensionX4,
            ),
            child: surface,
          ),
        ),
      );
    }

    final Widget bodyRow = buildBodyRow(trailingChevron: false);
    final List<Widget> stackChildren = <Widget>[
      Padding(padding: bodyPadding, child: bodyRow),
    ];
    if (hasActionLabel) {
      final double actionRight = dismissible
          ? _closeReservedWidth + _actionVisualRight + 4
          : _actionVisualRight;
      stackChildren.add(
        Positioned(
          right: actionRight,
          top: _trailingTop,
          child: SeedPageBannerButton(
            label: widget.actionLabel,
            onPressed: widget.onAction,
            enabled: widget.enabled,
            color: palette.contentColor,
            semanticLabel: widget.actionSemanticLabel,
          ),
        ),
      );
    }
    if (dismissible) {
      final String closeLabel = widget.closeButtonSemanticLabel ??
          MaterialLocalizations.of(context).closeButtonTooltip;
      stackChildren.add(
        Positioned(
          right: _closeVisualRight,
          top: _trailingTop,
          child: SeedPressSurface(
            onTap: _handleDismiss,
            enabled: widget.enabled,
            backgroundColor: colors.bgTransparent,
            pressedBackgroundColor: colors.bgTransparentPressed,
            borderRadius: BorderRadius.circular(radii.r2),
            minWidth: _dimensionX10,
            minHeight: _dimensionX10,
            padding: EdgeInsets.zero,
            isButton: true,
            semanticLabel: closeLabel,
            cursor: SystemMouseCursors.click,
            child: SizedBox(
              width: _dimensionX10,
              height: _dimensionX10,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    color: palette.contentColor,
                    size: _dimensionX4,
                  ),
                  child: widget.closeIcon ??
                      const Icon(Icons.close, size: _dimensionX4),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final Widget stack = Stack(
      clipBehavior: Clip.none,
      children: stackChildren,
    );
    final Widget decorated = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.isMagic ? null : palette.background,
        gradient:
            palette.isMagic ? _magicGradient(dark: dark, pressed: false) : null,
      ),
      child: stack,
    );
    final Widget root = widget.semanticLabel == null
        ? decorated
        : Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.semanticLabel,
            child: decorated,
          );
    return DefaultTextStyle(
      style: descriptionStyle,
      child: IconTheme(
        data: IconThemeData(color: palette.contentColor, size: _dimensionX4),
        child: root,
      ),
    );
  }
}

class _SeedPageBannerPalette {
  const _SeedPageBannerPalette({
    this.background,
    this.pressedBackground,
    required this.contentColor,
    this.isMagic = false,
  });

  final Color? background;
  final Color? pressedBackground;
  final Color contentColor;
  final bool isMagic;
}

_SeedPageBannerPalette _resolvePalette(
  SeedPageBannerTone tone,
  SeedPageBannerVariant variant,
  SeedColors colors,
) {
  final bool solid = variant == SeedPageBannerVariant.solid;
  switch (tone) {
    case SeedPageBannerTone.neutral:
      if (solid) {
        return _SeedPageBannerPalette(
          background: colors.bgNeutralSolid,
          pressedBackground: colors.bgNeutralSolidPressed,
          contentColor: colors.fgOnNeutralSolid,
        );
      }
      return _SeedPageBannerPalette(
        background: colors.bgNeutralWeak,
        pressedBackground: colors.bgNeutralWeakPressed,
        contentColor: colors.fgNeutral,
      );
    case SeedPageBannerTone.informative:
      if (solid) {
        return _SeedPageBannerPalette(
          background: colors.bgInformativeSolid,
          pressedBackground: colors.bgInformativeSolidPressed,
          contentColor: colors.fgOnInformativeSolid,
        );
      }
      return _SeedPageBannerPalette(
        background: colors.bgInformativeWeak,
        pressedBackground: colors.bgInformativeWeakPressed,
        contentColor: colors.fgInformativeContrast,
      );
    case SeedPageBannerTone.positive:
      if (solid) {
        return _SeedPageBannerPalette(
          background: colors.bgPositiveSolid,
          pressedBackground: colors.bgPositiveSolidPressed,
          contentColor: colors.fgOnPositiveSolid,
        );
      }
      return _SeedPageBannerPalette(
        background: colors.bgPositiveWeak,
        pressedBackground: colors.bgPositiveWeakPressed,
        contentColor: colors.fgPositiveContrast,
      );
    case SeedPageBannerTone.warning:
      if (solid) {
        return _SeedPageBannerPalette(
          background: colors.bgWarningSolid,
          pressedBackground: colors.bgWarningSolidPressed,
          contentColor: colors.fgOnWarningSolid,
        );
      }
      return _SeedPageBannerPalette(
        background: colors.bgWarningWeak,
        pressedBackground: colors.bgWarningWeakPressed,
        contentColor: colors.fgWarningContrast,
      );
    case SeedPageBannerTone.critical:
      if (solid) {
        return _SeedPageBannerPalette(
          background: colors.bgCriticalSolid,
          pressedBackground: colors.bgCriticalSolidPressed,
          contentColor: colors.fgOnCriticalSolid,
        );
      }
      return _SeedPageBannerPalette(
        background: colors.bgCriticalWeak,
        pressedBackground: colors.bgCriticalWeakPressed,
        contentColor: colors.fgCriticalContrast,
      );
    case SeedPageBannerTone.magic:
      return _SeedPageBannerPalette(
        contentColor: colors.fgNeutral,
        isMagic: true,
      );
  }
}
