import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(body: child),
  );
}

Material _dialogMaterial(WidgetTester tester, Finder content) {
  final Iterable<Material> materials = tester.widgetList<Material>(
    find.ancestor(of: content, matching: find.byType(Material)),
  );
  for (final Material material in materials) {
    if (material.shape is RoundedRectangleBorder) {
      return material;
    }
  }
  throw StateError('Dialog Material not found');
}

class _DialogHost extends StatefulWidget {
  const _DialogHost({
    super.key,
    this.useBuilder = true,
    this.barrierDismissible = true,
  });

  final bool useBuilder;
  final bool barrierDismissible;

  @override
  State<_DialogHost> createState() => _DialogHostState();
}

class _DialogHostState extends State<_DialogHost> {
  Future<String?>? result;

  void _open() {
    final Future<String?> future;
    if (widget.useBuilder) {
      future = showSeedDialog<String>(
        context: context,
        barrierDismissible: widget.barrierDismissible,
        builder: (BuildContext dialogContext) {
          return SeedDialog(
            title: 'Route dialog',
            description: 'Route description',
            showCloseButton: true,
            content: const Text('Route body'),
            actions: <Widget>[
              SeedButton(
                label: 'Cancel',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () => Navigator.of(dialogContext).pop('cancel'),
              ),
              SeedButton(
                label: 'Confirm',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () => Navigator.of(dialogContext).pop('confirm'),
              ),
            ],
          );
        },
      );
    } else {
      future = showSeedDialog<String>(
        context: context,
        barrierDismissible: widget.barrierDismissible,
        title: 'Direct dialog',
        description: 'Direct description',
        content: const Text('Direct body'),
        showCloseButton: true,
        actions: <Widget>[
          Builder(
            builder: (BuildContext actionContext) {
              return SeedButton(
                label: 'Direct confirm',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () => Navigator.of(actionContext).pop('direct'),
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
      body: Center(
        child: SeedButton(
          label: 'Open dialog',
          variant: SeedButtonVariant.neutralSolid,
          onPressed: _open,
        ),
      ),
    );
  }
}

void main() {
  group('SeedDialog', () {
    testWidgets('renders source-backed surface, header, body, and actions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDialog(
            title: 'Dialog title',
            description: 'Dialog description',
            content: const Text('Dialog body'),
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
      expect(find.text('Dialog title'), findsOneWidget);
      expect(find.text('Dialog description'), findsOneWidget);
      expect(find.text('Dialog body'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);

      final Text title = tester.widget<Text>(find.text('Dialog title'));
      expect(title.style?.fontSize, 22);
      expect(title.style?.height, closeTo(30 / 22, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      final Text description =
          tester.widget<Text>(find.text('Dialog description'));
      expect(description.style?.fontSize, 16);
      expect(description.style?.height, closeTo(22 / 16, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, SeedColors.light.fgNeutralMuted);

      final Material material =
          _dialogMaterial(tester, find.text('Dialog title'));
      expect(material.color, SeedColors.light.bgLayerFloating);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(20));
      expect(tester.getSize(find.byWidget(material)).width, 480);
      expect(tester.getSize(find.byWidget(material)).height,
          lessThanOrEqualTo(480));

      final Padding headerPadding = tester.widget<Padding>(
        find
            .ancestor(
                of: find.text('Dialog title'), matching: find.byType(Padding))
            .first,
      );
      expect(
        headerPadding.padding,
        const EdgeInsets.only(left: 24, top: 24, right: 24, bottom: 16),
      );
    });

    testWidgets('supports child alias and custom footer widget',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDialog(
            title: 'Alias',
            child: const Text('Body via child'),
            footer: SeedButton(
              label: 'Only action',
              variant: SeedButtonVariant.brandSolid,
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.text('Body via child'), findsOneWidget);
      expect(find.text('Only action'), findsOneWidget);
      final Finder footerButton = find.byType(SeedPressSurface);
      expect(footerButton, findsOneWidget);
      expect(tester.getSize(footerButton).width, 432);
    });

    testWidgets('supports large size and compact responsive width',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(size: Size(1024, 768)),
            child: const SeedDialog(
              title: 'Large',
              size: SeedDialogSize.large,
              content: Text('Large body'),
            ),
          ),
        ),
      );
      Material material = _dialogMaterial(tester, find.text('Large'));
      expect(tester.getSize(find.byWidget(material)).width, 800);

      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: const SeedDialog(
              title: 'Compact',
              content: Text('Compact body'),
            ),
          ),
        ),
      );
      material = _dialogMaterial(tester, find.text('Compact'));
      expect(tester.getSize(find.byWidget(material)).width, closeTo(351, 0.01));
    });

    testWidgets('renders close button with source metrics and callback',
        (WidgetTester tester) async {
      int closed = 0;
      await tester.pumpWidget(
        _host(
          SeedDialog(
            title: 'Close',
            showCloseButton: true,
            onClose: () => closed++,
            content: const Text('Close body'),
          ),
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
      final Padding headerPadding = tester.widget<Padding>(
        find
            .ancestor(of: find.text('Close'), matching: find.byType(Padding))
            .first,
      );
      expect(
        headerPadding.padding,
        const EdgeInsets.only(left: 24, top: 24, right: 52, bottom: 16),
      );
      final Finder closeSurfaceFinder = find
          .ancestor(
            of: find.byIcon(Icons.close),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(closeSurfaceFinder);
      expect(surface.backgroundColor, SeedColors.light.bgTransparent);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(12));
      expect(tester.getSize(closeSurfaceFinder), const Size(52, 52));
      final Icon icon = tester.widget<Icon>(find.byIcon(Icons.close));
      expect(icon.size, 22);
      expect(icon.color, SeedColors.light.fgNeutralSubtle);
      final InkWell inkWell = tester.widget<InkWell>(
        find.descendant(of: closeSurfaceFinder, matching: find.byType(InkWell)),
      );
      expect(inkWell.splashFactory, same(NoSplash.splashFactory));
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(closed, 1);
    });

    testWidgets('keeps header and footer fixed while long body scrolls',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDialog(
            title: 'Scrollable',
            description: 'Long body dialog',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(
                40,
                (int index) => Text('Line ${index + 1}'),
              ),
            ),
            actions: <Widget>[
              SeedButton(
                label: 'Done',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final Material material =
          _dialogMaterial(tester, find.text('Scrollable'));
      final double cardHeight = tester.getSize(find.byWidget(material)).height;
      expect(cardHeight, lessThanOrEqualTo(480));
      final Finder scrollView = find.descendant(
        of: find.byWidget(material),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollView, findsOneWidget);
      final double titleTopBefore =
          tester.getTopLeft(find.text('Scrollable')).dy;
      final double lineTopBefore = tester.getTopLeft(find.text('Line 1')).dy;
      final double doneTopBefore = tester.getTopLeft(find.text('Done')).dy;
      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pump();
      final double titleTopAfter =
          tester.getTopLeft(find.text('Scrollable')).dy;
      final double lineTopAfter = tester.getTopLeft(find.text('Line 1')).dy;
      final double doneTopAfter = tester.getTopLeft(find.text('Done')).dy;
      expect(titleTopAfter, titleTopBefore);
      expect(doneTopAfter, doneTopBefore);
      expect(lineTopAfter, lessThan(lineTopBefore));
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedDialog(
            title: 'Dark dialog',
            description: 'Dark description',
            showCloseButton: true,
            content: Text('Dark body'),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final Material material =
          _dialogMaterial(tester, find.text('Dark dialog'));
      expect(material.color, SeedColors.dark.bgLayerFloating);
      expect(
        tester.widget<Text>(find.text('Dark dialog')).style?.color,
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
    });

    testWidgets('validates mutually exclusive content and footer arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedDialog(
          title: 'Invalid',
          content: const Text('A'),
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedDialog(
          title: 'Invalid',
          footer: const SizedBox(),
          actions: const <Widget>[SizedBox()],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('applies overflow body padding and horizontal safe width',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDialog(
            title: 'Long',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(
                40,
                (int index) => Text('Body line ${index + 1}'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final SingleChildScrollView scrollView = tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(
        scrollView.padding,
        const EdgeInsets.fromLTRB(24, 0, 24, 48),
      );
      await tester.pumpWidget(
        _host(
          const SeedDialog(
            title: 'Short',
            content: Text('Body'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final SingleChildScrollView shortScroll = tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(
        shortScroll.padding,
        const EdgeInsets.fromLTRB(24, 0, 24, 0),
      );
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(left: 30, right: 10),
            ),
            child: const SeedDialog(
              title: 'Safe',
              content: Text('Safe body'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Material material = _dialogMaterial(tester, find.text('Safe'));
      expect(
        tester.getSize(find.byWidget(material)).width,
        closeTo((390 - 40) * 0.9, 0.01),
      );
    });

    testWidgets('reserves header spacing for headerless close button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedDialog(
            showCloseButton: true,
            content: Text('Headerless body'),
          ),
        ),
      );
      final Material material =
          _dialogMaterial(tester, find.text('Headerless body'));
      final Rect materialRect = tester.getRect(find.byWidget(material));
      final Rect bodyRect = tester.getRect(find.text('Headerless body'));
      expect(bodyRect.top - materialRect.top, closeTo(40, 0.01));
    });
  });

  group('showSeedDialog', () {
    testWidgets('opens with builder, returns action result, and closes',
        (WidgetTester tester) async {
      final GlobalKey<_DialogHostState> key = GlobalKey<_DialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _DialogHost(key: key),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsOneWidget);
      expect(find.text('Route description'), findsOneWidget);
      expect(find.text('Route body'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsNothing);
      expect(await key.currentState!.result, 'confirm');
    });

    testWidgets('dismisses by barrier tap and respects barrierDismissible',
        (WidgetTester tester) async {
      final GlobalKey<_DialogHostState> key = GlobalKey<_DialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _DialogHost(key: key),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsNothing);
      expect(await key.currentState!.result, isNull);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey<String>('non-dismissible'),
          theme: SeedTheme.light(),
          home: _DialogHost(
            key: key,
            barrierDismissible: false,
          ),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsNothing);
    });

    testWidgets('supports direct content arguments without builder',
        (WidgetTester tester) async {
      final GlobalKey<_DialogHostState> key = GlobalKey<_DialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _DialogHost(
            key: key,
            useBuilder: false,
          ),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Direct dialog'), findsOneWidget);
      expect(find.text('Direct description'), findsOneWidget);
      expect(find.text('Direct body'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.text('Direct confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Direct dialog'), findsNothing);
      expect(await key.currentState!.result, 'direct');
    });

    testWidgets('skips transition animations when disableAnimations is true',
        (WidgetTester tester) async {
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
          home: const _DialogHost(),
        ),
      );
      await tester.tap(find.text('Open dialog'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Route dialog'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Route dialog'), findsOneWidget);
    });
  });
}
