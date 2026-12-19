import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_button.dart';
import 'seed_press_surface.dart';
import 'seed_progress_circle.dart';

enum SeedAttachmentInputVariant { file, image }

enum SeedAttachmentInputStatus { pending, uploading, success, error }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _dimensionX4 = 16;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _dimensionX12 = 48;
const double _strokeWidth = 1;
const double _triggerSize = 80;
const double _dropzoneHeight = 120;
const double _itemHeight = 80;
const double _fileItemWidth = 160;
const double _imageItemWidth = 80;
const double _removeButtonSize = _dimensionX5;
const double _removeButtonIconSize = _dimensionX2_5;
const double _removeButtonOffset = _dimensionX1;
const double _removeMaskSize = _dimensionX6;
const double _removeMaskOffset = _dimensionX1_5;
const double _actionIconSize = _dimensionX6;
const double _thumbnailSize = _dimensionX12;
const double _thumbnailIconSize = _dimensionX6;
const double _badgeHeight = _dimensionX6;
const double _badgePaddingX = _dimensionX1;
const double _badgeBlur = 2;
const double _durationPaddingX = _dimensionX1_5;
const double _durationPaddingY = _dimensionX0_5;
const double _durationOffset = _dimensionX1_5;
const double _itemMutedOpacity = 0.5;
const double _dashLength = 4;
const double _gapLength = 4;
const String _defaultTriggerLabel = '\uD30C\uC77C \uC120\uD0DD';
const String _defaultDropzoneLabel =
    '\uB610\uB294 \uC5EC\uAE30\uB85C \uB4DC\uB798\uADF8\uD574\uC11C \uC5C5\uB85C\uB4DC';
const String _defaultDropzoneActionLabel = '\uD30C\uC77C \uC120\uD0DD';
const String _defaultRemoveLabel = '\uD30C\uC77C \uC81C\uAC70';
const String _defaultRetryLabel = '\uC7AC\uC2DC\uB3C4';
const String _durationLabelPrefix = '\uC7AC\uC0DD\uC2DC\uAC04';

class _SeedAttachmentInputScope extends InheritedWidget {
  const _SeedAttachmentInputScope({
    required super.child,
    required this.variant,
    required this.enabled,
    required this.readOnly,
    required this.loading,
    required this.count,
    required this.maxCount,
    required this.maxReached,
  });

  final SeedAttachmentInputVariant variant;
  final bool enabled;
  final bool readOnly;
  final bool loading;
  final int count;
  final int maxCount;
  final bool maxReached;

  static _SeedAttachmentInputScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedAttachmentInputScope>();
  }

  @override
  bool updateShouldNotify(_SeedAttachmentInputScope oldWidget) {
    return oldWidget.variant != variant ||
        oldWidget.enabled != enabled ||
        oldWidget.readOnly != readOnly ||
        oldWidget.loading != loading ||
        oldWidget.count != count ||
        oldWidget.maxCount != maxCount ||
        oldWidget.maxReached != maxReached;
  }
}

class SeedAttachmentInput extends StatelessWidget {
  const SeedAttachmentInput({
    super.key,
    this.children = const <Widget>[],
    this.trigger,
    this.dropzone,
    this.onAdd,
    this.count,
    this.maxCount = 1,
    this.showCount = true,
    this.showTrigger = true,
    this.variant = SeedAttachmentInputVariant.file,
    this.enabled = true,
    this.readOnly = false,
    this.loading = false,
    this.triggerIcon,
    this.triggerImageIcon,
    this.triggerSemanticLabel = _defaultTriggerLabel,
    this.scrollController,
    this.padding,
    this.semanticLabel,
  })  : assert(maxCount >= 0, 'maxCount must not be negative.'),
        assert(count == null || count >= 0, 'count must not be negative.');

  final List<Widget> children;
  final Widget? trigger;
  final Widget? dropzone;
  final VoidCallback? onAdd;
  final int? count;
  final int maxCount;
  final bool showCount;
  final bool showTrigger;
  final SeedAttachmentInputVariant variant;
  final bool enabled;
  final bool readOnly;
  final bool loading;
  final Widget? triggerIcon;
  final Widget? triggerImageIcon;
  final String triggerSemanticLabel;
  final ScrollController? scrollController;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final int resolvedCount = count ?? children.length;
    final bool maxReached = resolvedCount >= maxCount;
    final bool baseEnabled = enabled && !readOnly;
    final bool canAdd = baseEnabled && !loading && !maxReached;
    final Widget? dropzoneWidget = dropzone;
    final Widget? resolvedTrigger = trigger ??
        (showTrigger && dropzoneWidget == null
            ? SeedAttachmentInputTrigger(
                onPressed: canAdd ? onAdd : null,
                count: resolvedCount,
                maxCount: maxCount,
                showCount: showCount,
                variant: variant,
                icon: triggerIcon,
                imageIcon: triggerImageIcon,
                enabled: baseEnabled && !maxReached,
                loading: loading,
                semanticLabel: triggerSemanticLabel,
              )
            : null);
    final bool hasItemsRow = resolvedTrigger != null || children.isNotEmpty;

    Widget? itemsRow;
    if (hasItemsRow) {
      itemsRow = Transform.translate(
        offset: const Offset(0, -_dimensionX1),
        child: Padding(
          padding: const EdgeInsets.only(top: _dimensionX1),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.only(right: _removeButtonOffset),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: _dimensionX2,
                children: <Widget>[
                  if (resolvedTrigger != null) resolvedTrigger,
                  ...children,
                ],
              ),
            ),
          ),
        ),
      );
    }

    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _dimensionX2,
      children: <Widget>[
        if (dropzoneWidget != null) dropzoneWidget,
        if (itemsRow != null) itemsRow,
      ],
    );
    final Widget padded =
        padding == null ? column : Padding(padding: padding!, child: column);
    final Widget scoped = _SeedAttachmentInputScope(
      variant: variant,
      enabled: enabled,
      readOnly: readOnly,
      loading: loading,
      count: resolvedCount,
      maxCount: maxCount,
      maxReached: maxReached,
      child: padded,
    );
    if (semanticLabel == null) {
      return scoped;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: scoped,
    );
  }
}

class SeedAttachmentInputTrigger extends StatelessWidget {
  const SeedAttachmentInputTrigger({
    super.key,
    this.onPressed,
    this.count,
    this.maxCount,
    this.showCount = true,
    this.variant,
    this.icon,
    this.imageIcon,
    this.enabled = true,
    this.loading = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(count == null || count >= 0, 'count must not be negative.'),
        assert(maxCount == null || maxCount >= 0,
            'maxCount must not be negative.');

  final VoidCallback? onPressed;
  final int? count;
  final int? maxCount;
  final bool showCount;
  final SeedAttachmentInputVariant? variant;
  final Widget? icon;
  final Widget? imageIcon;
  final bool enabled;
  final bool loading;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final _SeedAttachmentInputScope? scope =
        _SeedAttachmentInputScope.maybeOf(context);
    final SeedAttachmentInputVariant resolvedVariant =
        variant ?? scope?.variant ?? SeedAttachmentInputVariant.file;
    final int resolvedCount = count ?? scope?.count ?? 0;
    final int resolvedMaxCount = maxCount ?? scope?.maxCount ?? 1;
    final bool scopeEnabled =
        (scope?.enabled ?? true) && !(scope?.readOnly ?? false);
    final bool maxReached = resolvedCount >= resolvedMaxCount;
    final bool disabled = !enabled || !scopeEnabled || maxReached;
    final bool loadingNow = loading || (scope?.loading ?? false);
    final bool interactive = !disabled && !loadingNow;
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Color iconColor =
        disabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final TextStyle countStyle = SeedTypography.fromScale(
      2,
      weight: SeedTypography.regular,
    );
    final Color countColor = disabled
        ? colors.fgDisabled
        : (resolvedCount == 0 ? colors.fgNeutralSubtle : colors.fgNeutral);
    final Color maxColor =
        disabled ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Widget defaultIcon =
        resolvedVariant == SeedAttachmentInputVariant.image
            ? const Icon(Icons.camera_alt)
            : const Icon(Icons.attach_file);
    final Widget iconWidget =
        resolvedVariant == SeedAttachmentInputVariant.image
            ? (imageIcon ?? icon ?? defaultIcon)
            : (icon ?? defaultIcon);

    final Widget iconSlot = loadingNow
        ? const SizedBox(
            width: _dimensionX6,
            height: _dimensionX6,
            child: Center(
              child: SeedProgressCircle(
                size: SeedProgressCircleSize.size24,
                tone: SeedProgressCircleTone.neutral,
              ),
            ),
          )
        : SizedBox(
            width: _dimensionX6,
            height: _dimensionX6,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  color: iconColor,
                  size: _dimensionX6,
                ),
                child: iconWidget,
              ),
            ),
          );

    final Widget countRow = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          '$resolvedCount',
          style: countStyle.copyWith(color: countColor),
        ),
        Text(
          '/$resolvedMaxCount',
          style: countStyle.copyWith(color: maxColor),
        ),
      ],
    );

    return SeedPressSurface(
      onTap: interactive ? onPressed : null,
      enabled: interactive,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: BorderRadius.circular(radii.r3),
      border: Border.all(
        color: colors.strokeNeutralWeak,
        width: _strokeWidth,
      ),
      padding: EdgeInsets.zero,
      minWidth: _triggerSize,
      minHeight: _triggerSize,
      semanticLabel: semanticLabel ?? _defaultTriggerLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled || loadingNow ? SystemMouseCursors.forbidden : null,
      child: SizedBox(
        width: _triggerSize,
        height: _triggerSize,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: _dimensionX1,
          children: <Widget>[
            iconSlot,
            if (showCount) countRow,
          ],
        ),
      ),
    );
  }
}

class SeedAttachmentInputDropzone extends StatelessWidget {
  const SeedAttachmentInputDropzone({
    super.key,
    this.label = _defaultDropzoneLabel,
    this.actionLabel = _defaultDropzoneActionLabel,
    this.action,
    this.actionIcon,
    this.child,
    this.onTap,
    this.draggingOver = false,
    this.enabled = true,
    this.height = _dropzoneHeight,
    this.semanticLabel,
  }) : assert(height > 0, 'height must be greater than zero.');

  final String? label;
  final String? actionLabel;
  final Widget? action;
  final Widget? actionIcon;
  final Widget? child;
  final VoidCallback? onTap;
  final bool draggingOver;
  final bool enabled;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final _SeedAttachmentInputScope? scope =
        _SeedAttachmentInputScope.maybeOf(context);
    final bool resolvedEnabled = enabled &&
        (scope?.enabled ?? true) &&
        !(scope?.readOnly ?? false) &&
        !(scope?.loading ?? false) &&
        !(scope?.maxReached ?? false);
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color borderColor =
        draggingOver ? colors.strokeNeutralSolid : colors.palette.gray500;
    final Color labelColor =
        resolvedEnabled ? colors.fgNeutralSubtle : colors.fgDisabled;
    final TextStyle labelStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.medium,
    ).copyWith(color: labelColor, height: 1);

    Widget? resolvedAction = action;
    if (resolvedAction == null && actionLabel != null) {
      resolvedAction = SeedButton(
        label: actionLabel!,
        variant: SeedButtonVariant.neutralWeak,
        size: SeedButtonSize.small,
        prefixIcon: actionIcon ?? const Icon(Icons.file_upload_outlined),
        enabled: resolvedEnabled,
        onPressed: resolvedEnabled ? onTap : null,
      );
    }

    Widget content;
    if (child != null) {
      content = child!;
    } else {
      final bool hasAction = resolvedAction != null;
      final bool hasLabel = label != null;
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: _dimensionX2,
        children: <Widget>[
          if (hasAction) resolvedAction,
          if (hasLabel)
            Text(
              label!,
              textAlign: TextAlign.center,
              style: labelStyle,
            ),
        ],
      );
    }

    final Widget root = MouseRegion(
      cursor:
          resolvedEnabled ? MouseCursor.defer : SystemMouseCursors.forbidden,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: borderColor),
          duration: reduceMotion ? Duration.zero : SeedMotion.d4,
          curve: SeedMotion.easing,
          builder: (
            BuildContext context,
            Color? color,
            Widget? animatedChild,
          ) {
            return CustomPaint(
              foregroundPainter: _SeedAttachmentDropzoneBorderPainter(
                color: color ?? borderColor,
                radius: radii.r3,
                dashed: !draggingOver,
              ),
              child: animatedChild,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _dimensionX4),
            child: Center(child: content),
          ),
        ),
      ),
    );
    if (semanticLabel == null) {
      return root;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: root,
    );
  }
}

class SeedAttachmentInputItem extends StatelessWidget {
  const SeedAttachmentInputItem({
    super.key,
    this.variant,
    this.status = SeedAttachmentInputStatus.success,
    this.name,
    this.nameWidget,
    this.meta,
    this.metaWidget,
    this.thumbnail,
    this.thumbnailIcon,
    this.image,
    this.imageProvider,
    this.imageSemanticLabel,
    this.imageFit = BoxFit.cover,
    this.badge,
    this.durationSeconds,
    this.durationSemanticLabel,
    this.progress,
    this.statusOverlay,
    this.loading = false,
    this.enabled = true,
    this.readOnly = false,
    this.dragging = false,
    this.onRemove,
    this.removeSemanticLabel = _defaultRemoveLabel,
    this.removeIcon,
    this.removeButton,
    this.showRemoveButton = true,
    this.onRetry,
    this.retryLabel = _defaultRetryLabel,
    this.retrySemanticLabel,
    this.retryIcon,
    this.semanticLabel,
  })  : assert(
          name == null || nameWidget == null,
          'Provide either name or nameWidget, not both.',
        ),
        assert(
          meta == null || metaWidget == null,
          'Provide either meta or metaWidget, not both.',
        ),
        assert(
          image == null || imageProvider == null,
          'Provide either image or imageProvider, not both.',
        );

  final SeedAttachmentInputVariant? variant;
  final SeedAttachmentInputStatus status;
  final String? name;
  final Widget? nameWidget;
  final String? meta;
  final Widget? metaWidget;
  final Widget? thumbnail;
  final Widget? thumbnailIcon;
  final Widget? image;
  final ImageProvider? imageProvider;
  final String? imageSemanticLabel;
  final BoxFit imageFit;
  final String? badge;
  final int? durationSeconds;
  final String? durationSemanticLabel;
  final double? progress;
  final Widget? statusOverlay;
  final bool loading;
  final bool enabled;
  final bool readOnly;
  final bool dragging;
  final VoidCallback? onRemove;
  final String removeSemanticLabel;
  final Widget? removeIcon;
  final Widget? removeButton;
  final bool showRemoveButton;
  final VoidCallback? onRetry;
  final String retryLabel;
  final String? retrySemanticLabel;
  final Widget? retryIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final _SeedAttachmentInputScope? scope =
        _SeedAttachmentInputScope.maybeOf(context);
    final bool resolvedEnabled = enabled && (scope?.enabled ?? true);
    final bool resolvedReadOnly = readOnly || (scope?.readOnly ?? false);
    final SeedAttachmentInputVariant resolvedVariant =
        variant ?? scope?.variant ?? SeedAttachmentInputVariant.file;
    final bool isImage = resolvedVariant == SeedAttachmentInputVariant.image;
    final bool uploading =
        loading || status == SeedAttachmentInputStatus.uploading;
    final bool error = status == SeedAttachmentInputStatus.error && !uploading;
    final bool overlayActive = uploading || error || statusOverlay != null;
    final bool muted = !resolvedEnabled || resolvedReadOnly || dragging;
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double radius = radii.r3;
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double itemWidth = isImage ? _imageItemWidth : _fileItemWidth;
    final bool showRemove = showRemoveButton && !dragging;
    final bool canRemove =
        resolvedEnabled && !resolvedReadOnly && onRemove != null;
    final bool canRetry = resolvedEnabled && !resolvedReadOnly;
    final Color contentColor = muted ? colors.fgDisabled : colors.fgNeutral;
    final Color metaColor = muted ? colors.fgDisabled : colors.fgNeutralSubtle;
    final Color thumbnailIconColor =
        muted ? colors.fgDisabled : colors.fgNeutralSubtle;

    Widget buildThumbnail() {
      if (thumbnail != null) {
        return SizedBox(
          width: _thumbnailSize,
          height: _thumbnailSize,
          child: thumbnail,
        );
      }
      return Container(
        width: _thumbnailSize,
        height: _thumbnailSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.bgNeutralWeak,
          borderRadius: BorderRadius.circular(radii.r2),
        ),
        child: SizedBox(
          width: _thumbnailIconSize,
          height: _thumbnailIconSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: thumbnailIconColor,
                size: _thumbnailIconSize,
              ),
              child: thumbnailIcon ?? const Icon(Icons.attach_file),
            ),
          ),
        ),
      );
    }

    Widget buildMetadata() {
      final TextStyle nameStyle = SeedTypography.fromScale(
        2,
        weight: SeedTypography.medium,
      ).copyWith(color: contentColor);
      final TextStyle metaStyle = SeedTypography.fromScale(
        1,
        weight: SeedTypography.regular,
      ).copyWith(color: metaColor);
      final List<Widget> children = <Widget>[];
      if (nameWidget != null) {
        children.add(nameWidget!);
      } else if (name != null) {
        children.add(
          Text(
            name!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: nameStyle,
          ),
        );
      }
      if (metaWidget != null) {
        children.add(metaWidget!);
      } else if (meta != null) {
        children.add(
          Text(
            meta!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: metaStyle,
          ),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    Widget buildImagePreview() {
      if (image != null) {
        return image!;
      }
      if (imageProvider != null) {
        return Image(
          image: imageProvider!,
          fit: imageFit,
          semanticLabel: imageSemanticLabel,
          excludeFromSemantics: imageSemanticLabel == null,
          errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
          ) {
            return const SizedBox.shrink();
          },
        );
      }
      if (thumbnail != null) {
        return thumbnail!;
      }
      return const SizedBox.shrink();
    }

    Widget buildBadge() {
      return ClipRRect(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(radius),
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: _badgeBlur,
            sigmaY: _badgeBlur,
          ),
          child: Container(
            height: _badgeHeight,
            padding: const EdgeInsets.symmetric(horizontal: _badgePaddingX),
            alignment: Alignment.center,
            color: colors.bgOverlay,
            child: Text(
              badge!,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: SeedTypography.fromScale(
                2,
                weight: SeedTypography.medium,
              ).copyWith(color: colors.palette.staticWhite),
            ),
          ),
        ),
      );
    }

    Widget buildDurationBadge() {
      final int seconds = durationSeconds!;
      final String formatted = _formatDuration(seconds);
      final String resolvedSemanticLabel = durationSemanticLabel ??
          '$_durationLabelPrefix ${_formatDurationLabel(seconds)}';
      final TextStyle textStyle = SeedTypography.fromScale(
        1,
        weight: SeedTypography.medium,
      ).copyWith(
        color: colors.palette.staticWhite,
        fontFeatures: <ui.FontFeature>[ui.FontFeature.tabularFigures()],
      );
      return Semantics(
        container: true,
        image: true,
        label: resolvedSemanticLabel,
        excludeSemantics: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radii.full),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: _badgeBlur,
              sigmaY: _badgeBlur,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: _durationPaddingX,
                vertical: _durationPaddingY,
              ),
              decoration: BoxDecoration(
                color: colors.palette.staticBlackAlpha800,
                borderRadius: BorderRadius.circular(radii.full),
              ),
              child: Text(
                formatted,
                maxLines: 1,
                softWrap: false,
                style: textStyle,
              ),
            ),
          ),
        ),
      );
    }

    Widget buildErrorAction(Color actionColor) {
      final Widget iconWidget = retryIcon ?? const Icon(Icons.refresh);
      return SeedPressSurface(
        onTap: canRetry ? onRetry : null,
        enabled: canRetry,
        backgroundColor: colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparent,
        borderRadius: borderRadius,
        padding: EdgeInsets.zero,
        semanticLabel: retrySemanticLabel ?? retryLabel,
        isButton: true,
        cursor: canRetry ? null : SystemMouseCursors.forbidden,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: _dimensionX1,
            children: <Widget>[
              SizedBox(
                width: _actionIconSize,
                height: _actionIconSize,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: actionColor,
                      size: _actionIconSize,
                    ),
                    child: iconWidget,
                  ),
                ),
              ),
              Text(
                retryLabel,
                maxLines: 1,
                softWrap: false,
                style: SeedTypography.fromScale(
                  2,
                  weight: SeedTypography.medium,
                ).copyWith(color: actionColor),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildOverlay() {
      Widget overlayChild;
      if (statusOverlay != null) {
        overlayChild = Center(child: statusOverlay);
      } else if (uploading) {
        overlayChild = Center(
          child: SeedProgressCircle(
            size: SeedProgressCircleSize.size24,
            tone: isImage
                ? SeedProgressCircleTone.staticWhite
                : SeedProgressCircleTone.neutral,
            value: progress,
          ),
        );
      } else {
        final Color actionColor = isImage
            ? colors.palette.staticWhite
            : (canRetry ? colors.fgNeutralSubtle : colors.fgDisabled);
        overlayChild = buildErrorAction(actionColor);
      }
      if (isImage) {
        return ColoredBox(
          color: colors.bgOverlay,
          child: overlayChild,
        );
      }
      return overlayChild;
    }

    Widget content;
    if (isImage) {
      content = Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(child: buildImagePreview()),
          if (badge != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _badgeHeight,
              child: buildBadge(),
            ),
          if (durationSeconds != null)
            Positioned(
              top: _durationOffset,
              left: _durationOffset,
              child: buildDurationBadge(),
            ),
          if (overlayActive) Positioned.fill(child: buildOverlay()),
        ],
      );
    } else {
      content = Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (!overlayActive)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _dimensionX4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: _dimensionX2_5,
                children: <Widget>[
                  buildThumbnail(),
                  Expanded(child: buildMetadata()),
                ],
              ),
            ),
          if (overlayActive) Positioned.fill(child: buildOverlay()),
        ],
      );
    }

    Widget buildRemoveButton() {
      if (removeButton != null) {
        return removeButton!;
      }
      final Color iconColor = canRemove ? colors.fgNeutral : colors.fgDisabled;
      return SeedPressSurface(
        onTap: canRemove ? onRemove : null,
        enabled: canRemove,
        backgroundColor: colors.bgLayerDefault,
        pressedBackgroundColor: colors.bgLayerDefaultPressed,
        borderRadius: BorderRadius.circular(radii.full),
        border: Border.all(
          color: colors.strokeNeutralWeak,
          width: _strokeWidth,
        ),
        padding: EdgeInsets.zero,
        minWidth: _removeButtonSize,
        minHeight: _removeButtonSize,
        semanticLabel: removeSemanticLabel,
        isButton: true,
        cursor: canRemove ? null : SystemMouseCursors.forbidden,
        child: SizedBox(
          width: _removeButtonSize,
          height: _removeButtonSize,
          child: Center(
            child: SizedBox(
              width: _removeButtonIconSize,
              height: _removeButtonIconSize,
              child: IconTheme(
                data: IconThemeData(
                  color: iconColor,
                  size: _removeButtonIconSize,
                ),
                child: removeIcon ?? const Icon(Icons.close),
              ),
            ),
          ),
        ),
      );
    }

    final Widget clippedContent = CustomPaint(
      foregroundPainter: _SeedAttachmentItemBorderPainter(
        color: isImage ? colors.strokeNeutralSubtle : colors.strokeNeutralWeak,
        radius: radius,
        cutout: showRemove,
      ),
      child: ClipPath(
        clipper: _SeedAttachmentItemClipper(
          radius: radius,
          cutout: showRemove,
        ),
        child: content,
      ),
    );

    Widget root = SizedBox(
      width: itemWidth,
      height: _itemHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(child: clippedContent),
          if (showRemove)
            Positioned(
              top: -_removeButtonOffset,
              right: -_removeButtonOffset,
              child: buildRemoveButton(),
            ),
        ],
      ),
    );

    if (isImage && muted) {
      root = Opacity(
        opacity: _itemMutedOpacity,
        child: root,
      );
    }

    final double dragScale = dragging && !reduceMotion
        ? SeedMotion.scaleForSize(Size(itemWidth, _itemHeight))
        : 1;
    root = AnimatedScale(
      scale: dragScale,
      duration: reduceMotion
          ? Duration.zero
          : (dragging ? SeedMotion.pressDown : SeedMotion.pressRelease),
      curve: dragging ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      child: root,
    );

    if (semanticLabel != null) {
      root = Semantics(
        container: true,
        label: semanticLabel,
        child: root,
      );
    }
    return root;
  }
}

String _formatDuration(int seconds) {
  final int total = seconds > 0 ? seconds : 0;
  final int hours = total ~/ 3600;
  final int minutes = (total % 3600) ~/ 60;
  final int secs = total % 60;
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  if (hours == 0) {
    return '$minutes:${twoDigits(secs)}';
  }
  return '$hours:${twoDigits(minutes)}:${twoDigits(secs)}';
}

String _formatDurationLabel(int seconds) {
  final int total = seconds > 0 ? seconds : 0;
  final int hours = total ~/ 3600;
  final int minutes = (total % 3600) ~/ 60;
  final int secs = total % 60;
  final List<String> parts = <String>[];
  if (hours > 0) {
    parts.add('$hours\uC2DC\uAC04');
  }
  if (minutes > 0) {
    parts.add('$minutes\uBD84');
  }
  if (secs > 0) {
    parts.add('$secs\uCD08');
  }
  if (parts.isEmpty) {
    return '0\uCD08';
  }
  return parts.join(' ');
}

class _SeedAttachmentDropzoneBorderPainter extends CustomPainter {
  const _SeedAttachmentDropzoneBorderPainter({
    required this.color,
    required this.radius,
    required this.dashed,
  });

  final Color color;
  final double radius;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }
    final Rect rect = Rect.fromLTWH(
      _strokeWidth / 2,
      _strokeWidth / 2,
      math.max(0, size.width - _strokeWidth),
      math.max(0, size.height - _strokeWidth),
    );
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    if (!dashed) {
      canvas.drawRRect(rrect, paint);
      return;
    }
    final Path path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + _dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + _gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant _SeedAttachmentDropzoneBorderPainter oldDelegate,
  ) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.dashed != dashed;
  }
}

class _SeedAttachmentItemClipper extends CustomClipper<Path> {
  const _SeedAttachmentItemClipper({
    required this.radius,
    required this.cutout,
  });

  final double radius;
  final bool cutout;

  @override
  Path getClip(Size size) {
    final Path outer = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );
    if (!cutout) {
      return outer;
    }
    final Path hole = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            size.width - _removeMaskOffset,
            _removeMaskOffset,
          ),
          radius: _removeMaskSize / 2,
        ),
      );
    return Path.combine(PathOperation.difference, outer, hole);
  }

  @override
  bool shouldReclip(covariant _SeedAttachmentItemClipper oldClipper) {
    return oldClipper.radius != radius || oldClipper.cutout != cutout;
  }
}

class _SeedAttachmentItemBorderPainter extends CustomPainter {
  const _SeedAttachmentItemBorderPainter({
    required this.color,
    required this.radius,
    required this.cutout,
  });

  final Color color;
  final double radius;
  final bool cutout;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }
    if (cutout) {
      final Path full = Path()..addRect(Offset.zero & size);
      final Path hole = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(
              size.width - _removeMaskOffset,
              _removeMaskOffset,
            ),
            radius: _removeMaskSize / 2,
          ),
        );
      canvas.clipPath(
        Path.combine(PathOperation.difference, full, hole),
      );
    }
    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        _strokeWidth / 2,
        _strokeWidth / 2,
        math.max(0, size.width - _strokeWidth),
        math.max(0, size.height - _strokeWidth),
      ),
      Radius.circular(radius),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(
    covariant _SeedAttachmentItemBorderPainter oldDelegate,
  ) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.cutout != cutout;
  }
}
