import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

void _setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return Scaffold(
          body: MediaQuery(
            data: media.copyWith(
              disableAnimations: disableAnimations,
              padding: padding,
            ),
            child: child,
          ),
        );
      },
    ),
  );
}

Material _panelMaterial(WidgetTester tester, String title) {
  return tester.widget<Material>(
    find
        .ancestor(
          of: find.text(title),
          matching: find.byType(Material),
        )
        .first,
  );
}

Finder _closeSurfaceFinder() {
  return find
      .ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(SeedPressSurface),
      )
      .first;
}

class _SidePanelRouteHost extends StatefulWidget {
  const _SidePanelRouteHost({
    super.key,
    this.useBuilder = false,
    this.type = SeedSidePanelType.modal,
    this.dismissible = true,
    this.closeOnEscape = true,
    this.onClose,
  });

  final bool useBuilder;
  final SeedSidePanelType type;
  final bool dismissible;
  final bool closeOnEscape;
  final VoidCallback? onClose;

  @override
  State<_SidePanelRouteHost> createState() => _SidePanelRouteHostState();
}

class _SidePanelRouteHostState extends State<_SidePanelRouteHost> {
  Future<String?>? result;
  int underlyingTaps = 0;

  void _open() {
    final Future<String?> future;
    if (widget.useBuilder) {
      future = showSeedSidePanel<String>(
        context: context,
        type: widget.type,
        dismissible: widget.dismissible,
        closeOnEscape: widget.closeOnEscape,
        builder: (BuildContext panelContext) {
          return SeedSidePanel(
            title: 'Builder panel',
            description: 'Builder description',
            type: widget.type,
            dismissible: widget.dismissible,
            closeOnEscape: widget.closeOnEscape,
            body: Center(
              child: SeedButton(
                label: 'Return result',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () => Navigator.of(panelContext).pop('done'),
              ),
            ),
          );
        },
      );
    } else {
      future = showSeedSidePanel<String>(
        context: context,
        title: 'Route panel',
        description: 'Route description',
        body: const Text('Route body'),
        type: widget.type,
        dismissible: widget.dismissible,
        closeOnEscape: widget.closeOnEscape,
        closeButtonSemanticLabel: 'Close panel',
        onClose: widget.onClose,
        actions: <Widget>[
          Builder(
            builder: (BuildContext actionContext) {
              return SeedButton(
                label: 'Finish',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () => Navigator.of(actionContext).pop('finished'),
              );
            },
          ),
        ],
      );
    }
    setState(() {
      result = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedButton(
                label: 'Open panel',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: _open,
              ),
              const SizedBox(width: 8),
              SeedButton(
                label: 'Underlying action',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {
                  setState(() {
                    underlyingTaps++;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  group('SeedSidePanel', () {
    testWidgets('renders source-backed surface, header, body and footer',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      int closeCalls = 0;
      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'Panel title',
            description: 'Panel description',
            body: const Text('Panel body'),
            onClose: () => closeCalls++,
            actions: <Widget>[
              SeedButton(
                label: 'Cancel',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {},
              ),
              SeedButton(
                label: 'Confirm',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('Panel title'), findsOneWidget);
      expect(find.text('Panel description'), findsOneWidget);
      expect(find.text('Panel body'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      final Text title = tester.widget<Text>(find.text('Panel title'));
      expect(title.style?.fontSize, 22);
      expect(title.style?.height, closeTo(30 / 22, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      final Text description =
          tester.widget<Text>(find.text('Panel description'));
      expect(description.style?.fontSize, 16);
      expect(description.style?.height, closeTo(22 / 16, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, SeedColors.light.fgNeutralMuted);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.header == true,
        ),
        findsOneWidget,
      );

      final Material material = _panelMaterial(tester, 'Panel title');
      expect(material.color, SeedColors.light.bgLayerFloating);
      final Rect panelRect = tester.getRect(find.byWidget(material));
      expect(panelRect.width, 720);
      expect(panelRect.height, 900);
      expect(panelRect.top, 0);
      expect(panelRect.right, 1440);

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(24, 24, 52, 16),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ConstrainedBox &&
              widget.constraints.minHeight == 70 &&
              widget.constraints.minWidth == 0,
        ),
        findsOneWidget,
      );
      final SingleChildScrollView scrollView = tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollView.padding, const EdgeInsets.fromLTRB(24, 0, 24, 48));
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(24, 16, 24, 24),
        ),
        findsOneWidget,
      );

      final Finder closeFinder = _closeSurfaceFinder();
      final SeedPressSurface closeSurface =
          tester.widget<SeedPressSurface>(closeFinder);
      expect(closeSurface.backgroundColor, SeedColors.light.bgTransparent);
      expect(closeSurface.pressedBackgroundColor,
          SeedColors.light.bgTransparentPressed);
      expect(closeSurface.borderRadius, BorderRadius.circular(12));
      expect(closeSurface.isButton, isTrue);
      expect(closeSurface.semanticLabel, 'Close');
      expect(tester.getSize(closeFinder), const Size(52, 52));
      expect(tester.getTopLeft(closeFinder), const Offset(1379, 13));
      final Icon closeIcon = tester.widget<Icon>(find.byIcon(Icons.close));
      expect(closeIcon.size, 22);
      expect(closeIcon.color, SeedColors.light.fgNeutralSubtle);

      final Finder backdropFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is ColoredBox && widget.color == SeedColors.light.bgOverlay,
      );
      expect(backdropFinder, findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(closeCalls, 1);
    });

    testWidgets('supports showCloseButton false and body child alias',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'No close',
            showCloseButton: false,
            child: const Text('Alias body'),
            footer: const Text('Custom footer'),
          ),
        ),
      );
      expect(find.text('No close'), findsOneWidget);
      expect(find.text('Alias body'), findsOneWidget);
      expect(find.text('Custom footer'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(24, 24, 24, 16),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(24, 16, 24, 24),
        ),
        findsOneWidget,
      );
    });

    testWidgets('supports sizes, directions, custom width and compact width',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      for (final SeedSidePanelSize size in SeedSidePanelSize.values) {
        await tester.pumpWidget(
          _host(
            SeedSidePanel(
              title: 'Sized',
              size: size,
              body: const Text('Sized body'),
            ),
          ),
        );
        final double expectedWidth = switch (size) {
          SeedSidePanelSize.small => 480,
          SeedSidePanelSize.medium => 720,
          SeedSidePanelSize.large => 960,
        };
        expect(
          tester.getSize(find.byWidget(_panelMaterial(tester, 'Sized'))).width,
          expectedWidth,
        );
      }

      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Left panel',
            direction: SeedSidePanelDirection.left,
            body: Text('Left body'),
          ),
        ),
      );
      final Rect leftRect =
          tester.getRect(find.byWidget(_panelMaterial(tester, 'Left panel')));
      expect(leftRect.left, 0);
      expect(leftRect.width, 720);
      expect(leftRect.height, 900);

      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Custom panel',
            width: 400,
            body: Text('Custom body'),
          ),
        ),
      );
      expect(
        tester
            .getSize(find.byWidget(_panelMaterial(tester, 'Custom panel')))
            .width,
        400,
      );

      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Max panel',
            width: 600,
            maxWidth: 500,
            body: Text('Max body'),
          ),
        ),
      );
      expect(
        tester
            .getSize(find.byWidget(_panelMaterial(tester, 'Max panel')))
            .width,
        500,
      );

      _setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Compact panel',
            body: Text('Compact body'),
          ),
        ),
      );
      final Rect compactRect = tester
          .getRect(find.byWidget(_panelMaterial(tester, 'Compact panel')));
      expect(compactRect.width, closeTo(312, 0.001));
      expect(compactRect.right, 390);
      expect(compactRect.height, 844);
    });

    testWidgets('modal backdrop dismisses, persistent has no backdrop',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      int closeCalls = 0;
      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'Modal panel',
            body: const Text('Modal body'),
            onClose: () => closeCalls++,
          ),
        ),
      );
      final Finder backdropFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is ColoredBox && widget.color == SeedColors.light.bgOverlay,
      );
      expect(backdropFinder, findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Dismiss' &&
              widget.properties.button == true,
        ),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(closeCalls, 1);
      expect(find.text('Modal panel'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'Blocked panel',
            body: const Text('Blocked body'),
            dismissible: false,
            onClose: () => closeCalls++,
          ),
        ),
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(closeCalls, 1);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(closeCalls, 2);

      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'Persistent panel',
            type: SeedSidePanelType.persistent,
            body: const Text('Persistent body'),
            onClose: () => closeCalls++,
          ),
        ),
      );
      expect(backdropFinder, findsNothing);
      expect(find.text('Persistent panel'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(closeCalls, 2);

      _setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Compact persistent',
            type: SeedSidePanelType.persistent,
            body: Text('Compact persistent body'),
          ),
        ),
      );
      expect(backdropFinder, findsOneWidget);
      final Rect compactRect = tester.getRect(
        find.byWidget(_panelMaterial(tester, 'Compact persistent')),
      );
      expect(compactRect.width, closeTo(312, 0.001));
    });

    testWidgets('keeps header and footer fixed while body scrolls',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        _host(
          SeedSidePanel(
            title: 'Scrollable panel',
            description: 'Scrollable description',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(
                60,
                (int index) => Text('Line ${index + 1}'),
              ),
            ),
            footer: const Text('Fixed footer'),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final Finder scrollFinder = find.byType(SingleChildScrollView);
      final double titleTopBefore =
          tester.getTopLeft(find.text('Scrollable panel')).dy;
      final double lineTopBefore = tester.getTopLeft(find.text('Line 1')).dy;
      final double footerTopBefore =
          tester.getTopLeft(find.text('Fixed footer')).dy;
      await tester.drag(scrollFinder, const Offset(0, -300));
      await tester.pump();
      expect(
          tester.getTopLeft(find.text('Scrollable panel')).dy, titleTopBefore);
      expect(tester.getTopLeft(find.text('Fixed footer')).dy, footerTopBefore);
      expect(
          tester.getTopLeft(find.text('Line 1')).dy, lessThan(lineTopBefore));
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is AnimatedContainer &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color ==
                  SeedColors.light.strokeNeutralMuted,
        ),
        findsOneWidget,
      );
    });

    testWidgets('applies safe area padding and dark theme tokens',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Safe panel',
            description: 'Safe description',
            body: Text('Safe body'),
          ),
          padding: const EdgeInsets.fromLTRB(6, 24, 10, 16),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(24, 48, 52, 16),
        ),
        findsOneWidget,
      );
      final Material material = _panelMaterial(tester, 'Safe panel');
      final Rect panelRect = tester.getRect(find.byWidget(material));
      expect(panelRect.width, 730);
      expect(panelRect.right, 1440);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.only(right: 10, bottom: 16),
        ),
        findsOneWidget,
      );
      final Finder closeFinder = _closeSurfaceFinder();
      expect(tester.getTopLeft(closeFinder).dy, 37);
      expect(tester.getTopRight(closeFinder).dx, 1421);

      await tester.pumpWidget(
        _host(
          const SeedSidePanel(
            title: 'Dark panel',
            description: 'Dark description',
            body: Text('Dark body'),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final Material darkMaterial = _panelMaterial(tester, 'Dark panel');
      expect(darkMaterial.color, SeedColors.dark.bgLayerFloating);
      expect(
        tester.widget<Text>(find.text('Dark panel')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        SeedColors.dark.fgNeutralMuted,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.close)).color,
        SeedColors.dark.fgNeutralSubtle,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == SeedColors.dark.bgOverlay,
        ),
        findsOneWidget,
      );
    });

    testWidgets('embedded persistent close does not pop the enclosing route',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      int closeCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SeedButton(
                    label: 'Open embedded',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (BuildContext routeContext) {
                            return Scaffold(
                              body: SeedSidePanel(
                                title: 'Embedded panel',
                                type: SeedSidePanelType.persistent,
                                body: const Text('Embedded body'),
                                onClose: () => closeCalls++,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open embedded'));
      await tester.pumpAndSettle();
      expect(find.text('Embedded panel'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(closeCalls, 1);
      expect(find.text('Embedded panel'), findsOneWidget);
      expect(find.text('Open embedded'), findsNothing);
    });

    testWidgets('validates mutually exclusive content and footer arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedSidePanel(
          title: 'Invalid',
          body: const Text('A'),
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedSidePanel(
          title: 'Invalid',
          footer: const SizedBox(),
          actions: const <Widget>[SizedBox()],
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedSidePanel(
          title: 'Invalid',
          width: 0,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedSidePanel(
          title: 'Invalid',
          maxWidth: -1,
        ),
        throwsAssertionError,
      );
    });
  });

  group('showSeedSidePanel', () {
    testWidgets('opens direct content, returns action result and closes',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      final GlobalKey<_SidePanelRouteHostState> key =
          GlobalKey<_SidePanelRouteHostState>();
      int closeCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SidePanelRouteHost(
            key: key,
            onClose: () => closeCalls++,
          ),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      expect(find.text('Route description'), findsOneWidget);
      expect(find.text('Route body'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      final Material material = _panelMaterial(tester, 'Route panel');
      expect(tester.getSize(find.byWidget(material)).width, 720);
      expect(tester.getRect(find.byWidget(material)).right, 1440);
      final SeedPressSurface closeSurface =
          tester.widget<SeedPressSurface>(_closeSurfaceFinder());
      expect(closeSurface.semanticLabel, 'Close panel');

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsNothing);
      expect(await key.currentState!.result, 'finished');

      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsNothing);
      expect(closeCalls, 1);
    });

    testWidgets('dismisses by backdrop tap and escape key',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      final GlobalKey<_SidePanelRouteHostState> key =
          GlobalKey<_SidePanelRouteHostState>();
      int closeCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SidePanelRouteHost(
            key: key,
            onClose: () => closeCalls++,
          ),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsNothing);
      expect(closeCalls, 1);
      expect(await key.currentState!.result, isNull);

      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsNothing);
      expect(closeCalls, 2);
    });

    testWidgets('respects dismissible and closeOnEscape false',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: const _SidePanelRouteHost(
            dismissible: false,
            closeOnEscape: false,
          ),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsNothing);
    });

    testWidgets('supports builder pattern and persistent overlay',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      final GlobalKey<_SidePanelRouteHostState> key =
          GlobalKey<_SidePanelRouteHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SidePanelRouteHost(
            key: key,
            useBuilder: true,
          ),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Builder panel'), findsOneWidget);
      expect(find.text('Builder description'), findsOneWidget);
      await tester.tap(find.text('Return result'));
      await tester.pumpAndSettle();
      expect(find.text('Builder panel'), findsNothing);
      expect(await key.currentState!.result, 'done');

      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SidePanelRouteHost(
            key: key,
            type: SeedSidePanelType.persistent,
          ),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox &&
              widget.color == SeedColors.light.bgOverlay,
        ),
        findsNothing,
      );
      await tester.tap(find.text('Underlying action'));
      await tester.pump();
      expect(key.currentState!.underlyingTaps, 1);
      expect(find.text('Route panel'), findsOneWidget);
    });

    testWidgets('skips transition animations when disableAnimations is true',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(disableAnimations: true),
              child: child!,
            );
          },
          home: const _SidePanelRouteHost(),
        ),
      );
      await tester.tap(find.text('Open panel'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Route panel'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Route panel'), findsOneWidget);
    });

    testWidgets('forwards custom barrier color to the route panel',
        (WidgetTester tester) async {
      _setSurface(tester, const Size(1440, 900));
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SeedButton(
                    label: 'Open tinted',
                    variant: SeedButtonVariant.neutralSolid,
                    onPressed: () {
                      showSeedSidePanel<void>(
                        context: context,
                        title: 'Tinted panel',
                        body: const Text('Tinted body'),
                        barrierColor: const Color(0xFF102030),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open tinted'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == const Color(0xFF102030),
        ),
        findsOneWidget,
      );
    });

    testWidgets('validates direct content arguments',
        (WidgetTester tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        () => showSeedSidePanel<void>(context: capturedContext),
        throwsAssertionError,
      );
      expect(
        () => showSeedSidePanel<void>(
          context: capturedContext,
          body: const Text('A'),
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => showSeedSidePanel<void>(
          context: capturedContext,
          title: 'Title',
          footer: const SizedBox(),
          actions: const <Widget>[SizedBox()],
        ),
        throwsAssertionError,
      );
      expect(
        () => showSeedSidePanel<void>(
          context: capturedContext,
          title: 'Title',
          width: 0,
        ),
        throwsAssertionError,
      );
    });
  });
}
