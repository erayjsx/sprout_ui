import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _closeVisualSize = 28;
const double _closeTargetSize = 44;
const double _closeVisualTop = 24;
const double _closeVisualRight = 16;
const double _closeIconSize = 14;
const double _handleVisualWidth = 36;
const double _handleVisualHeight = 4;
const double _handleVisualTop = 6;
const double _handleTargetSize = 44;
const double _headerlessHandleSpacer = 16;
const double _bodyHorizontalPadding = 16;
const double _footerTopPadding = 12;
const double _footerBottomPadding = 16;
const double _compactScrollThreshold = 220;

enum SeedBottomSheetHeaderAlign { left, center }

Future<T?> showSeedBottomSheet<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  Widget? child,
  Widget? body,
  String? title,
  String? description,
  Widget? footer,
  bool showHandle = false,
  bool showCloseButton = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = true,
  SeedBottomSheetHeaderAlign headerAlign = SeedBottomSheetHeaderAlign.left,
  double maxWidth = 480,
  double maxHeightFraction = 0.9,
  Color? barrierColor,
  Color? backgroundColor,
  String? barrierLabel,
  String? closeButtonSemanticLabel,
  RouteSettings? routeSettings,
}) {
  assert(maxWidth > 0);
  assert(maxHeightFraction > 0 && maxHeightFraction <= 1);
  final SeedColors themeColors = SeedColors.of(context);
  final double topSafeArea = MediaQuery.paddingOf(context).top;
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
      return _SeedBottomSheetContent(
        builder: builder,
        child: child,
        body: body,
        title: title,
        description: description,
        footer: footer,
        showHandle: showHandle,
        showCloseButton: showCloseButton,
        headerAlign: headerAlign,
        maxHeightFraction: maxHeightFraction,
        topSafeArea: topSafeArea,
        sheetColor: backgroundColor,
        closeButtonSemanticLabel: closeButtonSemanticLabel,
      );
    },
  );
}

class _SeedBottomSheetContent extends StatelessWidget {
  const _SeedBottomSheetContent({
    required this.builder,
    required this.child,
    required this.body,
    required this.title,
    required this.description,
    required this.footer,
    required this.showHandle,
    required this.showCloseButton,
    required this.headerAlign,
    required this.maxHeightFraction,
    required this.topSafeArea,
    required this.sheetColor,
    required this.closeButtonSemanticLabel,
  });

  final WidgetBuilder? builder;
  final Widget? child;
  final Widget? body;
  final String? title;
  final String? description;
  final Widget? footer;
  final bool showHandle;
  final bool showCloseButton;
  final SeedBottomSheetHeaderAlign headerAlign;
  final double maxHeightFraction;
  final double topSafeArea;
  final Color? sheetColor;
  final String? closeButtonSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final double viewInsetsBottom = media.viewInsets.bottom;
    final double bottomSafeArea = media.padding.bottom;
    final double availableHeight =
        math.max(0, media.size.height - topSafeArea - viewInsetsBottom);
    final double maxSheetHeight = math.min(
      media.size.height * maxHeightFraction,
      availableHeight,
    );
    final Widget? content =
        builder != null ? builder!(context) : (body ?? child);
    final bool hasHeader = title != null || description != null;
    final bool centered = headerAlign == SeedBottomSheetHeaderAlign.center;
    final double titleLeftPadding = centered ? (showCloseButton ? 56 : 16) : 16;
    final double titleRightPadding = showCloseButton ? 56 : 16;
    final Color resolvedSheetColor = sheetColor ?? colors.bgLayerFloating;
    final double closeInset = (_closeTargetSize - _closeVisualSize) / 2;
    final double closeTop = _closeVisualTop - closeInset;
    final double closeRight = _closeVisualRight - closeInset;

    Widget? header;
    if (hasHeader) {
      header = Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              centered ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
          children: <Widget>[
            if (title != null)
              Padding(
                padding: EdgeInsets.only(
                  left: titleLeftPadding,
                  right: titleRightPadding,
                ),
                child: Text(
                  title!,
                  style:
                      typography.sectionTitle.copyWith(color: colors.fgNeutral),
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                ),
              ),
            if (title != null && description != null) const SizedBox(height: 8),
            if (description != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  description!,
                  style: typography.body.copyWith(color: colors.fgNeutralMuted),
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                ),
              ),
          ],
        ),
      );
    }

    final double topSpacer = hasHeader
        ? 0
        : showCloseButton
            ? _closeVisualTop + _closeVisualSize
            : showHandle
                ? _headerlessHandleSpacer
                : 0;

    final Widget? footerWidget = footer == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              _bodyHorizontalPadding,
              _footerTopPadding,
              _bodyHorizontalPadding,
              _footerBottomPadding,
            ),
            child: footer,
          );
    final bool compactScroll = maxSheetHeight < _compactScrollThreshold;
    final Widget sheetContent;
    if (compactScroll) {
      sheetContent = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (topSpacer > 0) SizedBox(height: topSpacer),
            if (header != null) header,
            if (content != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _bodyHorizontalPadding,
                ),
                child: content,
              ),
            if (footerWidget != null) footerWidget,
          ],
        ),
      );
    } else {
      sheetContent = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (topSpacer > 0) SizedBox(height: topSpacer),
          if (header != null) header,
          if (content != null)
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: _bodyHorizontalPadding,
                ),
                child: content,
              ),
            ),
          if (footerWidget != null) footerWidget,
        ],
      );
    }

    final Widget framedContent = bottomSafeArea > 0
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(fit: FlexFit.loose, child: sheetContent),
              SizedBox(height: bottomSafeArea),
            ],
          )
        : sheetContent;

    final Widget sheet = Material(
      color: resolvedSheetColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radii.r6)),
      ),
      child: Stack(
        children: <Widget>[
          framedContent,
          if (showHandle)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(child: _SeedBottomSheetHandle()),
            ),
          if (showCloseButton)
            Positioned(
              top: closeTop,
              right: closeRight,
              child: _SeedBottomSheetCloseButton(
                semanticLabel: closeButtonSemanticLabel ??
                    MaterialLocalizations.of(context).closeButtonTooltip,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: sheet,
      ),
    );
  }
}

class _SeedBottomSheetHandle extends StatefulWidget {
  const _SeedBottomSheetHandle();

  @override
  State<_SeedBottomSheetHandle> createState() => _SeedBottomSheetHandleState();
}

class _SeedBottomSheetHandleState extends State<_SeedBottomSheetHandle> {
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

class _SeedBottomSheetCloseButton extends StatefulWidget {
  const _SeedBottomSheetCloseButton({
    required this.semanticLabel,
    required this.onTap,
  });

  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<_SeedBottomSheetCloseButton> createState() =>
      _SeedBottomSheetCloseButtonState();
}

class _SeedBottomSheetCloseButtonState
    extends State<_SeedBottomSheetCloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double visualScale = SeedMotion.scaleForSize(
      const Size(_closeVisualSize, _closeVisualSize),
    );
    return SeedPressSurface(
      onTap: widget.onTap,
      onPressStateChanged: (bool pressed) {
        if (_pressed != pressed) {
          setState(() => _pressed = pressed);
        }
      },
      backgroundColor: Colors.transparent,
      pressedBackgroundColor: Colors.transparent,
      pressedScale: visualScale,
      borderRadius: BorderRadius.circular(radii.full),
      semanticLabel: widget.semanticLabel,
      isButton: true,
      child: SizedBox(
        width: _closeTargetSize,
        height: _closeTargetSize,
        child: Center(
          child: AnimatedContainer(
            duration: SeedMotion.colorTransition,
            curve: SeedMotion.easing,
            width: _closeVisualSize,
            height: _closeVisualSize,
            decoration: BoxDecoration(
              color:
                  _pressed ? colors.bgNeutralWeakPressed : colors.bgNeutralWeak,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.close,
              size: _closeIconSize,
              color: colors.fgNeutral,
            ),
          ),
        ),
      ),
    );
  }
}
