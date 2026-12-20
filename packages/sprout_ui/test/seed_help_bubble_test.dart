import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _anchorKey = ValueKey<String>('help_anchor');

Widget _host(
  Widget child, {
  ThemeData? theme,
  MediaQueryData? mediaQuery,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery ??
              media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

Widget _anchor({double size = 40}) {
  return SizedBox(
    key: _anchorKey,
    width: size,
    height: size,
    child: const Center(child: Text('?')),
  );
}

Material _bubbleMaterial(WidgetTester tester, String title) {
  final Iterable<Material> materials = tester.widgetList<Material>(
    find.ancestor(of: find.text(title), matching: find.byType(Material)),
  );
  for (final Material material in materials) {
    if (material.shape is RoundedRectangleBorder) {
      return material;
    }
  }
  throw StateError('Help bubble Material not found');
}

void main() {
  group('SeedHelpBubble', () {
    testWidgets('renders source-backed surface, title, description, close',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      int closeCalls = 0;
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            defaultOpen: true,
            showCloseButton: true,
            title: 'Help title',
            description: 'Help description',
            onOpenChange: changes.add,
            onClose: () => closeCalls++,
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Help title'), findsOneWidget);
      expect(find.text('Help description'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      final Text title = tester.widget<Text>(find.text('Help title'));
      expect(title.style?.fontSize, 13);
      expect(title.style?.height, closeTo(18 / 13, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgOnNeutralSolid);
      final Text description =
          tester.widget<Text>(find.text('Help description'));
      expect(description.style?.fontSize, 13);
      expect(description.style?.height, closeTo(18 / 13, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, SeedColors.light.fgOnNeutralSolid);

      final Material material = _bubbleMaterial(tester, 'Help title');
      expect(material.color, SeedColors.light.bgNeutralSolid);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(12));

      final Iterable<Padding> paddings = tester.widgetList<Padding>(
        find.ancestor(
          of: find.text('Help title'),
          matching: find.byType(Padding),
        ),
      );
      expect(
        paddings.any(
          (Padding padding) =>
              padding.padding == const EdgeInsets.fromLTRB(12, 10, 30, 10),
        ),
        isTrue,
      );
      final Finder closeFinder = find
          .ancestor(
            of: find.byIcon(Icons.close),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(tester.getSize(closeFinder), const Size(38, 38));
      final SeedPressSurface closeSurface =
          tester.widget<SeedPressSurface>(closeFinder);
      expect(closeSurface.backgroundColor, SeedColors.light.bgTransparent);
      expect(
          closeSurface.pressedBackgroundColor, SeedColors.light.bgTransparent);
      expect(closeSurface.borderRadius, BorderRadius.circular(12));
      expect(closeSurface.isButton, isTrue);
      final Icon closeIcon = tester.widget<Icon>(find.byIcon(Icons.close));
      expect(closeIcon.size, 14);
      expect(closeIcon.color, SeedColors.light.fgOnNeutralSolid);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Help title'), findsNothing);
      expect(changes, <bool>[false]);
      expect(closeCalls, 1);
    });

    testWidgets('uses source metrics without close button and custom content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            open: true,
            title: 'Title only',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title only'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      final Iterable<Padding> paddings = tester.widgetList<Padding>(
        find.ancestor(
          of: find.text('Title only'),
          matching: find.byType(Padding),
        ),
      );
      expect(
        paddings.any(
          (Padding padding) =>
              padding.padding == const EdgeInsets.fromLTRB(12, 10, 12, 10),
        ),
        isTrue,
      );
      final Material material = _bubbleMaterial(tester, 'Title only');
      expect(tester.getSize(find.byWidget(material)).height, 38);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('custom-content'),
            open: true,
            title: 'With content',
            content: const Text('Custom content'),
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Custom content'), findsOneWidget);
    });

    testWidgets('keeps the close button target height for empty content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            open: true,
            showCloseButton: true,
            content: const SizedBox.shrink(),
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Material material =
          tester.widgetList<Material>(find.byType(Material)).firstWhere(
                (Material item) =>
                    item.shape is RoundedRectangleBorder &&
                    item.color == SeedColors.light.bgNeutralSolid,
              );
      expect(tester.getSize(find.byWidget(material)).height, 38);
      final Finder closeFinder = find
          .ancestor(
            of: find.byIcon(Icons.close),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(tester.getSize(closeFinder), const Size(38, 38));
      expect(
        tester.getRect(closeFinder).top,
        closeTo(tester.getRect(find.byWidget(material)).top, 0.01),
      );
    });

    testWidgets('activates the trigger from the keyboard',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            title: 'Keyboard tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Keyboard tip'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text('Keyboard tip'), findsNothing);
    });

    testWidgets('places bubble on each side and alignment',
        (WidgetTester tester) async {
      Future<Rect> measure(SeedHelpBubblePlacement placement) async {
        await tester.pumpWidget(
          _host(
            SeedHelpBubble(
              key: ValueKey<SeedHelpBubblePlacement>(placement),
              open: true,
              placement: placement,
              title: 'Tip',
              child: _anchor(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final Material material = _bubbleMaterial(tester, 'Tip');
        return tester.getRect(find.byWidget(material));
      }

      await tester.pumpWidget(_host(_anchor()));
      final Rect anchor = tester.getRect(find.byKey(_anchorKey));
      final Rect bottom = await measure(SeedHelpBubblePlacement.bottom);
      expect(bottom.top, closeTo(anchor.bottom + 12, 0.01));
      expect(bottom.center.dx, closeTo(anchor.center.dx, 0.01));

      final Rect top = await measure(SeedHelpBubblePlacement.top);
      expect(top.bottom, closeTo(anchor.top - 12, 0.01));
      expect(top.center.dx, closeTo(anchor.center.dx, 0.01));

      final Rect topStart = await measure(SeedHelpBubblePlacement.topStart);
      expect(topStart.left, closeTo(anchor.left, 0.01));

      final Rect bottomEnd = await measure(SeedHelpBubblePlacement.bottomEnd);
      expect(bottomEnd.right, closeTo(anchor.right, 0.01));

      final Rect right = await measure(SeedHelpBubblePlacement.right);
      expect(right.left, closeTo(anchor.right + 12, 0.01));
      expect(right.center.dy, closeTo(anchor.center.dy, 0.01));

      final Rect left = await measure(SeedHelpBubblePlacement.left);
      expect(left.right, closeTo(anchor.left - 12, 0.01));
      expect(left.center.dy, closeTo(anchor.center.dy, 0.01));

      final Rect rightStart = await measure(SeedHelpBubblePlacement.rightStart);
      expect(rightStart.top, closeTo(anchor.top, 0.01));
      expect(rightStart.left, closeTo(anchor.right + 12, 0.01));

      final Rect leftEnd = await measure(SeedHelpBubblePlacement.leftEnd);
      expect(leftEnd.bottom, closeTo(anchor.bottom, 0.01));
      expect(leftEnd.right, closeTo(anchor.left - 12, 0.01));
    });

    testWidgets('flips at viewport edges unless flip is false',
        (WidgetTester tester) async {
      Future<Rect> measure({required bool flip}) async {
        await tester.pumpWidget(
          _host(
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SeedHelpBubble(
                  key: ValueKey<bool>(flip),
                  open: true,
                  flip: flip,
                  placement: SeedHelpBubblePlacement.top,
                  title: 'Flip tip',
                  description: 'Bubble text',
                  child: _anchor(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final Material material = _bubbleMaterial(tester, 'Flip tip');
        return tester.getRect(find.byWidget(material));
      }

      final Rect flipped = await measure(flip: true);
      final Rect anchor = tester.getRect(find.byKey(_anchorKey));
      expect(flipped.top, closeTo(anchor.bottom + 12, 0.01));
      final Rect notFlipped = await measure(flip: false);
      expect(notFlipped.top, closeTo(16, 0.01));
    });

    testWidgets('respects max width and viewport overflow padding',
        (WidgetTester tester) async {
      const String longTitle =
          'This is a long help bubble title that wraps across multiple lines';
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            open: true,
            title: longTitle,
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Material material = _bubbleMaterial(tester, longTitle);
      expect(tester.getSize(find.byWidget(material)).width, 280);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('custom-width'),
            open: true,
            title: longTitle,
            maxWidth: 200,
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      material = _bubbleMaterial(tester, longTitle);
      expect(tester.getSize(find.byWidget(material)).width, 200);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('narrow'),
            open: true,
            title: longTitle,
            child: _anchor(),
          ),
          mediaQuery: const MediaQueryData(size: Size(300, 600)),
        ),
      );
      await tester.pumpAndSettle();
      material = _bubbleMaterial(tester, longTitle);
      expect(
        tester.getSize(find.byWidget(material)).width,
        closeTo(300 - 32, 0.01),
      );
    });

    testWidgets('toggles from trigger and reports open changes',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            title: 'Trigger tip',
            onOpenChange: changes.add,
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Trigger tip'), findsNothing);
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Trigger tip'), findsOneWidget);
      expect(changes, <bool>[true]);
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Trigger tip'), findsNothing);
      expect(changes, <bool>[true, false]);
    });

    testWidgets('supports anchor mode, controlled state, and controller',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            open: true,
            trigger: false,
            title: 'Anchor tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Anchor tip'), findsOneWidget);
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Anchor tip'), findsOneWidget);

      bool controlled = false;
      late StateSetter setHostState;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setHostState = setState;
              return SeedHelpBubble(
                key: const ValueKey<String>('controlled'),
                open: controlled,
                showCloseButton: true,
                title: 'Controlled tip',
                onOpenChange: (bool next) {
                  setHostState(() => controlled = next);
                },
                child: _anchor(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Controlled tip'), findsNothing);
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Controlled tip'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Controlled tip'), findsNothing);
      expect(controlled, isFalse);

      final SeedHelpBubbleController controller = SeedHelpBubbleController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('controller'),
            controller: controller,
            title: 'Controller tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Controller tip'), findsNothing);
      controller.show();
      await tester.pumpAndSettle();
      expect(find.text('Controller tip'), findsOneWidget);
      expect(controller.isOpen, isTrue);
      controller.toggle();
      await tester.pumpAndSettle();
      expect(find.text('Controller tip'), findsNothing);
      controller.toggle();
      await tester.pumpAndSettle();
      expect(find.text('Controller tip'), findsOneWidget);
      controller.hide();
      await tester.pumpAndSettle();
      expect(find.text('Controller tip'), findsNothing);
    });

    testWidgets('handles outside taps and escape dismissal options',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            defaultOpen: true,
            title: 'Outside tip',
            onOpenChange: changes.add,
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Outside tip'), findsOneWidget);
      await tester.tapAt(const Offset(12, 560));
      await tester.pumpAndSettle();
      expect(find.text('Outside tip'), findsNothing);
      expect(changes, <bool>[false]);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('no-outside'),
            defaultOpen: true,
            closeOnInteractOutside: false,
            closeOnEscape: false,
            showCloseButton: true,
            title: 'Pinned tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pinned tip'), findsOneWidget);
      await tester.tapAt(const Offset(12, 560));
      await tester.pumpAndSettle();
      expect(find.text('Pinned tip'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Pinned tip'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Pinned tip'), findsNothing);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('escape'),
            defaultOpen: true,
            title: 'Escape tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Escape tip'), findsNothing);
    });

    testWidgets('supports autoFocus and preserves focus by default',
        (WidgetTester tester) async {
      final FocusNode fieldFocus = FocusNode();
      addTearDown(fieldFocus.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(focusNode: fieldFocus, autofocus: true),
              SeedHelpBubble(
                defaultOpen: true,
                showCloseButton: true,
                title: 'Default focus',
                child: _anchor(),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Default focus'), findsOneWidget);
      expect(fieldFocus.hasFocus, isTrue);

      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            key: const ValueKey<String>('auto-focus'),
            defaultOpen: true,
            autoFocus: true,
            showCloseButton: true,
            title: 'Auto focus',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Auto focus'), findsOneWidget);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        'SeedHelpBubble',
      );
    });

    testWidgets('exposes dialog and trigger semantics',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            title: 'Semantic tip',
            child: _anchor(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Semantics? triggerSemantics;
      for (final Semantics semanticsWidget in tester.widgetList<Semantics>(
        find.ancestor(
          of: find.byKey(_anchorKey),
          matching: find.byType(Semantics),
        ),
      )) {
        if (semanticsWidget.properties.expanded != null) {
          triggerSemantics = semanticsWidget;
          break;
        }
      }
      expect(triggerSemantics, isNotNull);
      expect(triggerSemantics!.properties.expanded, isFalse);
      expect(triggerSemantics.properties.button, isTrue);
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<Semantics>(
              find.ancestor(
                of: find.byKey(_anchorKey),
                matching: find.byType(Semantics),
              ),
            )
            .any((Semantics item) => item.properties.expanded == true),
        isTrue,
      );
      final Iterable<Semantics> dialogSemantics = tester.widgetList<Semantics>(
        find.byType(Semantics),
      );
      expect(
        dialogSemantics.any(
          (Semantics item) => item.properties.role == SemanticsRole.dialog,
        ),
        isTrue,
      );
      semantics.dispose();
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            defaultOpen: true,
            showCloseButton: true,
            title: 'Dark tip',
            description: 'Dark description',
            child: _anchor(),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final Material material = _bubbleMaterial(tester, 'Dark tip');
      expect(material.color, SeedColors.dark.bgNeutralSolid);
      expect(
        tester.widget<Text>(find.text('Dark tip')).style?.color,
        SeedColors.dark.fgOnNeutralSolid,
      );
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        SeedColors.dark.fgOnNeutralSolid,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.close)).color,
        SeedColors.dark.fgOnNeutralSolid,
      );
    });

    testWidgets('skips animations when disableAnimations is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedHelpBubble(
            defaultOpen: true,
            showCloseButton: true,
            title: 'Reduced motion',
            child: _anchor(),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Reduced motion'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(find.text('Reduced motion'), findsNothing);
    });

    testWidgets('validates required content and state arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedHelpBubble(child: _anchor()),
        throwsAssertionError,
      );
      expect(
        () => SeedHelpBubble(
          open: true,
          controller: SeedHelpBubbleController(),
          title: 'Invalid',
          child: _anchor(),
        ),
        throwsAssertionError,
      );
    });
  });
}
