import 'package:flutter/services.dart'
    show LengthLimitingTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedTextFieldVariant { outline, underline }

enum SeedTextFieldSize { large, medium }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _dimensionX3 = 12;
const double _dimensionX3_5 = 14;
const double _dimensionX4 = 16;
const double _dimensionX4_5 = 18;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _dimensionX10 = 40;
const double _dimensionX13 = 52;
const double _multilineMinHeightLarge = 94;
const double _multilineMinHeightMedium = 82;
const double _underlineMediumMinHeight = 34;
const double _clearIconLarge = 22;

class SeedTextField extends StatefulWidget {
  const SeedTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.onTapOutside,
    this.onClear,
    this.label,
    this.labelWeight = SeedTypography.medium,
    this.required = false,
    this.showRequiredIndicator = false,
    this.indicator,
    this.description,
    this.errorMessage,
    this.invalid = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.placeholder,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.suffix,
    this.showClearButton = false,
    this.clearButtonSemanticLabel = '\uC9C0\uC6B0\uAE30',
    this.maxLength,
    this.hideCharacterCount = false,
    this.multiline = false,
    this.minLines,
    this.maxLines,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.variant = SeedTextFieldVariant.outline,
    this.size = SeedTextFieldSize.large,
    this.semanticsLabel,
    this.textAlign = TextAlign.start,
    this.cursorColor,
    this.scrollPhysics,
    this.style,
  }) : assert(
          !(obscureText && multiline),
          'obscureText cannot be combined with multiline.',
        );

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onClear;
  final String? label;
  final FontWeight labelWeight;
  final bool required;
  final bool showRequiredIndicator;
  final String? indicator;
  final String? description;
  final String? errorMessage;
  final bool invalid;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final String? placeholder;
  final Widget? prefixIcon;
  final String? prefix;
  final Widget? suffixIcon;
  final String? suffix;
  final bool showClearButton;
  final String clearButtonSemanticLabel;
  final int? maxLength;
  final bool hideCharacterCount;
  final bool multiline;
  final int? minLines;
  final int? maxLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final SeedTextFieldVariant variant;
  final SeedTextFieldSize size;
  final String? semanticsLabel;
  final TextAlign textAlign;
  final Color? cursorColor;
  final ScrollPhysics? scrollPhysics;
  final TextStyle? style;

  @override
  State<SeedTextField> createState() => _SeedTextFieldState();
}

class _SeedTextFieldState extends State<SeedTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _attachController();
    _attachFocusNode();
  }

  void _attachController() {
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = TextEditingController(text: widget.initialValue ?? '');
      _ownsController = true;
    }
    _controller.addListener(_handleTextChanged);
  }

  void _attachFocusNode() {
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
      _ownsFocusNode = false;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant SeedTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleTextChanged);
      if (_ownsController) {
        _controller.dispose();
      }
      _attachController();
    }
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChanged);
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _attachFocusNode();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }
    final bool focused = _focusNode.hasFocus;
    if (focused != _focused) {
      setState(() {
        _focused = focused;
      });
    }
  }

  void _handleClear() {
    if (!widget.enabled || widget.readOnly) {
      return;
    }
    final bool hadFocus = _focusNode.hasFocus;
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (hadFocus) {
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double fontScale =
        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(0.8, 1.5);
    final bool isDisabled = !widget.enabled;
    final bool isInvalid = widget.invalid;
    final bool effectiveMultiline = widget.multiline ||
        (widget.maxLines != null && widget.maxLines != 1) ||
        (widget.minLines != null && widget.minLines! > 1);
    assert(
      !(widget.obscureText && effectiveMultiline),
      'Obscured fields cannot be multiline.',
    );
    final _SeedTextFieldMetrics metrics = _SeedTextFieldMetrics.resolve(
      widget.variant,
      widget.size,
      radii,
    );

    final Color valueColor;
    final Color placeholderColor;
    if (isDisabled) {
      valueColor = colors.fgDisabled;
      placeholderColor = colors.fgDisabled;
    } else if (widget.variant == SeedTextFieldVariant.underline &&
        widget.readOnly) {
      valueColor = colors.fgNeutralMuted;
      placeholderColor = colors.fgNeutralMuted;
    } else {
      valueColor = colors.fgNeutral;
      placeholderColor = colors.fgPlaceholder;
    }
    final TextStyle baseTextStyle = metrics.textStyle;
    final TextStyle valueStyle = baseTextStyle.copyWith(color: valueColor);
    final TextStyle placeholderStyle =
        baseTextStyle.copyWith(color: placeholderColor);
    final Color prefixTextColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Color suffixTextColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Color slotIconColor =
        isDisabled ? colors.fgDisabled : colors.fgNeutralMuted;

    final bool isOutline = widget.variant == SeedTextFieldVariant.outline;
    final BorderRadius? frameRadius =
        isOutline ? BorderRadius.circular(metrics.radius) : null;
    final bool filledDisabledBackground =
        isOutline && (isDisabled || widget.readOnly);
    final Color backgroundColor =
        filledDisabledBackground ? colors.bgDisabled : Colors.transparent;
    final BoxBorder baseBorder = isOutline
        ? Border.all(color: colors.strokeNeutralWeak, width: 1)
        : Border(
            bottom: BorderSide(color: colors.strokeNeutralWeak, width: 1),
          );
    final bool showFocus = _focused && widget.enabled && !widget.readOnly;
    final Color overlayColor = isInvalid
        ? colors.strokeCriticalSolid
        : (showFocus ? colors.strokeNeutralContrast : Colors.transparent);
    final BoxBorder overlayBorder = isOutline
        ? Border.all(color: overlayColor, width: 2)
        : Border(
            bottom: BorderSide(color: overlayColor, width: 2),
          );

    final List<TextInputFormatter>? resolvedFormatters =
        (widget.inputFormatters == null && widget.maxLength == null)
            ? null
            : <TextInputFormatter>[
                ...?widget.inputFormatters,
                if (widget.maxLength != null)
                  LengthLimitingTextInputFormatter(widget.maxLength),
              ];

    final Widget editable = TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType ??
          (effectiveMultiline ? TextInputType.multiline : null),
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: resolvedFormatters,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      maxLines: effectiveMultiline ? widget.maxLines : 1,
      minLines: effectiveMultiline
          ? widget.minLines ?? (widget.maxLines != null ? 1 : null)
          : null,
      textAlign: widget.textAlign,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTap: () {
        if (widget.enabled) {
          SeedHaptics.tap();
        }
        widget.onTap?.call();
      },
      onTapOutside: widget.onTapOutside,
      scrollPhysics: widget.scrollPhysics,
      cursorColor: widget.cursorColor,
      style: widget.style == null ? valueStyle : valueStyle.merge(widget.style),
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: placeholderStyle,
        hintMaxLines: effectiveMultiline ? widget.maxLines : 1,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        filled: false,
      ),
    );

    final Widget inputField = effectiveMultiline
        ? ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  metrics.multilineMinHeight - metrics.multilinePaddingY * 2,
            ),
            child: editable,
          )
        : editable;

    final bool showClear = widget.showClearButton &&
        !isDisabled &&
        !widget.readOnly &&
        _controller.text.isNotEmpty;

    final List<Widget> inputChildren = <Widget>[
      if (widget.prefixIcon != null)
        _buildSlotIcon(
          widget.prefixIcon!,
          metrics.iconSize,
          slotIconColor,
        ),
      if (widget.prefix != null)
        Text(
          widget.prefix!,
          maxLines: 1,
          softWrap: false,
          style: baseTextStyle.copyWith(color: prefixTextColor),
        ),
      Expanded(child: inputField),
      if (showClear)
        SeedPressSurface(
          onTap: _handleClear,
          borderRadius: BorderRadius.circular(radii.full),
          semanticLabel: widget.clearButtonSemanticLabel,
          isButton: true,
          child: Icon(
            Icons.cancel,
            size: metrics.clearIconSize,
            color: colors.fgNeutralSubtle,
          ),
        ),
      if (widget.suffix != null)
        Text(
          widget.suffix!,
          maxLines: 1,
          softWrap: false,
          style: baseTextStyle.copyWith(color: suffixTextColor),
        ),
      if (widget.suffixIcon != null)
        _buildSlotIcon(
          widget.suffixIcon!,
          metrics.iconSize,
          slotIconColor,
        ),
    ];

    final Widget frame = Container(
      key: const ValueKey<String>('seed_text_field_input_frame'),
      constraints: BoxConstraints(
        minHeight:
            effectiveMultiline ? metrics.multilineMinHeight : metrics.minHeight,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.paddingX,
        vertical: effectiveMultiline
            ? metrics.multilinePaddingY
            : metrics.singlelinePaddingY,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: frameRadius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: frameRadius,
        border: baseBorder,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: metrics.gap,
        children: inputChildren,
      ),
    );

    final Widget overlay = Positioned.fill(
      child: IgnorePointer(
        child: AnimatedContainer(
          key: const ValueKey<String>('seed_text_field_border_overlay'),
          duration: reduceMotion ? Duration.zero : SeedMotion.d2,
          curve: SeedMotion.easing,
          decoration: BoxDecoration(
            borderRadius: frameRadius,
            border: overlayBorder,
          ),
        ),
      ),
    );

    Widget inputArea = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[frame, overlay],
    );
    final String? resolvedSemanticsLabel =
        widget.semanticsLabel ?? widget.label;
    if (resolvedSemanticsLabel != null) {
      inputArea = Semantics(
        label: resolvedSemanticsLabel,
        child: inputArea,
      );
    }

    Widget? header;
    if (widget.label != null ||
        widget.indicator != null ||
        widget.showRequiredIndicator) {
      final TextStyle labelStyle = SeedTypography.fromScale(
        5,
        weight: widget.labelWeight,
      ).copyWith(color: colors.fgNeutral);
      final TextStyle indicatorStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
      ).copyWith(
        color: colors.fgNeutralSubtle,
        height: 22 / 14,
      );
      header = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.label != null)
              Flexible(
                child: Text(
                  widget.label!,
                  style: labelStyle,
                ),
              ),
            if (widget.showRequiredIndicator)
              Padding(
                padding: EdgeInsets.only(
                  left: _dimensionX0_5 * fontScale,
                  top: _dimensionX1 * fontScale,
                ),
                child: _SeedRequiredIndicator(
                  color: colors.fgCritical,
                  size: 6 * fontScale,
                ),
              ),
            if (widget.indicator != null)
              Padding(
                padding: EdgeInsets.only(left: _dimensionX1 * fontScale),
                child: Text(
                  widget.indicator!,
                  maxLines: 1,
                  style: indicatorStyle,
                ),
              ),
          ],
        ),
      );
    }

    final bool showError = isInvalid && widget.errorMessage != null;
    final bool showDescription = widget.description != null;
    final bool showCounter =
        widget.maxLength != null && !widget.hideCharacterCount;
    Widget? footer;
    if (showError || showDescription || showCounter) {
      final TextStyle helperStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
      ).copyWith(
        color: showError ? colors.fgCritical : colors.fgNeutralSubtle,
      );
      Widget? leading;
      if (showError) {
        leading = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(
                top: 1.5,
                right: _dimensionX1_5,
              ),
              child: Icon(
                Icons.error,
                size: _dimensionX4,
                color: colors.fgCritical,
              ),
            ),
            Expanded(
              child: Text(
                widget.errorMessage!,
                style: helperStyle,
              ),
            ),
          ],
        );
      } else if (showDescription) {
        leading = Text(
          widget.description!,
          style: helperStyle,
        );
      }

      Widget? counter;
      if (showCounter) {
        final int current = _controller.text.characters.length;
        final int max = widget.maxLength!;
        final Color currentColor = isInvalid
            ? colors.fgCritical
            : (current == 0 ? colors.fgNeutralSubtle : colors.fgNeutral);
        final Color maxColor =
            isInvalid ? colors.fgCritical : colors.fgNeutralSubtle;
        final TextStyle counterStyle = SeedTypography.fromScale(
          4,
          weight: SeedTypography.regular,
        );
        counter = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '$current',
                style: counterStyle.copyWith(color: currentColor),
              ),
              TextSpan(
                text: '/$max',
                style: counterStyle.copyWith(color: maxColor),
              ),
            ],
          ),
          style: counterStyle,
        );
      }

      footer = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (leading != null) Expanded(child: leading),
            if (leading == null && counter != null) const Spacer(),
            if (leading != null && counter != null)
              const SizedBox(width: _dimensionX2),
            if (counter != null) counter,
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _dimensionX2,
      children: <Widget>[
        if (header != null) header,
        inputArea,
        if (footer != null) footer,
      ],
    );
  }

  Widget _buildSlotIcon(Widget icon, double size, Color color) {
    return IconTheme(
      data: IconThemeData(color: color, size: size),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: icon),
      ),
    );
  }
}

class _SeedTextFieldMetrics {
  const _SeedTextFieldMetrics({
    required this.minHeight,
    required this.multilineMinHeight,
    required this.paddingX,
    required this.singlelinePaddingY,
    required this.multilinePaddingY,
    required this.radius,
    required this.gap,
    required this.textStyle,
    required this.iconSize,
    required this.clearIconSize,
  });

  final double minHeight;
  final double multilineMinHeight;
  final double paddingX;
  final double singlelinePaddingY;
  final double multilinePaddingY;
  final double radius;
  final double gap;
  final TextStyle textStyle;
  final double iconSize;
  final double clearIconSize;

  static _SeedTextFieldMetrics resolve(
    SeedTextFieldVariant variant,
    SeedTextFieldSize size,
    SeedRadii radii,
  ) {
    switch (variant) {
      case SeedTextFieldVariant.outline:
        switch (size) {
          case SeedTextFieldSize.large:
            return _SeedTextFieldMetrics(
              minHeight: _dimensionX13,
              multilineMinHeight: _multilineMinHeightLarge,
              paddingX: _dimensionX4,
              singlelinePaddingY: 0,
              multilinePaddingY: _dimensionX3_5,
              radius: radii.r3,
              gap: _dimensionX2_5,
              textStyle: SeedTypography.fromScale(
                5,
                weight: SeedTypography.regular,
              ),
              iconSize: _dimensionX5,
              clearIconSize: _clearIconLarge,
            );
          case SeedTextFieldSize.medium:
            return _SeedTextFieldMetrics(
              minHeight: _dimensionX10,
              multilineMinHeight: _multilineMinHeightMedium,
              paddingX: _dimensionX3_5,
              singlelinePaddingY: 0,
              multilinePaddingY: _dimensionX3,
              radius: radii.r2,
              gap: _dimensionX2,
              textStyle: SeedTypography.fromScale(
                4,
                weight: SeedTypography.regular,
              ),
              iconSize: _dimensionX4,
              clearIconSize: _dimensionX4_5,
            );
        }
      case SeedTextFieldVariant.underline:
        switch (size) {
          case SeedTextFieldSize.large:
            return _SeedTextFieldMetrics(
              minHeight: _dimensionX10,
              multilineMinHeight: _multilineMinHeightLarge,
              paddingX: 0,
              singlelinePaddingY: _dimensionX2,
              multilinePaddingY: _dimensionX3_5,
              radius: SeedRadii.none,
              gap: _dimensionX2_5,
              textStyle: SeedTypography.fromScale(
                6,
                weight: SeedTypography.regular,
              ),
              iconSize: _dimensionX6,
              clearIconSize: _clearIconLarge,
            );
          case SeedTextFieldSize.medium:
            return _SeedTextFieldMetrics(
              minHeight: _underlineMediumMinHeight,
              multilineMinHeight: _multilineMinHeightMedium,
              paddingX: 0,
              singlelinePaddingY: _dimensionX1_5,
              multilinePaddingY: _dimensionX3,
              radius: SeedRadii.none,
              gap: _dimensionX2,
              textStyle: SeedTypography.fromScale(
                5,
                weight: SeedTypography.regular,
              ),
              iconSize: _dimensionX5,
              clearIconSize: _dimensionX4_5,
            );
        }
    }
  }
}

class _SeedRequiredIndicator extends StatelessWidget {
  const _SeedRequiredIndicator({required this.color, this.size = 6});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SeedRequiredIndicatorPainter(color: color),
    );
  }
}

class _SeedRequiredIndicatorPainter extends CustomPainter {
  const _SeedRequiredIndicatorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Path path = Path()
      ..moveTo(3.75002, 1.55859)
      ..lineTo(4.41318, 1.09468)
      ..cubicTo(4.75243, 0.857361, 5.21982, 0.939865, 5.45732, 1.27899)
      ..cubicTo(5.69499, 1.61836, 5.61243, 2.08615, 5.27295, 2.32366)
      ..lineTo(4.30763, 2.99902)
      ..lineTo(5.27372, 3.67612)
      ..cubicTo(5.61285, 3.91381, 5.69517, 4.38137, 5.45761, 4.72059)
      ..cubicTo(5.21999, 5.0599, 4.7523, 5.14233, 4.41299, 4.90471)
      ..lineTo(3.75002, 4.44043)
      ..lineTo(3.75002, 5.25)
      ..cubicTo(3.75002, 5.66421, 3.41423, 6, 3.00002, 6)
      ..cubicTo(2.5858, 6, 2.25002, 5.66421, 2.25002, 5.25)
      ..lineTo(2.25002, 4.44043)
      ..lineTo(1.58704, 4.90471)
      ..cubicTo(1.24773, 5.14233, 0.780041, 5.0599, 0.542418, 4.72059)
      ..cubicTo(0.304856, 4.38137, 0.387176, 3.91381, 0.726309, 3.67612)
      ..lineTo(1.6924, 2.99902)
      ..lineTo(0.727079, 2.32366)
      ..cubicTo(0.387603, 2.08615, 0.305043, 1.61836, 0.542707, 1.27899)
      ..cubicTo(0.780206, 0.939865, 1.2476, 0.857361, 1.58685, 1.09468)
      ..lineTo(2.25002, 1.55859)
      ..lineTo(2.25002, 0.75)
      ..cubicTo(2.25002, 0.335786, 2.5858, 0, 3.00002, 0)
      ..cubicTo(3.41423, 0, 3.75002, 0.335786, 3.75002, 0.75)
      ..close();
    canvas.save();
    canvas.scale(size.width / 6, size.height / 6);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeedRequiredIndicatorPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
