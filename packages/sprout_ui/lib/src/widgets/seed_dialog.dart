import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedDialogSize { medium, large }

const double _dialogEnterScale = 1.3;
const double _dialogDefaultMaxHeightFraction = 0.8;
const double _dialogBreakpoint = 768;
const double _mediumDialogWidth = 480;
const double _largeDialogWidth = 800;
const double _desktopHorizontalMargin = 20;
const double _headerPaddingX = 24;
const double _headerPaddingTop = 24;
const double _headerPaddingBottom = 16;
const double _headerGap = 6;
const double _bodyPaddingX = 24;
const double _bodyBottomPadding = 48;
const double _footerPaddingX = 24;
const double _footerPaddingTop = 16;
const double _footerPaddingBottom = 24;
const double _closeBoxSize = 52;
const double _closeIconSize = 22;
const double _closeVisualTop = 28;
const double _closeVisualRight = 24;
const double _closeHeaderGap = 6;

class SeedDialog extends StatelessWidget {
  const SeedDialog({
    super.key,
    this.title,
    this.description,
    this.content,
    this.child,
    this.footer,
    this.actions,
    this.showCloseButton = false,
    this.size = SeedDialogSize.medium,
    this.onClose,
    this.closeButtonSemanticLabel,
    this.maxHeightFraction = _dialogDefaultMaxHeightFraction,
    this.semanticLabel,
  })  : assert(content == null || child == null,
            'Provide either content or child, not both.'),
        assert(footer == null || actions == null,
            'Provide either footer or actions, not both.'),
        assert(maxHeightFraction > 0 && maxHeightFraction <= 1);

  final String? title;
  final String? description;
  final Widget? content;
  final Widget? child;
  final Widget? footer;
  final List<Widget>? actions;
  final bool showCloseButton;
  final SeedDialogSize size;
  final VoidCallback? onClose;
  final String? closeButtonSemanticLabel;
  final double maxHeightFraction;
  final String? semanticLabel;

  double get _sizeWidth =>
      size == SeedDialogSize.medium ? _mediumDialogWidth : _largeDialogWidth;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final bool compact = media.size.width < _dialogBreakpoint;
    final double availableWidth = math.max(
      0,
      media.size.width - media.padding.left - media.padding.right,
    );
    final double resolvedWidth = compact
        ? math.min(_sizeWidth, availableWidth * 0.9)
        : math.min(
            _sizeWidth,
            math.max(0, availableWidth - _desktopHorizontalMargin * 2),
          );
    final double verticalInset =
        math.max(media.padding.top, media.padding.bottom);
    final double availableHeight = math.max(
      0,
      media.size.height - verticalInset * 2,
    );
    final double resolvedMaxHeight = math.min(
      media.size.height * maxHeightFraction,
      availableHeight,
    );
    final Widget? bodyContent = content ?? child;
    final bool hasHeader = title != null || description != null;
    final Widget? resolvedFooter = footer ??
        (actions != null && actions!.isNotEmpty
            ? Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: actions!,
              )
            : null);
    final double closeTop =
        _closeVisualTop - (_closeBoxSize - _closeIconSize) / 2;
    final double closeRight =
        _closeVisualRight - (_closeBoxSize - _closeIconSize) / 2;
    final double headerRightPadding = showCloseButton
        ? _headerPaddingX + _closeIconSize + _closeHeaderGap
        : _headerPaddingX;

    Widget? header;
    if (hasHeader) {
      header = Padding(
        padding: EdgeInsets.only(
          left: _headerPaddingX,
          top: _headerPaddingTop,
          right: headerRightPadding,
          bottom: _headerPaddingBottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (title != null)
              Text(
                title!,
                style:
                    typography.sectionTitle.copyWith(color: colors.fgNeutral),
              ),
            if (title != null && description != null)
              const SizedBox(height: _headerGap),
            if (description != null)
              Text(
                description!,
                style: typography.body.copyWith(color: colors.fgNeutralMuted),
              ),
          ],
        ),
      );
    }

    final double topSpacer = hasHeader
        ? 0
        : showCloseButton
            ? _headerPaddingTop + _headerPaddingBottom
            : 0;

    final Widget? bodyWidget = bodyContent == null
        ? null
        : Flexible(
            fit: FlexFit.loose,
            child: _SeedDialogBody(
              hasHeader: hasHeader,
              child: bodyContent,
            ),
          );

    final Widget? footerWidget = resolvedFooter == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              _footerPaddingX,
              _footerPaddingTop,
              _footerPaddingX,
              _footerPaddingBottom,
            ),
            child: actions != null && footer == null
                ? resolvedFooter
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[resolvedFooter],
                  ),
          );

    final Widget closeButton = SeedPressSurface(
      onTap: () {
        onClose?.call();
        Navigator.of(context).maybePop();
      },
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: BorderRadius.circular(radii.r3),
      semanticLabel: closeButtonSemanticLabel ??
          MaterialLocalizations.of(context).closeButtonTooltip,
      isButton: true,
      child: SizedBox(
        width: _closeBoxSize,
        height: _closeBoxSize,
        child: Center(
          child: Icon(
            Icons.close,
            size: _closeIconSize,
            color: colors.fgNeutralSubtle,
          ),
        ),
      ),
    );

    final Widget card = Material(
      color: colors.bgLayerFloating,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radii.r5),
      ),
      child: Stack(
        children: <Widget>[
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (topSpacer > 0) SizedBox(height: topSpacer),
              if (header != null) header,
              if (bodyWidget != null) bodyWidget,
              if (footerWidget != null) footerWidget,
            ],
          ),
          if (showCloseButton)
            Positioned(
              top: closeTop,
              right: closeRight,
              child: closeButton,
            ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: verticalInset,
        bottom: verticalInset,
        left: media.padding.left,
        right: media.padding.right,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: resolvedMaxHeight),
          child: SizedBox(
            width: resolvedWidth,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedDialogBody extends StatefulWidget {
  const _SeedDialogBody({
    required this.hasHeader,
    required this.child,
  });

  final bool hasHeader;
  final Widget child;

  @override
  State<_SeedDialogBody> createState() => _SeedDialogBodyState();
}

class _SeedDialogBodyState extends State<_SeedDialogBody> {
  final ScrollController _controller = ScrollController();
  bool _overflow = false;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) {
        return;
      }
      _syncMetrics(_controller.position);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _shouldOverflow(ScrollMetrics metrics) {
    final double appliedPadding = _overflow ? _bodyBottomPadding : 0;
    return metrics.maxScrollExtent > appliedPadding;
  }

  void _syncMetrics(ScrollMetrics metrics) {
    final bool nextOverflow = _shouldOverflow(metrics);
    final bool nextScrolled = metrics.pixels > 0.5;
    if (nextOverflow != _overflow || nextScrolled != _scrolled) {
      setState(() {
        _overflow = nextOverflow;
        _scrolled = nextScrolled;
      });
    }
  }

  bool _handleMetrics(ScrollMetricsNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    final bool nextOverflow = _shouldOverflow(notification.metrics);
    if (nextOverflow != _overflow) {
      setState(() {
        _overflow = nextOverflow;
      });
    }
    return false;
  }

  bool _handleScroll(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    final bool nextScrolled = notification.metrics.pixels > 0.5;
    if (nextScrolled != _scrolled) {
      setState(() {
        _scrolled = nextScrolled;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    Widget scroll = SingleChildScrollView(
      key: const ValueKey<String>('seed_dialog_body_scroll'),
      controller: _controller,
      padding: EdgeInsets.fromLTRB(
        _bodyPaddingX,
        0,
        _bodyPaddingX,
        _overflow ? _bodyBottomPadding : 0,
      ),
      child: widget.child,
    );
    scroll = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect bounds) {
        if (!_overflow) {
          return const LinearGradient(
            colors: <Color>[Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
          ).createShader(bounds);
        }
        final double start =
            math.max(0, 1 - _bodyBottomPadding / math.max(1, bounds.height));
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: <double>[0, start, 1],
        ).createShader(bounds);
      },
      child: scroll,
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _handleMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleScroll,
        child: Stack(
          children: <Widget>[
            scroll,
            if (widget.hasHeader && _scrolled)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 1,
                child: IgnorePointer(
                  child: ColoredBox(color: colors.strokeNeutralMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showSeedDialog<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  String? title,
  String? description,
  Widget? content,
  Widget? child,
  Widget? footer,
  List<Widget>? actions,
  bool showCloseButton = false,
  SeedDialogSize size = SeedDialogSize.medium,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  assert(
    builder != null ||
        title != null ||
        description != null ||
        content != null ||
        child != null ||
        footer != null ||
        actions != null,
    'showSeedDialog requires a builder or dialog content.',
  );
  assert(content == null || child == null,
      'Provide either content or child, not both.');
  assert(footer == null || actions == null,
      'Provide either footer or actions, not both.');
  final SeedColors colors = SeedColors.of(context);
  final String resolvedBarrierLabel = barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _SeedDialogRoute<T>(
      settings: routeSettings,
      barrierColor: barrierColor ?? colors.bgOverlay,
      barrierDismissible: barrierDismissible,
      barrierLabel: resolvedBarrierLabel,
      pageBuilder: (
        BuildContext dialogContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        if (builder != null) {
          return builder(dialogContext);
        }
        return SeedDialog(
          title: title,
          description: description,
          content: content ?? child,
          footer: footer,
          actions: actions,
          showCloseButton: showCloseButton,
          size: size,
        );
      },
      transitionBuilder: (
        BuildContext transitionContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        if (MediaQuery.disableAnimationsOf(transitionContext)) {
          return child;
        }
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: SeedMotion.enterExpressive,
          reverseCurve: SeedMotion.exit,
        );
        return AnimatedBuilder(
          animation: curved,
          child: child,
          builder: (BuildContext context, Widget? animatedChild) {
            final bool reversing = animation.status == AnimationStatus.reverse;
            final double progress = curved.value.clamp(0.0, 1.0);
            final double scale = reversing
                ? 1
                : _dialogEnterScale + (1 - _dialogEnterScale) * progress;
            return Opacity(
              opacity: progress,
              child: Transform.scale(
                scale: scale,
                child: animatedChild,
              ),
            );
          },
        );
      },
    ),
  );
}

class _SeedDialogRoute<T> extends PopupRoute<T> {
  _SeedDialogRoute({
    required this.pageBuilder,
    required Color barrierColor,
    required bool barrierDismissible,
    required String barrierLabel,
    required this.transitionBuilder,
    super.settings,
  })  : _barrierColor = barrierColor,
        _barrierDismissible = barrierDismissible,
        _barrierLabel = barrierLabel;

  final RoutePageBuilder pageBuilder;
  final RouteTransitionsBuilder transitionBuilder;
  final Color _barrierColor;
  final bool _barrierDismissible;
  final String _barrierLabel;

  @override
  Color? get barrierColor => _barrierColor;

  @override
  bool get barrierDismissible => _barrierDismissible;

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Duration get transitionDuration => SeedMotion.d4;

  @override
  Duration get reverseTransitionDuration => SeedMotion.d2;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return pageBuilder(context, animation, secondaryAnimation);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return transitionBuilder(context, animation, secondaryAnimation, child);
  }
}
