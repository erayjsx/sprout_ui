import 'dart:ui' show FontFeature, SemanticsValidationResult;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedQuantityPickerSize { small, medium, large }

enum SeedQuantityPickerLayout { hug, fill }

const double _dimensionX2 = 8;
const double _dimensionX4 = 16;
const double _dimensionX9 = 36;
const double _dimensionX10 = 40;
const double _dimensionX13 = 52;
const double _fontSizeT5 = 16;
const double _lineHeightT5 = 22;
const double _fontSizeT6 = 18;
const double _lineHeightT6 = 24;
const double _iconSizeSmall = 16;
const double _iconSizeMedium = 18;
const double _iconSizeLarge = 22;
const double _progressThickness = 2;
const double _borderWidth = 1;
const double _invalidBorderWidth = 2;
const double _dividerWidth = 1;
const double _dividerHeight = _dimensionX4;

class SeedQuantityPicker extends StatefulWidget {
  const SeedQuantityPicker({
    super.key,
    required this.min,
    required this.max,
    this.value,
    this.defaultValue,
    this.step = 1,
    this.onValueChange,
    this.disabled = false,
    this.invalid = false,
    this.readOnly = false,
    this.loading = false,
    this.decrementLoading = false,
    this.incrementLoading = false,
    this.removable = false,
    this.onRemove,
    this.size = SeedQuantityPickerSize.medium,
    this.layout = SeedQuantityPickerLayout.hug,
    this.getValueText,
    this.semanticLabel,
    this.decrementSemanticLabel = '수량 줄이기',
    this.incrementSemanticLabel = '수량 늘리기',
    this.removeSemanticLabel = '상품 삭제',
    this.decrementIcon,
    this.incrementIcon,
    this.removeIcon,
    this.loadingIndicator,
    this.decrementFocusNode,
    this.incrementFocusNode,
  })  : assert(
          min <= max,
          'SeedQuantityPicker min must be less than or equal to max.',
        ),
        assert(
          step > 0,
          'SeedQuantityPicker step must be greater than 0.',
        ),
        assert(
          value == null || (value >= min && value <= max),
          'SeedQuantityPicker value must be between min and max.',
        ),
        assert(
          defaultValue == null || (defaultValue >= min && defaultValue <= max),
          'SeedQuantityPicker defaultValue must be between min and max.',
        );

  final int min;
  final int max;
  final int? value;
  final int? defaultValue;
  final int step;
  final ValueChanged<int>? onValueChange;
  final bool disabled;
  final bool invalid;
  final bool readOnly;
  final bool loading;
  final bool decrementLoading;
  final bool incrementLoading;
  final bool removable;
  final VoidCallback? onRemove;
  final SeedQuantityPickerSize size;
  final SeedQuantityPickerLayout layout;
  final String Function(String valueText, int value)? getValueText;
  final String? semanticLabel;
  final String decrementSemanticLabel;
  final String incrementSemanticLabel;
  final String removeSemanticLabel;
  final Widget? decrementIcon;
  final Widget? incrementIcon;
  final Widget? removeIcon;
  final Widget? loadingIndicator;
  final FocusNode? decrementFocusNode;
  final FocusNode? incrementFocusNode;

  @override
  State<SeedQuantityPicker> createState() => _SeedQuantityPickerState();
}

class _SeedQuantityPickerState extends State<SeedQuantityPicker> {
  late int _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue ?? widget.min;
  }

  @override
  void didUpdateWidget(covariant SeedQuantityPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != null) {
      _uncontrolledValue = widget.value!;
    }
    if (_uncontrolledValue < widget.min) {
      _uncontrolledValue = widget.min;
    } else if (_uncontrolledValue > widget.max) {
      _uncontrolledValue = widget.max;
    }
  }

  int get _value => widget.value ?? _uncontrolledValue;

  bool get _isAtMin => _value == widget.min;

  bool get _isAtMax => _value == widget.max;

  bool get _isRemoveButton => widget.removable && _isAtMin;

  bool get _decrementLoading => widget.loading || widget.decrementLoading;

  bool get _incrementLoading => widget.loading || widget.incrementLoading;

  bool get _decrementNativeDisabled =>
      widget.disabled || (!_isRemoveButton && _isAtMin);

  bool get _incrementNativeDisabled => widget.disabled || _isAtMax;

  bool get _decrementBlocked =>
      _decrementNativeDisabled || widget.readOnly || _decrementLoading;

  bool get _incrementBlocked =>
      _incrementNativeDisabled || widget.readOnly || _incrementLoading;

  void _setValue(int next) {
    if (next == _value) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _uncontrolledValue = next;
      });
    }
    widget.onValueChange?.call(next);
  }

  void _increment() {
    if (_incrementBlocked) {
      return;
    }
    final int next = (_value + widget.step).clamp(widget.min, widget.max);
    _setValue(next);
  }

  void _decrement() {
    if (_decrementBlocked) {
      return;
    }
    if (_isRemoveButton) {
      widget.onRemove?.call();
      return;
    }
    final int next = (_value - widget.step).clamp(widget.min, widget.max);
    _setValue(next);
  }

  String _displayValueText(int value) {
    final String raw = value.toString();
    return widget.getValueText?.call(raw, value) ?? raw;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool disabled = widget.disabled;
    final _SeedQuantityPickerMetrics metrics =
        _SeedQuantityPickerMetrics.of(widget.size, radii);
    final int value = _value;
    final String valueText = _displayValueText(value);
    final String placeholderRaw =
        widget.max.toString().replaceAll(RegExp(r'\d'), '0');
    final String placeholderText = widget.getValueText == null
        ? placeholderRaw
        : widget.getValueText!(placeholderRaw, widget.max);
    final TextStyle valueStyle = typography.body.copyWith(
      fontSize: metrics.fontSize,
      height: metrics.lineHeight / metrics.fontSize,
      fontWeight: SeedTypography.medium,
      color: disabled ? colors.fgDisabled : colors.fgNeutral,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    Widget valueDisplay = Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.paddingX),
      child: SizedBox(
        height: metrics.lineHeight,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ExcludeSemantics(
              child: Opacity(
                opacity: 0,
                child: Text(
                  placeholderText,
                  key: const ValueKey<String>(
                    'seed_quantity_picker_value_placeholder',
                  ),
                  style: valueStyle,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Semantics(
              container: true,
              liveRegion: true,
              label: valueText,
              child: ExcludeSemantics(
                child: Text(
                  valueText,
                  key: const ValueKey<String>(
                    'seed_quantity_picker_value_text',
                  ),
                  style: valueStyle,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final bool fill = widget.layout == SeedQuantityPickerLayout.fill;
    if (fill) {
      valueDisplay = Expanded(child: valueDisplay);
    }

    final bool decrementIconDisabled =
        _decrementNativeDisabled || widget.readOnly;
    final bool incrementIconDisabled =
        _incrementNativeDisabled || widget.readOnly;
    final Color decrementIconColor =
        decrementIconDisabled ? colors.fgDisabled : colors.fgNeutral;
    final Color incrementIconColor =
        incrementIconDisabled ? colors.fgDisabled : colors.fgNeutral;

    final Widget decrementIconContent;
    if (_decrementLoading) {
      decrementIconContent = _buildLoadingIndicator(
        colors,
        metrics.iconSize,
        widget.loadingIndicator,
      );
    } else if (_isRemoveButton) {
      decrementIconContent = widget.removeIcon ??
          widget.decrementIcon ??
          const Icon(Icons.delete_outline);
    } else {
      decrementIconContent = widget.decrementIcon ?? const Icon(Icons.remove);
    }

    final Widget incrementIconContent = _incrementLoading
        ? _buildLoadingIndicator(
            colors,
            metrics.iconSize,
            widget.loadingIndicator,
          )
        : (widget.incrementIcon ?? const Icon(Icons.add));

    final Widget decrementButton = _SeedQuantityPickerButton(
      key: const ValueKey<String>('seed_quantity_picker_decrement'),
      enabled: !_decrementBlocked,
      onTap: _decrement,
      semanticLabel: _isRemoveButton
          ? widget.removeSemanticLabel
          : widget.decrementSemanticLabel,
      focusNode: widget.decrementFocusNode,
      size: metrics.size,
      radius: metrics.radius,
      iconSize: metrics.iconSize,
      iconColor: decrementIconColor,
      backgroundColor: _decrementLoading
          ? colors.bgTransparentPressed
          : colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      icon: decrementIconContent,
    );

    final Widget incrementButton = _SeedQuantityPickerButton(
      key: const ValueKey<String>('seed_quantity_picker_increment'),
      enabled: !_incrementBlocked,
      onTap: _increment,
      semanticLabel: widget.incrementSemanticLabel,
      focusNode: widget.incrementFocusNode,
      size: metrics.size,
      radius: metrics.radius,
      iconSize: metrics.iconSize,
      iconColor: incrementIconColor,
      backgroundColor: _incrementLoading
          ? colors.bgTransparentPressed
          : colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      icon: incrementIconContent,
    );

    final Widget dividerA = Container(
      key: const ValueKey<String>('seed_quantity_picker_divider_0'),
      width: _dividerWidth,
      height: _dividerHeight,
      color: colors.strokeNeutralSubtle,
    );
    final Widget dividerB = Container(
      key: const ValueKey<String>('seed_quantity_picker_divider_1'),
      width: _dividerWidth,
      height: _dividerHeight,
      color: colors.strokeNeutralSubtle,
    );

    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final List<Widget> children = isRtl
        ? <Widget>[
            incrementButton,
            dividerA,
            valueDisplay,
            dividerB,
            decrementButton,
          ]
        : <Widget>[
            decrementButton,
            dividerA,
            valueDisplay,
            dividerB,
            incrementButton,
          ];

    final BorderRadius borderRadius = BorderRadius.circular(metrics.radius);
    final Widget container = Container(
      key: const ValueKey<String>('seed_quantity_picker_root'),
      height: metrics.height,
      decoration: BoxDecoration(
        color: colors.bgLayerDefault,
        borderRadius: borderRadius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(
          color: widget.invalid
              ? colors.strokeCriticalSolid
              : colors.strokeNeutralWeak,
          width: widget.invalid ? _invalidBorderWidth : _borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );

    final Widget sizedContainer = fill
        ? container
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: container,
          );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: !disabled,
      label: widget.semanticLabel,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: sizedContainer,
    );
  }

  Widget _buildLoadingIndicator(
    SeedColors colors,
    double size,
    Widget? custom,
  ) {
    if (custom != null) {
      return custom;
    }
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: _progressThickness,
        backgroundColor: colors.palette.gray500,
        valueColor: AlwaysStoppedAnimation<Color>(colors.fgNeutral),
      ),
    );
  }
}

class _SeedQuantityPickerButton extends StatelessWidget {
  const _SeedQuantityPickerButton({
    super.key,
    required this.enabled,
    required this.onTap,
    required this.semanticLabel,
    required this.focusNode,
    required this.size,
    required this.radius,
    required this.iconSize,
    required this.iconColor,
    required this.backgroundColor,
    required this.pressedBackgroundColor,
    required this.icon,
  });

  final bool enabled;
  final VoidCallback onTap;
  final String semanticLabel;
  final FocusNode? focusNode;
  final double size;
  final double radius;
  final double iconSize;
  final Color iconColor;
  final Color backgroundColor;
  final Color pressedBackgroundColor;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return SeedPressSurface(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      scaleOnPress: true,
      backgroundColor: backgroundColor,
      pressedBackgroundColor: pressedBackgroundColor,
      borderRadius: BorderRadius.circular(radius),
      padding: EdgeInsets.zero,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: iconSize,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    color: iconColor,
                    size: iconSize,
                  ),
                  child: icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedQuantityPickerMetrics {
  const _SeedQuantityPickerMetrics({
    required this.height,
    required this.radius,
    required this.paddingX,
    required this.fontSize,
    required this.lineHeight,
    required this.size,
    required this.iconSize,
  });

  final double height;
  final double radius;
  final double paddingX;
  final double fontSize;
  final double lineHeight;
  final double size;
  final double iconSize;

  static _SeedQuantityPickerMetrics of(
    SeedQuantityPickerSize size,
    SeedRadii radii,
  ) {
    switch (size) {
      case SeedQuantityPickerSize.small:
        return _SeedQuantityPickerMetrics(
          height: _dimensionX9,
          radius: radii.r2,
          paddingX: _dimensionX2,
          fontSize: _fontSizeT5,
          lineHeight: _lineHeightT5,
          size: _dimensionX9,
          iconSize: _iconSizeSmall,
        );
      case SeedQuantityPickerSize.medium:
        return _SeedQuantityPickerMetrics(
          height: _dimensionX10,
          radius: radii.r2,
          paddingX: _dimensionX2,
          fontSize: _fontSizeT5,
          lineHeight: _lineHeightT5,
          size: _dimensionX10,
          iconSize: _iconSizeMedium,
        );
      case SeedQuantityPickerSize.large:
        return _SeedQuantityPickerMetrics(
          height: _dimensionX13,
          radius: radii.r3,
          paddingX: _dimensionX2,
          fontSize: _fontSizeT6,
          lineHeight: _lineHeightT6,
          size: _dimensionX13,
          iconSize: _iconSizeLarge,
        );
    }
  }
}
