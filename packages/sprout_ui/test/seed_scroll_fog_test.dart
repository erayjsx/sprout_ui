import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

Finder _shaderMasks() {
  return find.descendant(
    of: find.byType(SeedScrollFog),
    matching: find.byType(ShaderMask),
  );
}

ShaderMask _maskFor(WidgetTester tester, String direction) {
  return tester.widget<ShaderMask>(
    find.byKey(ValueKey<String>('seed_scroll_fog_mask_$direction')),
  );
}

void main() {
  group('SeedScrollFog', () {
    testWidgets('applies default top and bottom masks and source default size',
        (WidgetTester tester) async {
      expect(SeedScrollFog.defaultSize, 20);
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: const SizedBox(
                key: ValueKey<String>('scroll-content'),
                width: 300,
                height: 800,
              ),
            ),
          ),
        ),
      );
      final SeedScrollFog fog =
          tester.widget<SeedScrollFog>(find.byType(SeedScrollFog));
      expect(fog.size, 20);
      expect(
        fog.placement,
        const <SeedScrollFogPlacement>[
          SeedScrollFogPlacement.top,
          SeedScrollFogPlacement.bottom,
        ],
      );
      expect(fog.hideScrollBar, isFalse);
      expect(fog.scrollDirection, Axis.vertical);
      expect(_shaderMasks(), findsNWidgets(2));
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_top'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_bottom'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_left'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_right'),
        ),
        findsNothing,
      );
      for (final ShaderMask mask in tester.widgetList<ShaderMask>(
        _shaderMasks(),
      )) {
        expect(mask.blendMode, BlendMode.dstIn);
        expect(
          mask.shaderCallback(Rect.fromLTWH(0, 0, 300, 200)),
          isNotNull,
        );
      }
      final SingleChildScrollView scrollView =
          tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(SeedScrollFog),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(
        scrollView.padding,
        const EdgeInsets.symmetric(vertical: 20),
      );
    });

    testWidgets('supports placement combinations and deduplicates directions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 120,
            child: SeedScrollFog(
              scrollDirection: Axis.horizontal,
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.left,
                SeedScrollFogPlacement.right,
              ],
              child: const SizedBox(width: 900, height: 120),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(2));
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_left'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_right'),
        ),
        findsOneWidget,
      );
      expect(
        _maskFor(tester, 'left').shaderCallback(Rect.fromLTWH(0, 0, 300, 120)),
        isNotNull,
      );
      expect(
        _maskFor(tester, 'right').shaderCallback(Rect.fromLTWH(0, 0, 300, 120)),
        isNotNull,
      );

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.bottom,
                SeedScrollFogPlacement.left,
                SeedScrollFogPlacement.right,
              ],
              child: const SizedBox(width: 900, height: 900),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(4));
      for (final String direction in <String>[
        'top',
        'bottom',
        'left',
        'right',
      ]) {
        expect(
          _maskFor(tester, direction)
              .shaderCallback(Rect.fromLTWH(0, 0, 300, 200)),
          isNotNull,
        );
      }

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.bottom,
              ],
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(2));

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              key: const ValueKey<String>('empty-placement'),
              placement: const <SeedScrollFogPlacement>[],
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNothing);
    });

    testWidgets('supports size and directional sizes overrides',
        (WidgetTester tester) async {
      const SeedScrollFogSizes sizes = SeedScrollFogSizes(
        top: 100,
        bottom: 10,
        left: 50,
        right: 50,
      );
      expect(sizes.sizeFor(SeedScrollFogPlacement.top, 20), 100);
      expect(sizes.sizeFor(SeedScrollFogPlacement.bottom, 20), 10);
      expect(sizes.sizeFor(SeedScrollFogPlacement.left, 20), 50);
      expect(sizes.sizeFor(SeedScrollFogPlacement.right, 20), 50);
      const SeedScrollFogSizes partial = SeedScrollFogSizes(top: 40);
      expect(partial.sizeFor(SeedScrollFogPlacement.top, 20), 40);
      expect(partial.sizeFor(SeedScrollFogPlacement.bottom, 20), 20);
      expect(partial, isNot(sizes));
      expect(const SeedScrollFogSizes(top: 40), partial);
      expect(
        const SeedScrollFogSizes(top: 40).hashCode,
        partial.hashCode,
      );

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              size: 40,
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.bottom,
                SeedScrollFogPlacement.left,
                SeedScrollFogPlacement.right,
              ],
              child: const SizedBox(width: 900, height: 900),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(4));
      for (final (String direction, SeedScrollFogPlacement p)
          in <(String, SeedScrollFogPlacement)>[
        ('top', SeedScrollFogPlacement.top),
        ('bottom', SeedScrollFogPlacement.bottom),
        ('left', SeedScrollFogPlacement.left),
        ('right', SeedScrollFogPlacement.right),
      ]) {
        expect(
          _maskFor(tester, direction)
              .shaderCallback(Rect.fromLTWH(0, 0, 300, 200)),
          isNotNull,
          reason: p.name,
        );
      }

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              sizes: sizes,
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.bottom,
                SeedScrollFogPlacement.left,
                SeedScrollFogPlacement.right,
              ],
              child: const SizedBox(width: 900, height: 900),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(4));
      expect(
        _maskFor(tester, 'top').shaderCallback(Rect.fromLTWH(0, 0, 300, 200)),
        isNotNull,
      );

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              sizes: const SeedScrollFogSizes(top: 0),
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.top,
                SeedScrollFogPlacement.bottom,
              ],
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
        ),
      );
      expect(_shaderMasks(), findsNWidgets(1));
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_top'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('seed_scroll_fog_mask_bottom'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('scrolls vertical content with a controller',
        (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              controller: controller,
              child: const SizedBox(
                key: ValueKey<String>('vertical-content'),
                width: 300,
                height: 800,
              ),
            ),
          ),
        ),
      );
      expect(controller.offset, 0);
      await tester.drag(find.byType(SeedScrollFog), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey<String>('vertical-content')),
            )
            .dy,
        lessThan(tester.getTopLeft(find.byType(SeedScrollFog)).dy),
      );
    });

    testWidgets('scrolls horizontal content with a controller',
        (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 120,
            child: SeedScrollFog(
              controller: controller,
              scrollDirection: Axis.horizontal,
              placement: const <SeedScrollFogPlacement>[
                SeedScrollFogPlacement.left,
                SeedScrollFogPlacement.right,
              ],
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const SizedBox(
                key: ValueKey<String>('horizontal-content'),
                width: 900,
                height: 120,
              ),
            ),
          ),
        ),
      );
      expect(controller.offset, 0);
      await tester.drag(find.byType(SeedScrollFog), const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey<String>('horizontal-content')),
            )
            .dx,
        lessThan(tester.getTopLeft(find.byType(SeedScrollFog)).dx),
      );
    });

    testWidgets('toggles hideScrollBar through scroll configuration',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(SeedScrollFog),
          matching: find.byType(ScrollConfiguration),
        ),
        findsNothing,
      );

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              hideScrollBar: true,
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
          theme: SeedTheme.light().copyWith(platform: TargetPlatform.macOS),
        ),
      );
      final ScrollConfiguration configuration =
          tester.widget<ScrollConfiguration>(
        find.descendant(
          of: find.byType(SeedScrollFog),
          matching: find.byType(ScrollConfiguration),
        ),
      );
      final BuildContext context = tester.element(find.byType(SeedScrollFog));
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      const SizedBox scrollbarChild = SizedBox(
        key: ValueKey<String>('scrollbar-child'),
      );
      final Widget decorated = configuration.behavior.buildScrollbar(
        context,
        scrollbarChild,
        ScrollableDetails.vertical(controller: controller),
      );
      expect(identical(decorated, scrollbarChild), isTrue);
    });

    testWidgets('exposes optional semantics and forwards physics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: SeedScrollFog(
              physics: const NeverScrollableScrollPhysics(),
              semanticLabel: 'Scrollable content',
              child: const SizedBox(width: 300, height: 800),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Scrollable content'), findsOneWidget);
      final SingleChildScrollView scrollView =
          tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(SeedScrollFog),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(scrollView.physics, isA<NeverScrollableScrollPhysics>());
      handle.dispose();
    });
  });
}
