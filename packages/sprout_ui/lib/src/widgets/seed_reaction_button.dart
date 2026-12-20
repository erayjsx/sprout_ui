import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedReactionButtonSize { xsmall, small }

const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX3 = 12;
const double _dimensionX3_5 = 14;
const double _dimensionX8 = 32;
const double _dimensionX9 = 36;
const double _reactionIconSize = 18;
const double _reactionProgressSize = 14;
const double _reactionProgressThickness = 2;
const double _reactionStrokeWidth = 1;
const int _reactionLabelScale = 3;

class SeedReactionButton extends StatefulWidget {
  const SeedReactionButton({
    super.key,
    this.label,
    this.child,
    this.prefixIcon,
    this.count,
    this.pressed,
    this.defaultPressed = false,
    this.onPressedChanged,
    this.onPressed,
    this.size = SeedReactionButtonSize.small,
    this.disabled = false,
    this.loading = false,
    this.isLoading = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        );

  final String? label;
  final Widget? child;
  final Widget? prefixIcon;
  final String? count;
  final bool? pressed;
  final bool defaultPressed;
  final ValueChanged<bool>? onPressedChanged;
  final VoidCallback? onPressed;
  final SeedReactionButtonSize size;
  final bool disabled;
  final bool loading;
  final bool isLoading;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedReactionButton> createState() => _SeedReactionButtonState();
}

class _SeedReactionButtonState extends State<SeedReactionButton> {
  late bool _internalPressed;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _internalPressed = widget.defaultPressed;
  }

  @override
  void didUpdateWidget(covariant SeedReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled) {
      _hovered = false;
    }
  }

  bool get _selected => widget.pressed ?? _internalPressed;

  bool get _loading => widget.loading || widget.isLoading;

  void _handleHoverChanged(bool hovered) {
    if (!mounted) {
      return;
    }
    if (widget.disabled || _hovered == hovered) {
      return;
    }
    setState(() {
      _hovered = hovered;
    });
  }

  void _toggle() {
    if (widget.disabled) {
      return;
    }
    final bool next = !_selected;
    if (widget.pressed == null) {
      setState(() {
        _internalPressed = next;
      });
    }
    widget.onPressedChanged?.call(next);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool selected = _selected;
    final bool loading = _loading;
    final bool disabled = widget.disabled;
    final _SeedReactionButtonMetrics metrics = _metricsFor(widget.size);

    Color background;
    Color contentColor;
    Color spinnerTrack;
    Color spinnerRange;
    BoxBorder? border;
    if (selected) {
      background = colors.bgTransparent;
      contentColor = colors.fgBrand;
      border = Border.all(
        color: colors.strokeBrandWeak,
        width: _reactionStrokeWidth,
      );
      spinnerTrack = colors.palette.carrot200;
      spinnerRange = colors.fgBrand;
    } else {
      background = colors.bgTransparent;
      contentColor = colors.fgNeutral;
      border = Border.all(
        color: colors.strokeNeutralWeak,
        width: _reactionStrokeWidth,
      );
      spinnerTrack = colors.palette.gray500;
      spinnerRange = colors.fgNeutral;
    }
    if (disabled) {
      background = colors.bgDisabled;
      contentColor = colors.fgDisabled;
      border = null;
    }
    if (loading) {
      background =
          selected ? colors.bgTransparentPressed : colors.bgNeutralWeakPressed;
      if (selected) {
        border = Border.all(
          color: colors.strokeBrandWeak,
          width: _reactionStrokeWidth,
        );
        spinnerTrack = colors.palette.carrot200;
        spinnerRange = colors.fgBrand;
      }
    }

    final TextStyle labelStyle = SeedTypography.fromScale(
      _reactionLabelScale,
      weight: SeedTypography.medium,
    ).copyWith(color: contentColor);
    final TextStyle countStyle = SeedTypography.fromScale(
      _reactionLabelScale,
      weight: SeedTypography.bold,
    ).copyWith(color: contentColor);

    final List<Widget> contentChildren = <Widget>[];
    if (widget.prefixIcon != null) {
      contentChildren.add(
        SizedBox(
          width: _reactionIconSize,
          height: _reactionIconSize,
          child: IconTheme(
            data: IconThemeData(
              color: contentColor,
              size: _reactionIconSize,
            ),
            child: ClipRect(
              child: Center(child: widget.prefixIcon!),
            ),
          ),
        ),
      );
    }
    if (widget.label != null || widget.child != null) {
      if (contentChildren.isNotEmpty) {
        contentChildren.add(const SizedBox(width: _dimensionX1));
      }
      if (widget.label != null) {
        contentChildren.add(
          Text(
            widget.label!,
            style: labelStyle,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        );
      } else {
        contentChildren.add(
          DefaultTextStyle(
            style: labelStyle,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            child: widget.child!,
          ),
        );
      }
    }
    if (widget.count != null) {
      if (contentChildren.isNotEmpty) {
        contentChildren.add(const SizedBox(width: _dimensionX1));
      }
      contentChildren.add(
        Text(
          widget.count!,
          style: countStyle,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    final Widget baseContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: contentChildren,
    );

    Widget content = baseContent;
    if (loading) {
      content = Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Opacity(opacity: 0, child: baseContent),
          SizedBox(
            width: _reactionProgressSize,
            height: _reactionProgressSize,
            child: CircularProgressIndicator(
              value: null,
              strokeWidth: _reactionProgressThickness,
              strokeCap: StrokeCap.round,
              backgroundColor: spinnerTrack,
              valueColor: AlwaysStoppedAnimation<Color>(spinnerRange),
            ),
          ),
        ],
      );
    }

    final bool hovered = !disabled && !loading && _hovered;
    final Color surfaceBackground =
        hovered ? colors.bgTransparentPressed : background;
    final Color pressedBackgroundColor =
        loading && !selected ? background : colors.bgTransparentPressed;
    final Widget surface = MouseRegion(
      onEnter: disabled ? null : (_) => _handleHoverChanged(true),
      onExit: disabled ? null : (_) => _handleHoverChanged(false),
      child: SeedPressSurface(
        onTap: disabled ? null : _toggle,
        enabled: !disabled,
        backgroundColor: surfaceBackground,
        pressedBackgroundColor: pressedBackgroundColor,
        borderRadius: BorderRadius.circular(radii.full),
        border: border,
        padding: EdgeInsets.symmetric(
          horizontal: metrics.paddingX,
          vertical: metrics.paddingY,
        ),
        minHeight: metrics.minHeight,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: disabled ? SystemMouseCursors.forbidden : null,
        child: content,
      ),
    );

    return Semantics(
      container: true,
      button: true,
      enabled: !disabled,
      toggled: selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.semanticLabel != null && !disabled ? _toggle : null,
      child: surface,
    );
  }

  static _SeedReactionButtonMetrics _metricsFor(SeedReactionButtonSize size) {
    switch (size) {
      case SeedReactionButtonSize.xsmall:
        return const _SeedReactionButtonMetrics(
          minHeight: _dimensionX8,
          paddingX: _dimensionX3,
          paddingY: _dimensionX1_5,
        );
      case SeedReactionButtonSize.small:
        return const _SeedReactionButtonMetrics(
          minHeight: _dimensionX9,
          paddingX: _dimensionX3_5,
          paddingY: _dimensionX2,
        );
    }
  }
}

class _SeedReactionButtonMetrics {
  const _SeedReactionButtonMetrics({
    required this.minHeight,
    required this.paddingX,
    required this.paddingY,
  });

  final double minHeight;
  final double paddingX;
  final double paddingY;
}
