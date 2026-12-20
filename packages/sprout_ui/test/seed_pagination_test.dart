import 'dart:ui' show PointerDeviceKind, SemanticsRole;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  double? width,
  bool disableAnimations = false,
}) {
  final Key hostKey = UniqueKey();
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            size: width == null ? media.size : Size(width, media.size.height),
            disableAnimations: disableAnimations,
          ),
          child: Scaffold(
            body: Center(
              child: KeyedSubtree(key: hostKey, child: child),
            ),
          ),
        );
      },
    ),
  );
}

Finder _itemFinder(String label) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is SeedPaginationPageItem && widget.label == label,
  );
}

SeedPaginationPageItem _pageItem(WidgetTester tester, String label) {
  return tester.widget<SeedPaginationPageItem>(_itemFinder(label));
}

SeedPressSurface _itemSurface(WidgetTester tester, String label) {
  return tester.widget<SeedPressSurface>(
    find
        .descendant(
            of: _itemFinder(label), matching: find.byType(SeedPressSurface))
        .first,
  );
}

Text _itemText(WidgetTester tester, String label) {
  return tester.widget<Text>(
    find.descendant(of: _itemFinder(label), matching: find.text(label)),
  );
}

Finder _buttonFinder(String semanticLabel) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is SeedPaginationButton && widget.semanticLabel == semanticLabel,
  );
}

SeedPressSurface _buttonSurface(WidgetTester tester, String semanticLabel) {
  return tester.widget<SeedPressSurface>(
    find
        .descendant(
          of: _buttonFinder(semanticLabel),
          matching: find.byType(SeedPressSurface),
        )
        .first,
  );
}

IconThemeData _iconTheme(WidgetTester tester, IconData icon) {
  final Finder ancestor = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(ancestor).data;
}

Semantics? _rootSemantics(WidgetTester tester, String label) {
  for (final Semantics semantics in tester.widgetList<Semantics>(
    find.byType(Semantics),
  )) {
    if (semantics.properties.label == label) {
      return semantics;
    }
  }
  return null;
}

bool _hasFocusRing(WidgetTester tester, Finder scope) {
  return tester
      .widgetList<CustomPaint>(
        find.descendant(of: scope, matching: find.byType(CustomPaint)),
      )
      .any(
        (CustomPaint paint) =>
            paint.foregroundPainter != null &&
            paint.foregroundPainter.runtimeType
                .toString()
                .contains('SeedFocusRingPainter'),
      );
}

void main() {
  group('SeedPagination', () {
    testWidgets('renders source defaults for the first page',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedPagination(totalPages: 10)));
      final SeedColors colors = SeedColors.light;

      expect(find.byType(SeedPaginationPageItem), findsNWidgets(6));
      for (final String label in <String>['1', '2', '3', '4', '5', '10']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('6'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.more_horiz)), const Size(16, 16));
      expect(_buttonFinder('다음 페이지'), findsOneWidget);
      expect(_buttonFinder('이전 페이지'), findsNothing);
      expect(tester.getSize(find.byType(SeedPagination)), const Size(360, 40));

      final SeedPaginationPageItem selected = _pageItem(tester, '1');
      expect(selected.selected, isTrue);
      final SeedPressSurface selectedSurface = _itemSurface(tester, '1');
      expect(selectedSurface.backgroundColor, colors.bgNeutralSolid);
      expect(
        selectedSurface.pressedBackgroundColor,
        colors.bgNeutralSolidPressed,
      );
      expect(selectedSurface.borderRadius, BorderRadius.circular(8));
      expect(selectedSurface.padding, EdgeInsets.zero);
      expect(selectedSurface.semanticLabel, '1페이지');
      expect(selectedSurface.isButton, isTrue);
      expect(selectedSurface.enabled, isTrue);
      final Text selectedText = _itemText(tester, '1');
      expect(selectedText.style?.fontSize, 14);
      expect(selectedText.style?.height, closeTo(19 / 14, 0.000001));
      expect(selectedText.style?.fontWeight, FontWeight.w700);
      expect(selectedText.style?.color, colors.fgOnNeutralSolid);
      expect(
        tester.getSize(_itemFinder('1')),
        const Size(40, 40),
      );

      final SeedPaginationPageItem unselected = _pageItem(tester, '2');
      expect(unselected.selected, isFalse);
      final SeedPressSurface unselectedSurface = _itemSurface(tester, '2');
      expect(unselectedSurface.backgroundColor, colors.bgTransparent);
      expect(
        unselectedSurface.pressedBackgroundColor,
        colors.bgTransparentPressed,
      );
      expect(unselectedSurface.semanticLabel, '2페이지');
      expect(_itemText(tester, '2').style?.color, colors.fgNeutral);

      final SeedPressSurface nextSurface = _buttonSurface(tester, '다음 페이지');
      expect(nextSurface.backgroundColor, colors.bgTransparent);
      expect(
        nextSurface.pressedBackgroundColor,
        colors.bgTransparentPressed,
      );
      expect(nextSurface.borderRadius, BorderRadius.circular(8));
      expect(nextSurface.padding, EdgeInsets.zero);
      expect(nextSurface.isButton, isTrue);
      expect(nextSurface.enabled, isTrue);
      final IconThemeData nextIconTheme =
          _iconTheme(tester, Icons.chevron_right);
      expect(nextIconTheme.color, colors.fgNeutral);
      expect(nextIconTheme.size, 16);
      expect(
        tester.getSize(_buttonFinder('다음 페이지')),
        const Size(40, 40),
      );

      final Semantics? semantics = _rootSemantics(tester, '페이지 탐색');
      expect(semantics, isNotNull);
    });

    testWidgets('shows ellipsis pattern for middle pages and navigates',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            defaultPage: 5,
            onPageChange: changes.add,
          ),
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(5));
      for (final String label in <String>['1', '4', '5', '6', '10']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('2'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsNWidgets(2));
      expect(_buttonFinder('이전 페이지'), findsOneWidget);
      expect(_buttonFinder('다음 페이지'), findsOneWidget);
      expect(_pageItem(tester, '5').selected, isTrue);
      expect(tester.getSize(find.byType(SeedPagination)), const Size(360, 40));

      await tester.tap(_buttonFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(changes, <int>[6]);
      expect(_pageItem(tester, '6').selected, isTrue);
      for (final String label in <String>['5', '6', '7']) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(_itemFinder('7'));
      await tester.pumpAndSettle();
      expect(changes, <int>[6, 7]);
      expect(_pageItem(tester, '7').selected, isTrue);
      for (final String label in <String>['1', '6', '7', '8', '9', '10']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);

      await tester.tap(_itemFinder('7'));
      await tester.pumpAndSettle();
      expect(changes, <int>[6, 7]);

      await tester.tap(_buttonFinder('이전 페이지'));
      await tester.pumpAndSettle();
      expect(changes, <int>[6, 7, 6]);
    });

    testWidgets('supports controlled page without mutating display',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            page: 4,
            defaultPage: 8,
            onPageChange: changes.add,
          ),
        ),
      );
      expect(_pageItem(tester, '4').selected, isTrue);
      expect(find.text('8'), findsNothing);

      await tester.tap(_buttonFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(changes, <int>[5]);
      expect(_pageItem(tester, '4').selected, isTrue);

      await tester.tap(_itemFinder('5'));
      await tester.pumpAndSettle();
      expect(changes, <int>[5, 5]);

      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            page: 5,
            onPageChange: changes.add,
          ),
        ),
      );
      expect(_pageItem(tester, '5').selected, isTrue);
    });

    testWidgets(
        'disabled pagination blocks interaction and uses disabled colors',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            defaultPage: 5,
            disabled: true,
            onPageChange: changes.add,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface selectedSurface = _itemSurface(tester, '5');
      expect(selectedSurface.enabled, isFalse);
      expect(selectedSurface.onTap, isNull);
      expect(selectedSurface.backgroundColor, colors.bgDisabled);
      expect(selectedSurface.cursor, SystemMouseCursors.forbidden);
      expect(_itemText(tester, '5').style?.color, colors.fgDisabled);
      expect(_pageItem(tester, '5').enabled, isFalse);

      final SeedPressSurface unselectedSurface = _itemSurface(tester, '4');
      expect(unselectedSurface.backgroundColor, colors.bgTransparent);
      expect(unselectedSurface.enabled, isFalse);
      expect(_itemText(tester, '4').style?.color, colors.fgDisabled);

      final SeedPressSurface previousSurface = _buttonSurface(tester, '이전 페이지');
      expect(previousSurface.enabled, isFalse);
      expect(previousSurface.onTap, isNull);
      expect(_iconTheme(tester, Icons.chevron_left).color, colors.fgDisabled);
      final SeedPressSurface nextSurface = _buttonSurface(tester, '다음 페이지');
      expect(nextSurface.enabled, isFalse);
      expect(nextSurface.cursor, SystemMouseCursors.forbidden);
      final Semantics? semantics = _rootSemantics(tester, '페이지 탐색');
      expect(semantics, isNotNull);
      expect(semantics!.properties.enabled, isFalse);

      await tester.tap(_itemFinder('5'), warnIfMissed: false);
      await tester.tap(_buttonFinder('다음 페이지'), warnIfMissed: false);
      await tester.tap(_itemFinder('4'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_pageItem(tester, '5').selected, isTrue);
    });

    testWidgets('uses compact slots below 480px and full slots at 480px',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10),
          width: 479,
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(4));
      for (final String label in <String>['1', '2', '3', '4']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('5'), findsNothing);
      expect(find.text('10'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);
      expect(tester.getSize(find.byType(SeedPagination)), const Size(280, 40));

      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10, defaultPage: 4),
          width: 479,
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(3));
      for (final String label in <String>['3', '4', '5']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byIcon(Icons.more_horiz), findsNWidgets(2));

      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10, defaultPage: 8),
          width: 479,
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(4));
      for (final String label in <String>['7', '8', '9', '10']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);
      expect(_pageItem(tester, '8').selected, isTrue);

      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10),
          width: 480,
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(6));
      expect(find.text('10'), findsOneWidget);
      expect(tester.getSize(find.byType(SeedPagination)), const Size(360, 40));

      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10, visibleItemCount: 7),
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(4));
      expect(find.text('10'), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedPagination(
            totalPages: 10,
            visibleItemCount: 9,
          ),
          width: 400,
        ),
      );
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(6));
      expect(find.text('10'), findsOneWidget);
      expect(
        () => SeedPagination(totalPages: 10, visibleItemCount: 8),
        throwsAssertionError,
      );
    });

    testWidgets(
        'hides itself for zero or one page and omits ellipsis for few pages',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedPagination(totalPages: 0)));
      expect(tester.getSize(find.byType(SeedPagination)), Size.zero);
      expect(find.byType(SeedPaginationPageItem), findsNothing);
      expect(_rootSemantics(tester, '페이지 탐색'), isNull);

      await tester.pumpWidget(_host(const SeedPagination(totalPages: 1)));
      expect(tester.getSize(find.byType(SeedPagination)), Size.zero);
      expect(find.byType(SeedPaginationPageItem), findsNothing);

      await tester.pumpWidget(_host(const SeedPagination(totalPages: 5)));
      expect(find.byType(SeedPaginationPageItem), findsNWidgets(5));
      for (final String label in <String>['1', '2', '3', '4', '5']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(_buttonFinder('다음 페이지'), findsOneWidget);
      expect(_buttonFinder('이전 페이지'), findsNothing);

      await tester.pumpWidget(
        _host(const SeedPagination(totalPages: 5, defaultPage: 5)),
      );
      expect(_buttonFinder('이전 페이지'), findsOneWidget);
      expect(_buttonFinder('다음 페이지'), findsNothing);
      expect(_pageItem(tester, '5').selected, isTrue);
      expect(tester.getSize(find.byType(SeedPagination)), const Size(280, 40));
    });

    testWidgets('clamps default and controlled page values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedPagination(totalPages: 10, defaultPage: 99)),
      );
      expect(_pageItem(tester, '10').selected, isTrue);
      expect(find.text('10'), findsOneWidget);
      expect(_buttonFinder('이전 페이지'), findsOneWidget);
      expect(_buttonFinder('다음 페이지'), findsNothing);

      await tester.pumpWidget(
        _host(const SeedPagination(totalPages: 10, page: 0)),
      );
      expect(_pageItem(tester, '1').selected, isTrue);

      await tester.pumpWidget(
        _host(const SeedPagination(totalPages: 10, page: 99)),
      );
      expect(_pageItem(tester, '10').selected, isTrue);
    });

    testWidgets('uses dark theme tokens and pressed feedback on items',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.dark;
      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 10, defaultPage: 5),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        _itemSurface(tester, '5').backgroundColor,
        colors.bgNeutralSolid,
      );
      expect(
        _itemSurface(tester, '5').pressedBackgroundColor,
        colors.bgNeutralSolidPressed,
      );
      expect(_itemText(tester, '5').style?.color, colors.fgOnNeutralSolid);
      expect(_itemSurface(tester, '4').backgroundColor, colors.bgTransparent);
      expect(
        _itemSurface(tester, '4').pressedBackgroundColor,
        colors.bgTransparentPressed,
      );
      expect(_itemText(tester, '4').style?.color, colors.fgNeutral);
      expect(
        _iconTheme(tester, Icons.chevron_right).color,
        colors.fgNeutral,
      );

      final Finder target = _itemFinder('4');
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      final AnimatedContainer container = tester.widget<AnimatedContainer>(
        find
            .descendant(of: target, matching: find.byType(AnimatedContainer))
            .first,
      );
      expect(
        (container.decoration! as BoxDecoration).color,
        colors.bgTransparentPressed,
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('formats long page numbers and supports label overrides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedPagination(totalPages: 1000000, defaultPage: 500000),
        ),
      );
      for (final String label in <String>[
        '1',
        '499,999',
        '500,000',
        '500,001',
        '1,000,000',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(_pageItem(tester, '500,000').selected, isTrue);
      expect(_itemSurface(tester, '500,000').semanticLabel, '500,000페이지');
      expect(find.byIcon(Icons.more_horiz), findsNWidgets(2));

      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            defaultPage: 5,
            semanticLabel: 'Results pagination',
            previousPageSemanticLabel: 'Previous page',
            nextPageSemanticLabel: 'Next page',
            pageSemanticLabelBuilder: (int page) => 'Page $page',
          ),
        ),
      );
      expect(_rootSemantics(tester, 'Results pagination'), isNotNull);
      expect(_buttonSurface(tester, 'Previous page').semanticLabel,
          'Previous page');
      expect(_buttonSurface(tester, 'Next page').semanticLabel, 'Next page');
      expect(_itemSurface(tester, '5').semanticLabel, 'Page 5');
    });

    testWidgets(
        'supports focus rings and keyboard activation on low-level parts',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previousFocusHighlightStrategy =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy =
            previousFocusHighlightStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      int presses = 0;
      await tester.pumpWidget(
        _host(
          SeedPaginationPageItem(
            label: '3',
            focusNode: focusNode,
            onPressed: () => presses++,
            semanticLabel: '3페이지',
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      expect(
          _hasFocusRing(tester, find.byType(SeedPaginationPageItem)), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(presses, 1);
      focusNode.unfocus();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _host(
          SeedPaginationButton(
            semanticLabel: 'Next',
            onPressed: () => presses++,
            child: const Icon(Icons.chevron_right),
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedPaginationButton)),
          const Size(40, 40));
      await tester.tap(find.byType(SeedPaginationButton));
      await tester.pumpAndSettle();
      expect(presses, 2);
    });

    testWidgets('exposes navigation role and reports controlled constraints',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 10,
            page: 99,
            onPageChange: changes.add,
          ),
        ),
      );
      await tester.pump();
      expect(changes, <int>[10]);
      expect(
        tester.getSemantics(find.byType(SeedPagination)).role,
        SemanticsRole.navigation,
      );
      expect(_pageItem(tester, '10').selected, isTrue);
      await tester.pump();
      expect(changes, <int>[10]);
      handle.dispose();
    });

    testWidgets('formats visible page labels with numberFormatter',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPagination(
            totalPages: 1000,
            defaultPage: 500,
            numberFormatter: (int value) => 'p$value',
          ),
        ),
      );
      for (final String label in <String>[
        'p1',
        'p499',
        'p500',
        'p501',
        'p1000',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('500'), findsNothing);
      expect(_itemSurface(tester, 'p500').semanticLabel, 'p500페이지');
    });

    testWidgets('hover uses pressed backgrounds unless disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedPagination(totalPages: 10, defaultPage: 5)),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_itemFinder('4')));
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, '4').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await mouse.moveTo(tester.getCenter(_itemFinder('5')));
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, '5').backgroundColor,
        SeedColors.light.bgNeutralSolidPressed,
      );
      await mouse.moveTo(tester.getCenter(_buttonFinder('다음 페이지')));
      await tester.pumpAndSettle();
      expect(
        _buttonSurface(tester, '다음 페이지').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, '5').backgroundColor,
        SeedColors.light.bgNeutralSolid,
      );
      expect(
        _buttonSurface(tester, '다음 페이지').backgroundColor,
        SeedColors.light.bgTransparent,
      );
    });

    testWidgets('supports selecting a page item with selected semantics',
        (WidgetTester tester) async {
      int presses = 0;
      await tester.pumpWidget(
        _host(
          SeedPaginationPageItem(
            label: '2',
            selected: true,
            onPressed: () => presses++,
            semanticLabel: '2페이지',
          ),
        ),
      );
      final SeedPaginationPageItem item = tester
          .widget<SeedPaginationPageItem>(find.byType(SeedPaginationPageItem));
      expect(item.selected, isTrue);
      final Semantics selectedSemantics = tester
          .widgetList<Semantics>(
            find.descendant(
              of: find.byType(SeedPaginationPageItem),
              matching: find.byType(Semantics),
            ),
          )
          .firstWhere(
              (Semantics semantics) => semantics.properties.selected != null);
      expect(selectedSemantics.properties.selected, isTrue);
      await tester.tap(find.byType(SeedPaginationPageItem));
      await tester.pumpAndSettle();
      expect(presses, 0);
      expect(_itemSurface(tester, '2').semanticLabel, '2페이지');
    });
  });
}
