import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_typography.dart';
import 'seed_button.dart';
import 'seed_press_surface.dart';

enum SeedFooterLinkTextSize { large, medium }

const double _dimensionX1 = 4;
const double _dimensionX4 = 16;
const double _linkColumnMinWidth = 100;
const ValueKey<String> _linkTextStyleKey =
    ValueKey<String>('seed_footer_link_text_style');

class SeedFooterLinkItem {
  const SeedFooterLinkItem({
    required this.label,
    this.onTap,
    this.showExternalIcon = false,
    this.enabled = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onTap;
  final bool showExternalIcon;
  final bool enabled;
  final String? semanticLabel;
}

class SeedFooter extends StatelessWidget {
  const SeedFooter({
    super.key,
    required this.children,
    this.maxWidth = defaultMaxWidth,
    this.padding = const EdgeInsets.symmetric(
      horizontal: defaultPaddingX,
      vertical: defaultPaddingY,
    ),
    this.gap = defaultGap,
    this.semanticLabel,
  });

  static const double defaultMaxWidth = 1040;
  static const double defaultPaddingX = 32;
  static const double defaultPaddingY = 40;
  static const double defaultGap = 16;

  final List<Widget> children;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final double gap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final List<Widget> stackedChildren = <Widget>[];
    for (int index = 0; index < children.length; index++) {
      if (index > 0) {
        stackedChildren.add(SizedBox(height: gap));
      }
      stackedChildren.add(children[index]);
    }
    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: stackedChildren,
    );
    final Widget padded = Padding(padding: padding, child: content);
    final Widget constrained = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: padded),
    );
    final Widget centered = Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: constrained,
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: centered,
    );
  }
}

class SeedFooterLinkText extends StatefulWidget {
  const SeedFooterLinkText({
    super.key,
    this.label,
    this.child,
    this.onTap,
    this.size = SeedFooterLinkTextSize.medium,
    this.suffixIcon,
    this.showExternalIcon = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null || child != null,
          'SeedFooterLinkText requires a label or child.',
        );

  final String? label;
  final Widget? child;
  final VoidCallback? onTap;
  final SeedFooterLinkTextSize size;
  final Widget? suffixIcon;
  final bool showExternalIcon;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedFooterLinkText> createState() => _SeedFooterLinkTextState();
}

class _SeedFooterLinkTextState extends State<SeedFooterLinkText> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant SeedFooterLinkText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _hovered = false;
      _pressed = false;
    }
  }

  void _setHovered(bool value) {
    if (!widget.enabled || _hovered == value) {
      return;
    }
    setState(() {
      _hovered = value;
    });
  }

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  _SeedFooterLinkMetrics _metricsFor(SeedFooterLinkTextSize size) {
    switch (size) {
      case SeedFooterLinkTextSize.large:
        return const _SeedFooterLinkMetrics(
          textScale: 5,
          suffixIconSize: 14,
        );
      case SeedFooterLinkTextSize.medium:
        return const _SeedFooterLinkMetrics(
          textScale: 4,
          suffixIconSize: 12,
        );
    }
  }

  Color _baseColor(SeedColors colors) {
    switch (widget.size) {
      case SeedFooterLinkTextSize.large:
        return widget.enabled ? colors.fgNeutral : colors.fgDisabled;
      case SeedFooterLinkTextSize.medium:
        return widget.enabled ? colors.fgNeutralMuted : colors.fgDisabled;
    }
  }

  Color _activeColor(SeedColors colors) {
    switch (widget.size) {
      case SeedFooterLinkTextSize.large:
        return colors.fgNeutralSubtle;
      case SeedFooterLinkTextSize.medium:
        return colors.fgNeutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedFooterLinkMetrics metrics = _metricsFor(widget.size);
    final bool active = widget.enabled && (_pressed || _hovered);
    final Color baseColor = _baseColor(colors);
    final Color color = active ? _activeColor(colors) : baseColor;
    final TextStyle textStyle = SeedTypography.fromScale(
      metrics.textScale,
      weight: SeedTypography.medium,
    ).copyWith(color: color);
    final Duration colorDuration =
        reduceMotion ? Duration.zero : SeedMotion.colorTransition;

    final Widget textContent =
        widget.label != null ? Text(widget.label!) : widget.child!;
    final Widget text = AnimatedDefaultTextStyle(
      key: _linkTextStyleKey,
      duration: colorDuration,
      curve: SeedMotion.easing,
      style: textStyle,
      child: textContent,
    );

    final Widget? suffix = widget.suffixIcon ??
        (widget.showExternalIcon
            ? Icon(Icons.north_east, size: metrics.suffixIconSize)
            : null);
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        text,
        if (suffix != null) ...<Widget>[
          const SizedBox(width: _dimensionX1),
          SizedBox(
            width: metrics.suffixIconSize,
            height: metrics.suffixIconSize,
            child: IconTheme(
              data: IconThemeData(
                color: baseColor,
                size: metrics.suffixIconSize,
              ),
              child: ClipRect(
                child: Center(child: suffix),
              ),
            ),
          ),
        ],
      ],
    );

    final Widget surface = SeedPressSurface(
      onTap: widget.enabled ? widget.onTap : null,
      enabled: widget.enabled,
      scaleOnPress: false,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      onPressStateChanged: _setPressed,
      child: row,
    );

    final Widget hoverRegion = MouseRegion(
      onEnter: widget.enabled ? (_) => _setHovered(true) : null,
      onExit: widget.enabled ? (_) => _setHovered(false) : null,
      child: surface,
    );

    final String? resolvedLabel = widget.semanticLabel ?? widget.label;
    final bool hasExplicitLabel = resolvedLabel != null;

    return Semantics(
      container: true,
      link: true,
      enabled: widget.enabled,
      label: resolvedLabel,
      excludeSemantics: hasExplicitLabel,
      onTap: hasExplicitLabel && widget.enabled ? widget.onTap : null,
      child: hoverRegion,
    );
  }
}

class _SeedFooterLinkMetrics {
  const _SeedFooterLinkMetrics({
    required this.textScale,
    required this.suffixIconSize,
  });

  final int textScale;
  final double suffixIconSize;
}

class SeedFooterLinkColumn extends StatelessWidget {
  const SeedFooterLinkColumn({
    super.key,
    required this.title,
    required this.links,
    this.minWidth = _linkColumnMinWidth,
    this.linkSize = SeedFooterLinkTextSize.large,
  });

  final String title;
  final List<SeedFooterLinkItem> links;
  final double minWidth;
  final SeedFooterLinkTextSize linkSize;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final TextStyle titleStyle = SeedTypography.fromScale(
      3,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.fgNeutralMuted);
    final List<Widget> columnChildren = <Widget>[
      Text(title, style: titleStyle),
    ];
    for (final SeedFooterLinkItem link in links) {
      columnChildren.add(const SizedBox(height: _dimensionX4));
      columnChildren.add(
        SeedFooterLinkText(
          label: link.label,
          onTap: link.onTap,
          size: linkSize,
          showExternalIcon: link.showExternalIcon,
          enabled: link.enabled,
          semanticLabel: link.semanticLabel,
        ),
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: columnChildren,
      ),
    );
  }
}

class SeedFooterSocialButton extends StatelessWidget {
  const SeedFooterSocialButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SeedButton(
      variant: SeedButtonVariant.ghost,
      size: SeedButtonSize.large,
      layout: SeedButtonLayout.iconOnly,
      icon: icon,
      onPressed: onPressed,
      enabled: enabled,
      semanticLabel: semanticLabel,
    );
  }
}
