import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedSidePanelDirection { left, right }

enum SeedSidePanelSize { small, medium, large }

enum SeedSidePanelType { modal, persistent }

const double _breakpoint = 768;
const double _mobileWidthFraction = 0.8;
const double _smallWidth = 480;
const double _mediumWidth = 720;
const double _largeWidth = 960;
const double _dimensionX1_5 = 6;
const double _dimensionX4 = 16;
const double _dimensionX6 = 24;
const double _dimensionX12 = 48;
const double _headerMinHeight = 70;
const double _headerGap = _dimensionX1_5;
const double _closeButtonSize = 52;
const double _closeIconSize = 22;
const double _closeVisualTop = 28;
const double _closeVisualRight = 24;
const double _closeHeaderGap = _dimensionX1_5;
const double _dividerWidth = 1;
const double _actionGap = 8;
const Color _maskOpaque = Color(0xFF000000);
const Color _maskTransparent = Color(0x00000000);

class SeedSidePanel extends StatelessWidget {
  const SeedSidePanel({
    super.key,
    this.title,
    this.description,
    this.body,
    this.child,
    this.footer,
    this.actions,
    this.showCloseButton = true,
    this.size = SeedSidePanelSize.medium,
    this.direction = SeedSidePanelDirection.right,
    this.type = SeedSidePanelType.modal,
    this.dismissible = true,
    this.closeOnEscape = true,
    this.closeOnInteractOutside = true,
    this.onClose,
    this.closeButtonSemanticLabel,
    this.width,
    this.maxWidth,
    this.bodyPaddingX = _dimensionX6,
    this.backgroundColor,
    this.barrierColor,
    this.barrierLabel,
    this.semanticLabel,
    this.autofocus = false,
  })  : assert(body == null || child == null,
            'Provide either body or child, not both.'),
        assert(footer == null || actions == null,
            'Provide either footer or actions, not both.'),
        assert(width == null || width > 0,
            'Side panel width must be greater than zero.'),
        assert(maxWidth == null || maxWidth > 0,
            'Side panel maxWidth must be greater than zero.'),
        assert(
            bodyPaddingX >= 0, 'Side panel bodyPaddingX must not be negative.');

  final String? title;
  final String? description;
  final Widget? body;
  final Widget? child;
  final Widget? footer;
  final List<Widget>? actions;
  final bool showCloseButton;
  final SeedSidePanelSize size;
  final SeedSidePanelDirection direction;
  final SeedSidePanelType type;
  final bool dismissible;
  final bool closeOnEscape;
  final bool closeOnInteractOutside;
  final VoidCallback? onClose;
  final String? closeButtonSemanticLabel;
  final double? width;
  final double? maxWidth;
  final double bodyPaddingX;
  final Color? backgroundColor;
  final Color? barrierColor;
  final String? barrierLabel;
  final String? semanticLabel;
  final bool autofocus;

  double get _presetWidth {
    switch (size) {
      case SeedSidePanelSize.small:
        return _smallWidth;
      case SeedSidePanelSize.medium:
        return _mediumWidth;
      case SeedSidePanelSize.large:
        return _largeWidth;
    }
  }

  void _handleClose(BuildContext context) {
    onClose?.call();
    if (_SeedSidePanelRouteScope.maybeOf(context)) {
      Navigator.of(context).maybePop();
    }
  }

  void _handleDismiss(BuildContext context) {
    if (!dismissible) {
      return;
    }
    onClose?.call();
    if (_SeedSidePanelRouteScope.maybeOf(context)) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final bool compact = media.size.width < _breakpoint;
    final bool effectiveModal = type == SeedSidePanelType.modal || compact;
    final _SeedSidePanelTransitionScope? transition =
        _SeedSidePanelTransitionScope.maybeOf(context);
    final double backdropOpacity = transition?.backdropOpacity ?? 1;
    final double openAmount = transition?.openAmount ?? 1;
    final double panelOffset = (1 - openAmount).clamp(0.0, 1.0);
    final String? barrierSemanticsLabel = barrierLabel ??
        MaterialLocalizations.of(context).modalBarrierDismissLabel;

    final double horizontalSafe = media.padding.left + media.padding.right;
    final double availableWidth =
        math.max(0, media.size.width - horizontalSafe);
    final double desiredWidth = width ??
        (compact ? availableWidth * _mobileWidthFraction : _presetWidth);
    final double resolvedMaxWidth =
        maxWidth ?? availableWidth * _mobileWidthFraction;
    final double contentWidth = math.max(
      0,
      math.min(
        desiredWidth,
        math.min(resolvedMaxWidth, availableWidth),
      ),
    );
    final double edgeInset = direction == SeedSidePanelDirection.right
        ? media.padding.right
        : media.padding.left;
    final double totalWidth =
        math.min(media.size.width, contentWidth + edgeInset);
    final bool hasHeader =
        title != null || description != null || showCloseButton;
    final Widget? resolvedFooter = footer ??
        (actions != null && actions!.isNotEmpty
            ? Wrap(
                alignment: WrapAlignment.end,
                spacing: _actionGap,
                runSpacing: _actionGap,
                children: actions!,
              )
            : null);

    Widget? header;
    if (hasHeader) {
      final Widget? headerColumn = title == null && description == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (title != null)
                  Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: typography.sectionTitle
                          .copyWith(color: colors.fgNeutral),
                    ),
                  ),
                if (title != null && description != null)
                  const SizedBox(height: _headerGap),
                if (description != null)
                  Text(
                    description!,
                    style:
                        typography.body.copyWith(color: colors.fgNeutralMuted),
                  ),
              ],
            );
      header = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _headerMinHeight + media.padding.top,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: _dimensionX6,
            top: _dimensionX6 + media.padding.top,
            right: showCloseButton
                ? _dimensionX6 + _closeIconSize + _closeHeaderGap
                : _dimensionX6,
            bottom: _dimensionX4,
          ),
          child: headerColumn ?? const SizedBox.shrink(),
        ),
      );
    }

    final Widget? bodyWidget = body != null || child != null
        ? Expanded(
            child: _SeedSidePanelBody(
              hasHeader: hasHeader,
              paddingX: bodyPaddingX,
              child: body ?? child!,
            ),
          )
        : null;

    Widget? footerWidget;
    if (resolvedFooter != null) {
      footerWidget = Padding(
        padding: const EdgeInsets.fromLTRB(
          _dimensionX6,
          _dimensionX4,
          _dimensionX6,
          _dimensionX6,
        ),
        child: footer != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[resolvedFooter],
              )
            : resolvedFooter,
      );
    }

    final Widget closeButton = _SeedSidePanelCloseButton(
      semanticLabel: closeButtonSemanticLabel ??
          MaterialLocalizations.of(context).closeButtonTooltip,
      onTap: () => _handleClose(context),
    );

    final double closeTop =
        _closeVisualTop - (_closeButtonSize - _closeIconSize) / 2;
    final double closeRight =
        _closeVisualRight - (_closeButtonSize - _closeIconSize) / 2;

    final Widget panel = Material(
      color: backgroundColor ?? colors.bgLayerFloating,
      child: SizedBox(
        width: totalWidth,
        child: Stack(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                left: direction == SeedSidePanelDirection.left
                    ? media.padding.left
                    : 0,
                right: direction == SeedSidePanelDirection.right
                    ? media.padding.right
                    : 0,
                bottom: media.padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (header != null) header,
                  if (bodyWidget != null) bodyWidget,
                  if (footerWidget != null) footerWidget,
                ],
              ),
            ),
            if (showCloseButton)
              Positioned(
                top: closeTop + media.padding.top,
                right: closeRight +
                    (direction == SeedSidePanelDirection.right
                        ? media.padding.right
                        : 0),
                child: closeButton,
              ),
          ],
        ),
      ),
    );

    final Widget translatedPanel = panelOffset == 0
        ? panel
        : FractionalTranslation(
            translation: Offset(
              direction == SeedSidePanelDirection.left
                  ? -panelOffset
                  : panelOffset,
              0,
            ),
            child: panel,
          );

    final Widget panelSemantics = Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: translatedPanel,
    );

    final List<Widget> stackChildren = <Widget>[
      if (effectiveModal)
        Positioned.fill(
          child: Opacity(
            opacity: backdropOpacity,
            child: Semantics(
              button: true,
              label: barrierSemanticsLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: dismissible && closeOnInteractOutside
                    ? () => _handleDismiss(context)
                    : null,
                child: ColoredBox(
                  color: barrierColor ?? colors.bgOverlay,
                ),
              ),
            ),
          ),
        ),
      Positioned(
        top: 0,
        bottom: 0,
        left: direction == SeedSidePanelDirection.left ? 0 : null,
        right: direction == SeedSidePanelDirection.right ? 0 : null,
        child: panelSemantics,
      ),
    ];

    final Widget stack = ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: stackChildren,
      ),
    );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(
          LogicalKeyboardKey.escape,
          includeRepeats: false,
        ): () {
          if (effectiveModal && dismissible && closeOnEscape) {
            _handleDismiss(context);
          }
        },
      },
      child: Focus(
        autofocus: autofocus,
        child: stack,
      ),
    );
  }
}

class _SeedSidePanelBody extends StatefulWidget {
  const _SeedSidePanelBody({
    required this.hasHeader,
    required this.paddingX,
    required this.child,
  });

  final bool hasHeader;
  final double paddingX;
  final Widget child;

  @override
  State<_SeedSidePanelBody> createState() => _SeedSidePanelBodyState();
}

class _SeedSidePanelBodyState extends State<_SeedSidePanelBody> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final bool scrolled =
        _scrollController.hasClients && _scrollController.offset > 0;
    if (scrolled != _scrolled) {
      setState(() {
        _scrolled = scrolled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Widget scrollView = SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        widget.paddingX,
        0,
        widget.paddingX,
        _dimensionX12,
      ),
      child: widget.child,
    );
    final Widget faded = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect bounds) {
        final double start = bounds.height <= _dimensionX12
            ? 0
            : 1 - _dimensionX12 / bounds.height;
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            _maskOpaque,
            _maskOpaque,
            _maskTransparent,
          ],
          stops: <double>[0, start, 1],
        ).createShader(bounds);
      },
      child: scrollView,
    );

    return Stack(
      children: <Widget>[
        Positioned.fill(child: faded),
        if (widget.hasHeader)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration:
                    reduceMotion ? Duration.zero : SeedMotion.colorTransition,
                curve: SeedMotion.easing,
                height: _dividerWidth,
                decoration: BoxDecoration(
                  color: _scrolled
                      ? colors.strokeNeutralMuted
                      : colors.strokeNeutralMuted.withAlpha(0),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SeedSidePanelCloseButton extends StatefulWidget {
  const _SeedSidePanelCloseButton({
    required this.semanticLabel,
    required this.onTap,
  });

  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<_SeedSidePanelCloseButton> createState() =>
      _SeedSidePanelCloseButtonState();
}

class _SeedSidePanelCloseButtonState extends State<_SeedSidePanelCloseButton> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: widget.onTap,
        backgroundColor:
            _hovered ? colors.bgTransparentPressed : colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r3),
        semanticLabel: widget.semanticLabel,
        isButton: true,
        child: SizedBox(
          width: _closeButtonSize,
          height: _closeButtonSize,
          child: Center(
            child: Icon(
              Icons.close,
              size: _closeIconSize,
              color: colors.fgNeutralSubtle,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedSidePanelRouteScope extends InheritedWidget {
  const _SeedSidePanelRouteScope({required super.child});

  static bool maybeOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_SeedSidePanelRouteScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant _SeedSidePanelRouteScope oldWidget) {
    return false;
  }
}

class _SeedSidePanelTransitionScope extends InheritedWidget {
  const _SeedSidePanelTransitionScope({
    required this.openAmount,
    required this.backdropOpacity,
    required super.child,
  });

  final double openAmount;
  final double backdropOpacity;

  static _SeedSidePanelTransitionScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedSidePanelTransitionScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedSidePanelTransitionScope oldWidget) {
    return openAmount != oldWidget.openAmount ||
        backdropOpacity != oldWidget.backdropOpacity;
  }
}

Future<T?> showSeedSidePanel<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  String? title,
  String? description,
  Widget? body,
  Widget? child,
  Widget? footer,
  List<Widget>? actions,
  bool showCloseButton = true,
  SeedSidePanelSize size = SeedSidePanelSize.medium,
  SeedSidePanelDirection direction = SeedSidePanelDirection.right,
  SeedSidePanelType type = SeedSidePanelType.modal,
  bool dismissible = true,
  bool closeOnEscape = true,
  bool closeOnInteractOutside = true,
  bool useRootNavigator = true,
  double? width,
  double? maxWidth,
  double bodyPaddingX = _dimensionX6,
  Color? backgroundColor,
  Color? barrierColor,
  String? closeButtonSemanticLabel,
  String? barrierLabel,
  String? semanticLabel,
  VoidCallback? onClose,
  RouteSettings? routeSettings,
}) {
  assert(
    builder != null ||
        title != null ||
        description != null ||
        body != null ||
        child != null ||
        footer != null ||
        actions != null,
    'showSeedSidePanel requires a builder or panel content.',
  );
  assert(
      body == null || child == null, 'Provide either body or child, not both.');
  assert(footer == null || actions == null,
      'Provide either footer or actions, not both.');
  assert(width == null || width > 0,
      'Side panel width must be greater than zero.');
  assert(maxWidth == null || maxWidth > 0,
      'Side panel maxWidth must be greater than zero.');
  assert(bodyPaddingX >= 0, 'Side panel bodyPaddingX must not be negative.');

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _SeedSidePanelRoute<T>(
      settings: routeSettings,
      direction: direction,
      type: type,
      dismissible: dismissible,
      closeOnEscape: closeOnEscape,
      onClose: onClose,
      pageBuilder: (
        BuildContext panelContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        if (builder != null) {
          return builder(panelContext);
        }
        return SeedSidePanel(
          title: title,
          description: description,
          body: body ?? child,
          footer: footer,
          actions: actions,
          showCloseButton: showCloseButton,
          size: size,
          direction: direction,
          type: type,
          dismissible: dismissible,
          closeOnEscape: closeOnEscape,
          closeOnInteractOutside: closeOnInteractOutside,
          onClose: onClose,
          closeButtonSemanticLabel: closeButtonSemanticLabel,
          width: width,
          maxWidth: maxWidth,
          bodyPaddingX: bodyPaddingX,
          backgroundColor: backgroundColor,
          barrierColor: barrierColor,
          barrierLabel: barrierLabel,
          semanticLabel: semanticLabel,
        );
      },
    ),
  );
}

class _SeedSidePanelRoute<T> extends PopupRoute<T> {
  _SeedSidePanelRoute({
    required this.pageBuilder,
    required this.direction,
    required this.type,
    required this.dismissible,
    required this.closeOnEscape,
    required this.onClose,
    super.settings,
  });

  final RoutePageBuilder pageBuilder;
  final SeedSidePanelDirection direction;
  final SeedSidePanelType type;
  final bool dismissible;
  final bool closeOnEscape;
  final VoidCallback? onClose;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => SeedMotion.d6;

  @override
  Duration get reverseTransitionDuration => SeedMotion.d6;

  @override
  Widget buildModalBarrier() {
    return const SizedBox.shrink();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final Widget page = pageBuilder(context, animation, secondaryAnimation);
    final bool modalBehavior = type == SeedSidePanelType.modal ||
        MediaQuery.sizeOf(context).width < _breakpoint;
    final Widget scopedPage = _SeedSidePanelRouteScope(child: page);
    if (!modalBehavior) {
      return scopedPage;
    }
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(
          LogicalKeyboardKey.escape,
          includeRepeats: false,
        ): () {
          if (dismissible && closeOnEscape) {
            onClose?.call();
            Navigator.of(context).maybePop();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: scopedPage,
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (BuildContext transitionContext, Widget? animatedChild) {
        final double value = animation.value.clamp(0.0, 1.0);
        final bool reversing = animation.status == AnimationStatus.reverse;
        final double openAmount = reversing
            ? 1 - SeedMotion.exitExpressive.transform(1 - value)
            : SeedMotion.enterExpressive.transform(value);
        final double backdropOpacity = reversing
            ? 1 - SeedMotion.exit.transform(1 - value)
            : SeedMotion.enter.transform(value);
        return _SeedSidePanelTransitionScope(
          openAmount: openAmount.clamp(0.0, 1.0),
          backdropOpacity: backdropOpacity.clamp(0.0, 1.0),
          child: animatedChild!,
        );
      },
    );
  }
}
