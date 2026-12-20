import 'dart:ui' show SemanticsValidationResult;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_typography.dart';

const double _dimensionX0_5 = 2;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _requiredIndicatorSize = 6;
const double _helperIconSize = 16;

class SeedField extends StatelessWidget {
  const SeedField({
    super.key,
    this.label,
    this.labelWeight = SeedTypography.medium,
    this.indicator,
    this.showRequiredIndicator = false,
    this.required = false,
    this.headerSuffix,
    this.description,
    this.descriptionIcon,
    this.errorMessage,
    this.characterCount = 0,
    this.maxCharacterCount,
    this.invalid = false,
    this.disabled = false,
    this.readOnly = false,
    this.child,
    this.semanticLabel,
    this.labelSemanticLabel,
  }) : assert(
          maxCharacterCount == null || maxCharacterCount >= 0,
          'maxCharacterCount must be zero or greater.',
        );

  final String? label;
  final FontWeight labelWeight;
  final String? indicator;
  final bool showRequiredIndicator;
  final bool required;
  final Widget? headerSuffix;
  final String? description;
  final Widget? descriptionIcon;
  final String? errorMessage;
  final int characterCount;
  final int? maxCharacterCount;
  final bool invalid;
  final bool disabled;
  final bool readOnly;
  final Widget? child;
  final String? semanticLabel;
  final String? labelSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool hasLabelContent = label != null ||
        indicator != null ||
        showRequiredIndicator ||
        headerSuffix != null;
    Widget? header;
    if (hasLabelContent) {
      final bool hasLeading =
          label != null || indicator != null || showRequiredIndicator;
      header = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (hasLeading)
              Expanded(
                child: SeedFieldLabel(
                  label: label,
                  labelWeight: labelWeight,
                  indicator: indicator,
                  showRequiredIndicator: showRequiredIndicator,
                  required: required,
                  semanticLabel: labelSemanticLabel,
                ),
              )
            else
              const Spacer(),
            if (headerSuffix != null) ...<Widget>[
              if (hasLeading) const SizedBox(width: _dimensionX2_5),
              headerSuffix!,
            ],
          ],
        ),
      );
    }

    final bool showError = invalid && errorMessage != null;
    final bool showDescription = !showError && description != null;
    final bool showCounter = maxCharacterCount != null;
    Widget? footer;
    if (showError || showDescription || showCounter) {
      final TextStyle helperStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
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
                size: _helperIconSize,
                color: colors.fgCritical,
              ),
            ),
            Expanded(
              child: Text(
                errorMessage!,
                style: helperStyle.copyWith(color: colors.fgCritical),
              ),
            ),
          ],
        );
      } else if (showDescription) {
        leading = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (descriptionIcon != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: 1.5,
                  right: _dimensionX1_5,
                ),
                child: SizedBox(
                  width: _helperIconSize,
                  height: _helperIconSize,
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(
                        color: colors.fgNeutralSubtle,
                        size: _helperIconSize,
                      ),
                      child: descriptionIcon!,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Text(
                description!,
                style: helperStyle.copyWith(color: colors.fgNeutralSubtle),
              ),
            ),
          ],
        );
      }

      Widget? counter;
      if (showCounter) {
        final Color currentColor = invalid
            ? colors.fgCritical
            : characterCount == 0
                ? colors.fgNeutralSubtle
                : colors.fgNeutral;
        final Color maxColor =
            invalid ? colors.fgCritical : colors.fgNeutralSubtle;
        counter = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '$characterCount',
                style: helperStyle.copyWith(color: currentColor),
              ),
              TextSpan(
                text: '/${maxCharacterCount!}',
                style: helperStyle.copyWith(color: maxColor),
              ),
            ],
          ),
          style: helperStyle,
        );
      }

      Widget footerContent = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (leading != null) Expanded(child: leading) else const Spacer(),
          if (leading != null && counter != null)
            const SizedBox(width: _dimensionX2),
          if (counter != null) counter,
        ],
      );
      if (showError) {
        footerContent = Semantics(
          liveRegion: true,
          child: footerContent,
        );
      }
      footer = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: footerContent,
      );
    }

    Widget root = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _dimensionX2,
      children: <Widget>[
        if (header != null) header,
        if (child != null) child!,
        if (footer != null) footer,
      ],
    );
    root = Semantics(
      container: true,
      enabled: !disabled,
      readOnly: readOnly,
      isRequired: required ? true : null,
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      label: semanticLabel,
      child: root,
    );
    return root;
  }
}

class SeedFieldLabel extends StatelessWidget {
  const SeedFieldLabel({
    super.key,
    this.label,
    this.child,
    this.labelWeight = SeedTypography.medium,
    this.showRequiredIndicator = false,
    this.indicator,
    this.required = false,
    this.semanticLabel,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null ||
              child != null ||
              indicator != null ||
              showRequiredIndicator,
          'SeedFieldLabel requires a label, child, indicator, or required indicator.',
        );

  final String? label;
  final Widget? child;
  final FontWeight labelWeight;
  final bool showRequiredIndicator;
  final String? indicator;
  final bool required;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final TextStyle labelStyle = SeedTypography.fromScale(
      5,
      weight: labelWeight,
    ).copyWith(color: colors.fgNeutral);
    final TextStyle indicatorStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.regular,
    ).copyWith(
      color: colors.fgNeutralSubtle,
      height: 22 / 14,
    );

    Widget labelWidget;
    if (label != null) {
      labelWidget = Text(
        label!,
        style: labelStyle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    } else if (child != null) {
      labelWidget = DefaultTextStyle(
        style: labelStyle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        child: child!,
      );
    } else {
      labelWidget = const SizedBox.shrink();
    }

    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null || child != null) Flexible(child: labelWidget),
        if (showRequiredIndicator)
          Padding(
            padding: const EdgeInsets.only(
              left: _dimensionX0_5,
              top: 4,
            ),
            child: _SeedFieldRequiredIndicator(
              color: colors.fgCritical,
            ),
          ),
        if (indicator != null)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              indicator!,
              maxLines: 1,
              softWrap: false,
              style: indicatorStyle,
            ),
          ),
      ],
    );

    if (semanticLabel != null) {
      return Semantics(label: semanticLabel, child: row);
    }
    return row;
  }
}

class _SeedFieldRequiredIndicator extends StatelessWidget {
  const _SeedFieldRequiredIndicator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(_requiredIndicatorSize),
      painter: _SeedFieldRequiredIndicatorPainter(color: color),
    );
  }
}

class _SeedFieldRequiredIndicatorPainter extends CustomPainter {
  const _SeedFieldRequiredIndicatorPainter({required this.color});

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
  bool shouldRepaint(covariant _SeedFieldRequiredIndicatorPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
