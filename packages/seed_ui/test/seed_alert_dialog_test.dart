import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  MediaQueryData? mediaQuery,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery ?? media,
          child: Scaffold(body: child),
        );
      },
    ),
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
  throw StateError('Alert dialog Material not found');
}

class _AlertDialogHost extends StatefulWidget {
  const _AlertDialogHost({
    super.key,
    this.barrierDismissible = false,
    this.closeOnEscape = true,
    this.skipAnimation = false,
    this.useBuilder = true,
  });

  final bool barrierDismissible;
  final bool closeOnEscape;
  final bool skipAnimation;
  final bool useBuilder;

  @override
  State<_AlertDialogHost> createState() => _AlertDialogHostState();
}

class _AlertDialogHostState extends State<_AlertDialogHost> {
  Future<String?>? result;

  void _open() {
    final Future<String?> future;
    if (widget.useBuilder) {
      future = showSeedAlertDialog<String>(
        context: context,
        barrierDismissible: widget.barrierDismissible,
        closeOnEscape: widget.closeOnEscape,
        skipAnimation: widget.skipAnimation,
        builder: (BuildContext dialogContext) {
          return SeedAlertDialog(
            title: 'Route alert',
            description: 'Route description',
            actions: <Widget>[
              SeedButton(
                label: 'Cancel',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () => Navigator.of(dialogContext).pop('cancel'),
              ),
              SeedButton(
                label: 'Confirm',
                variant: SeedButtonVariant.criticalSolid,
                onPressed: () => Navigator.of(dialogContext).pop('confirm'),
              ),
            ],
          );
        },
      );
    } else {
      future = showSeedAlertDialog<String>(
        context: context,
        barrierDismissible: widget.barrierDismissible,
        closeOnEscape: widget.closeOnEscape,
        skipAnimation: widget.skipAnimation,
        title: 'Direct alert',
        description: 'Direct description',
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
          label: 'Open alert',
          variant: SeedButtonVariant.neutralSolid,
          onPressed: _open,
        ),
      ),
    );
  }
}

void main() {
  group('SeedAlertDialog', () {
    testWidgets('renders source-backed surface, header, footer, and actions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Delete item',
            description: 'This action cannot be undone.',
            actions: <Widget>[
              SeedButton(
                label: 'Cancel',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {},
              ),
              SeedButton(
                label: 'Delete',
                variant: SeedButtonVariant.criticalSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.text('Delete item'), findsOneWidget);
      expect(find.text('This action cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);

      final Text title = tester.widget<Text>(find.text('Delete item'));
      expect(title.style?.fontSize, 22);
      expect(title.style?.height, closeTo(30 / 22, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      final Text description =
          tester.widget<Text>(find.text('This action cannot be undone.'));
      expect(description.style?.fontSize, 16);
      expect(description.style?.height, closeTo(22 / 16, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, SeedColors.light.fgNeutral);

      final Material material =
          _dialogMaterial(tester, find.text('Delete item'));
      expect(material.color, SeedColors.light.bgLayerFloating);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(20));
      expect(tester.getSize(find.byWidget(material)).width, 272);

      final Padding headerPadding = tester.widget<Padding>(
        find
            .ancestor(
                of: find.text('Delete item'), matching: find.byType(Padding))
            .first,
      );
      expect(
        headerPadding.padding,
        const EdgeInsets.fromLTRB(20, 20, 20, 0),
      );
      final Iterable<Padding> footerPaddings = tester.widgetList<Padding>(
        find.ancestor(
          of: find.text('Cancel'),
          matching: find.byType(Padding),
        ),
      );
      expect(
        footerPaddings.any(
          (Padding padding) =>
              padding.padding == const EdgeInsets.fromLTRB(20, 16, 20, 20),
        ),
        isTrue,
      );
      final Finder cancelSurface = find
          .ancestor(
            of: find.text('Cancel'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final Finder deleteSurface = find
          .ancestor(
            of: find.text('Delete'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(tester.getSize(cancelSurface).width, closeTo(112, 0.01));
      expect(tester.getSize(deleteSurface).width, closeTo(112, 0.01));
      expect(
        tester.getTopLeft(cancelSurface).dy,
        tester.getTopLeft(deleteSurface).dy,
      );
      final Semantics semantics = tester
          .widgetList<Semantics>(
            find.descendant(
              of: find.byType(SeedAlertDialog),
              matching: find.byType(Semantics),
            ),
          )
          .firstWhere(
            (Semantics item) =>
                item.properties.role == SemanticsRole.alertDialog,
          );
      expect(semantics.properties.role, SemanticsRole.alertDialog);
    });

    testWidgets('wraps two long actions into a vertical stack',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Wrapping',
            description: 'Long labels wrap vertically.',
            actions: <Widget>[
              SeedButton(
                label: 'Cancel',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {},
              ),
              SeedButton(
                label:
                    'A very long action label that does not fit beside cancel',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final Finder cancelSurface = find
          .ancestor(
            of: find.text('Cancel'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final Finder longSurface = find
          .ancestor(
            of: find.text(
                'A very long action label that does not fit beside cancel'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(tester.getSize(cancelSurface).width, closeTo(232, 0.01));
      expect(tester.getSize(longSurface).width, closeTo(232, 0.01));
      expect(
        tester.getTopLeft(longSurface).dy,
        greaterThan(tester.getBottomLeft(cancelSurface).dy),
      );
      expect(
        tester.getTopLeft(longSurface).dy -
            tester.getBottomLeft(cancelSurface).dy,
        closeTo(8, 0.01),
      );
    });

    testWidgets('supports explicit action layouts and custom footer',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Vertical',
            actionsLayout: SeedAlertDialogActionsLayout.vertical,
            actions: <Widget>[
              SeedButton(
                label: 'First',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {},
              ),
              SeedButton(
                label: 'Second',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final Finder first = find
          .ancestor(
            of: find.text('First'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final Finder second = find
          .ancestor(
            of: find.text('Second'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(
        tester.getTopLeft(second).dy,
        greaterThan(tester.getTopLeft(first).dy),
      );

      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Custom',
            child: const Text('Alert custom body'),
            footer: SeedButton(
              label: 'Only action',
              variant: SeedButtonVariant.brandSolid,
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.text('Alert custom body'), findsOneWidget);
      final Finder footerButton = find.byType(SeedPressSurface);
      expect(footerButton, findsOneWidget);
      expect(tester.getSize(footerButton).width, 232);
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Horizontal',
            actionsLayout: SeedAlertDialogActionsLayout.horizontal,
            actions: <Widget>[
              SeedButton(
                label: 'Left',
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {},
              ),
              SeedButton(
                label: 'Right',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final Finder left = find
          .ancestor(
            of: find.text('Left'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final Finder right = find
          .ancestor(
            of: find.text('Right'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(
        tester.getTopLeft(left).dy,
        tester.getTopLeft(right).dy,
      );
      expect(tester.getSize(left).width, closeTo(112, 0.01));
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Dark alert',
            description: 'Dark description',
            actions: <Widget>[
              SeedButton(
                label: 'Confirm',
                variant: SeedButtonVariant.neutralSolid,
                onPressed: () {},
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final Material material =
          _dialogMaterial(tester, find.text('Dark alert'));
      expect(material.color, SeedColors.dark.bgLayerFloating);
      expect(
        tester.widget<Text>(find.text('Dark alert')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        SeedColors.dark.fgNeutral,
      );
    });

    testWidgets('constrains height and scrolls long content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAlertDialog(
            title: 'Scrollable',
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
      expect(cardHeight, lessThanOrEqualTo(472));
      final Finder scrollView = find.descendant(
        of: find.byWidget(material),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollView, findsOneWidget);
      final double lineTopBefore = tester.getTopLeft(find.text('Line 1')).dy;
      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pump();
      final double lineTopAfter = tester.getTopLeft(find.text('Line 1')).dy;
      expect(lineTopAfter, lessThan(lineTopBefore));
    });

    testWidgets('applies compact width and safe area insets',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAlertDialog(
            title: 'Compact',
            description: 'Compact description',
          ),
          mediaQuery: const MediaQueryData(
            size: Size(300, 600),
            padding: EdgeInsets.only(left: 10, right: 20, top: 30, bottom: 40),
          ),
        ),
      );
      final Material material = _dialogMaterial(tester, find.text('Compact'));
      expect(
        tester.getSize(find.byWidget(material)).width,
        closeTo(300 - 30 - 64, 0.01),
      );
      final double maxHeight = mathMax(0, 600 - mathMax(30, 40) * 2 - 128);
      expect(
        tester.getSize(find.byWidget(material)).height,
        lessThanOrEqualTo(maxHeight),
      );
    });

    testWidgets('validates mutually exclusive arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedAlertDialog(
          title: 'Invalid',
          content: const Text('A'),
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedAlertDialog(
          title: 'Invalid',
          footer: const SizedBox(),
          actions: const <Widget>[SizedBox()],
        ),
        throwsAssertionError,
      );
    });
  });

  group('showSeedAlertDialog', () {
    testWidgets('opens with builder, returns action result, and blocks barrier',
        (WidgetTester tester) async {
      final GlobalKey<_AlertDialogHostState> key =
          GlobalKey<_AlertDialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _AlertDialogHost(key: key),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
      expect(find.text('Route description'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsNothing);
      expect(await key.currentState!.result, 'confirm');
    });

    testWidgets('supports barrier dismissal and direct content arguments',
        (WidgetTester tester) async {
      final GlobalKey<_AlertDialogHostState> key =
          GlobalKey<_AlertDialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _AlertDialogHost(
            key: key,
            barrierDismissible: true,
            useBuilder: false,
          ),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();
      expect(find.text('Direct alert'), findsOneWidget);
      expect(find.text('Direct description'), findsOneWidget);
      await tester.tap(find.text('Direct confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Direct alert'), findsNothing);
      expect(await key.currentState!.result, 'direct');

      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();
      expect(find.text('Direct alert'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Direct alert'), findsNothing);
    });

    testWidgets('respects closeOnEscape and skipAnimation',
        (WidgetTester tester) async {
      final GlobalKey<_AlertDialogHostState> key =
          GlobalKey<_AlertDialogHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _AlertDialogHost(
            key: key,
            closeOnEscape: false,
          ),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey<String>('escape-enabled'),
          theme: SeedTheme.light(),
          home: _AlertDialogHost(
            key: key,
            closeOnEscape: true,
          ),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey<String>('skip-animation'),
          theme: SeedTheme.light(),
          home: _AlertDialogHost(
            key: key,
            skipAnimation: true,
          ),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Route alert'), findsOneWidget);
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
          home: const _AlertDialogHost(),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Route alert'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Route alert'), findsOneWidget);
    });
  });
}

double mathMax(double a, double b) => a > b ? a : b;
