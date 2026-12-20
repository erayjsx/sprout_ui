import 'dart:ui' show PointerDeviceKind;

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
              child: width == null
                  ? KeyedSubtree(key: hostKey, child: child)
                  : SizedBox(
                      width: width,
                      child: KeyedSubtree(key: hostKey, child: child),
                    ),
            ),
          ),
        );
      },
    ),
  );
}

Finder _surfaceFinder(String semanticLabel) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is SeedPressSurface && widget.semanticLabel == semanticLabel,
  );
}

SeedPressSurface _surface(WidgetTester tester, String semanticLabel) {
  return tester.widget<SeedPressSurface>(
    _surfaceFinder(semanticLabel),
  );
}

IconThemeData _iconTheme(WidgetTester tester, IconData icon) {
  final Finder ancestor = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(ancestor).data;
}

Icon _dropdownIcon(WidgetTester tester, String semanticLabel) {
  return tester.widget<Icon>(
    find.descendant(
      of: _surfaceFinder(semanticLabel),
      matching: find.byIcon(Icons.keyboard_arrow_down),
    ),
  );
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

Text _textWidget(WidgetTester tester, String text) {
  return tester.widget<Text>(find.text(text).first);
}

Color? _borderColor(SeedPressSurface surface) {
  return (surface.border! as Border).top.color;
}

double _borderWidth(SeedPressSurface surface) {
  return (surface.border! as Border).top.width;
}

int? _listItemCount(WidgetTester tester) {
  final ListView listView = tester.widget<ListView>(find.byType(ListView));
  final SliverChildBuilderDelegate delegate =
      listView.childrenDelegate as SliverChildBuilderDelegate;
  return delegate.estimatedChildCount;
}

Future<void> _openMenu(WidgetTester tester, String semanticLabel) async {
  await tester.tap(_surfaceFinder(semanticLabel));
  await tester.pumpAndSettle();
}

void main() {
  group('SeedTablePagination', () {
    test('value equality, hashCode, and toString', () {
      const SeedTablePaginationValue value =
          SeedTablePaginationValue(page: 2, pageSize: 25);
      const SeedTablePaginationValue same =
          SeedTablePaginationValue(page: 2, pageSize: 25);
      const SeedTablePaginationValue different =
          SeedTablePaginationValue(page: 3, pageSize: 25);
      expect(value, same);
      expect(value.hashCode, same.hashCode);
      expect(value, isNot(different));
      expect(value.toString(), contains('page: 2'));
      expect(value.toString(), contains('pageSize: 25'));
    });

    testWidgets('renders known total defaults with source metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedTablePagination(totalItems: 95)),
      );
      final SeedColors colors = SeedColors.light;

      expect(find.text('10개'), findsOneWidget);
      expect(find.text('씩 보기'), findsOneWidget);
      expect(find.text('1-10'), findsOneWidget);
      expect(find.text('/ 총 95개'), findsOneWidget);
      expect(tester.getSize(find.byType(SeedTablePagination)).height, 40);
      expect(tester.getSize(find.byType(SeedTablePagination)).width, 800);

      final SeedPressSurface pageSizeSurface = _surface(tester, '페이지당 표시 개수');
      expect(pageSizeSurface.enabled, isTrue);
      expect(pageSizeSurface.backgroundColor, colors.bgTransparent);
      expect(
        pageSizeSurface.pressedBackgroundColor,
        colors.bgTransparentPressed,
      );
      expect(pageSizeSurface.borderRadius, BorderRadius.circular(8));
      expect(_borderColor(pageSizeSurface), colors.strokeNeutralWeak);
      expect(_borderWidth(pageSizeSurface), 1);
      expect(
        pageSizeSurface.padding,
        const EdgeInsets.symmetric(horizontal: 14),
      );
      expect(pageSizeSurface.minWidth, 96);
      expect(pageSizeSurface.minHeight, 40);
      expect(pageSizeSurface.isButton, isTrue);
      expect(pageSizeSurface.semanticLabel, '페이지당 표시 개수');
      expect(
        tester.getSize(_surfaceFinder('페이지당 표시 개수')),
        const Size(96, 40),
      );

      final Text pageSizeText = _textWidget(tester, '10개');
      expect(pageSizeText.style?.fontSize, 14);
      expect(pageSizeText.style?.height, closeTo(19 / 14, 0.000001));
      expect(pageSizeText.style?.fontWeight, FontWeight.w400);
      expect(pageSizeText.style?.color, colors.fgNeutral);
      final Icon dropdownIcon = _dropdownIcon(tester, '페이지당 표시 개수');
      expect(dropdownIcon.color, colors.fgNeutralMuted);
      expect(dropdownIcon.size, 16);

      final SeedPressSurface rangeSurface = _surface(tester, '표시 범위');
      expect(rangeSurface.enabled, isTrue);
      expect(rangeSurface.backgroundColor, colors.bgTransparent);
      expect(rangeSurface.minWidth, 96);
      expect(tester.getSize(_surfaceFinder('표시 범위')).height, 40);
      expect(
        tester.getSize(_surfaceFinder('표시 범위')).width,
        greaterThanOrEqualTo(96),
      );
      expect(_textWidget(tester, '1-10').style?.fontSize, 14);

      final Text suffix = _textWidget(tester, '씩 보기');
      expect(suffix.style?.fontSize, 14);
      expect(suffix.style?.height, closeTo(19 / 14, 0.000001));
      expect(suffix.style?.fontWeight, FontWeight.w400);
      expect(suffix.style?.color, colors.fgNeutral);
      final Text total = _textWidget(tester, '/ 총 95개');
      expect(total.style?.fontSize, 14);
      expect(total.style?.color, colors.fgNeutral);

      final SeedPressSurface previousSurface = _surface(tester, '이전 페이지');
      expect(previousSurface.enabled, isFalse);
      expect(previousSurface.onTap, isNull);
      expect(previousSurface.backgroundColor, colors.bgTransparent);
      expect(
        previousSurface.pressedBackgroundColor,
        colors.bgTransparentPressed,
      );
      expect(previousSurface.borderRadius, BorderRadius.circular(8));
      expect(previousSurface.cursor, SystemMouseCursors.forbidden);
      expect(_iconTheme(tester, Icons.chevron_left).color, colors.fgDisabled);
      expect(_iconTheme(tester, Icons.chevron_left).size, 16);

      final SeedPressSurface nextSurface = _surface(tester, '다음 페이지');
      expect(nextSurface.enabled, isTrue);
      expect(_iconTheme(tester, Icons.chevron_right).color, colors.fgNeutral);
      expect(
        tester.getSize(_surfaceFinder('다음 페이지')),
        const Size(40, 40),
      );

      final Semantics? semantics = _rootSemantics(tester, '표 페이지 탐색');
      expect(semantics, isNotNull);
    });

    testWidgets('navigates pages and clamps out-of-range values',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 95,
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.tap(_surfaceFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 2, pageSize: 10),
        ],
      );
      expect(find.text('11-20'), findsOneWidget);
      expect(_surface(tester, '이전 페이지').enabled, isTrue);
      expect(_surface(tester, '다음 페이지').enabled, isTrue);

      await tester.tap(_surfaceFinder('이전 페이지'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 2, pageSize: 10),
          SeedTablePaginationValue(page: 1, pageSize: 10),
        ],
      );
      expect(find.text('1-10'), findsOneWidget);
      expect(_surface(tester, '이전 페이지').enabled, isFalse);

      final List<SeedTablePaginationValue> lastPageChanges =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 95,
            defaultValue: const SeedTablePaginationValue(
              page: 10,
              pageSize: 10,
            ),
            onValueChange: lastPageChanges.add,
          ),
        ),
      );
      expect(find.text('91-95'), findsOneWidget);
      expect(_surface(tester, '다음 페이지').enabled, isFalse);
      expect(_surface(tester, '이전 페이지').enabled, isTrue);
      await tester.tap(_surfaceFinder('다음 페이지'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(lastPageChanges, isEmpty);
      await tester.tap(_surfaceFinder('이전 페이지'));
      await tester.pumpAndSettle();
      expect(
        lastPageChanges,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 9, pageSize: 10),
        ],
      );
      expect(find.text('81-90'), findsOneWidget);

      final List<SeedTablePaginationValue> clampedChanges =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 95,
            defaultValue: const SeedTablePaginationValue(
              page: 99,
              pageSize: 10,
            ),
            onValueChange: clampedChanges.add,
          ),
        ),
      );
      expect(find.text('91-95'), findsOneWidget);
      await tester.tap(_surfaceFinder('이전 페이지'));
      await tester.pumpAndSettle();
      expect(
        clampedChanges,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 9, pageSize: 10),
        ],
      );
    });

    testWidgets('changes page size and resets to the first page',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 100,
            defaultValue: const SeedTablePaginationValue(
              page: 3,
              pageSize: 10,
            ),
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('21-30'), findsOneWidget);
      expect(find.text('10개'), findsOneWidget);

      await _openMenu(tester, '페이지당 표시 개수');
      expect(find.text('25개'), findsOneWidget);
      expect(find.text('50개'), findsOneWidget);
      expect(_listItemCount(tester), 3);
      await tester.tap(find.text('25개'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 1, pageSize: 25),
        ],
      );
      expect(find.text('25개'), findsOneWidget);
      expect(find.text('1-25'), findsOneWidget);
      expect(find.text('50개'), findsNothing);
      expect(find.text('/ 총 100개'), findsOneWidget);

      await _openMenu(tester, '페이지당 표시 개수');
      await tester.tap(find.text('10개').last);
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 1, pageSize: 25),
          SeedTablePaginationValue(page: 1, pageSize: 10),
        ],
      );
      expect(find.text('1-10'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 100,
            pageSizeOptions: const <int>[50, 25],
            defaultValue: const SeedTablePaginationValue(
              page: 1,
              pageSize: 20,
            ),
          ),
        ),
      );
      expect(find.text('20개'), findsOneWidget);
      await _openMenu(tester, '페이지당 표시 개수');
      expect(find.text('25개'), findsOneWidget);
      expect(find.text('50개'), findsOneWidget);
      expect(_listItemCount(tester), 3);
    });

    testWidgets('changes page range and limits range menu height to 240',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 237,
            defaultValue: const SeedTablePaginationValue(
              page: 2,
              pageSize: 10,
            ),
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('11-20'), findsOneWidget);
      expect(_listItemCountOrNull(tester), isNull);

      await _openMenu(tester, '표시 범위');
      expect(find.text('21-30'), findsOneWidget);
      expect(tester.getSize(find.byType(ListView)).height, 240);
      expect(
        tester.getSize(find.byType(ListView)).width,
        tester.getSize(_surfaceFinder('표시 범위')).width,
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(_listItemCount(tester), 24);
      await tester.tap(find.text('21-30'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 3, pageSize: 10),
        ],
      );
      expect(find.text('21-30'), findsOneWidget);
      expect(find.text('/ 총 237개'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('renders empty table pagination with disabled range and nav',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 0,
            defaultValue: const SeedTablePaginationValue(
              page: 5,
              pageSize: 10,
            ),
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('0-0'), findsOneWidget);
      expect(find.text('/ 총 0개'), findsOneWidget);
      final SeedPressSurface rangeSurface = _surface(tester, '표시 범위');
      expect(rangeSurface.enabled, isFalse);
      expect(rangeSurface.backgroundColor, colors.bgDisabled);
      expect(rangeSurface.cursor, SystemMouseCursors.forbidden);
      expect(_textWidget(tester, '0-0').style?.color, colors.fgDisabled);
      expect(
        _dropdownIcon(tester, '표시 범위').color,
        colors.fgDisabled,
      );
      expect(_surface(tester, '이전 페이지').enabled, isFalse);
      expect(_surface(tester, '다음 페이지').enabled, isFalse);
      expect(_surface(tester, '페이지당 표시 개수').enabled, isTrue);
      expect(
        _surface(tester, '페이지당 표시 개수').backgroundColor,
        colors.bgTransparent,
      );

      await tester.tap(_surfaceFinder('표시 범위'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);

      await _openMenu(tester, '페이지당 표시 개수');
      await tester.tap(find.text('25개'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 1, pageSize: 25),
        ],
      );
      expect(find.text('25개'), findsOneWidget);
      expect(find.text('0-0'), findsOneWidget);
      expect(find.text('/ 총 0개'), findsOneWidget);
    });

    testWidgets('supports unknown total mode with range text and guards',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            defaultValue: const SeedTablePaginationValue(
              page: 2,
              pageSize: 10,
            ),
            hasPreviousPage: true,
            hasNextPage: true,
            currentPageItemCount: 10,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('11-20'), findsOneWidget);
      expect(_surfaceFinder('표시 범위'), findsNothing);
      expect(find.textContaining('총'), findsNothing);
      expect(_surface(tester, '이전 페이지').enabled, isTrue);
      expect(_surface(tester, '다음 페이지').enabled, isTrue);
      expect(tester.getSize(find.byType(SeedTablePagination)).height, 40);

      await tester.tap(_surfaceFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 3, pageSize: 10),
        ],
      );
      expect(find.text('21-30'), findsOneWidget);

      await _openMenu(tester, '페이지당 표시 개수');
      await tester.tap(find.text('25개'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 3, pageSize: 10),
          SeedTablePaginationValue(page: 1, pageSize: 25),
        ],
      );
      expect(find.text('1-10'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            value: const SeedTablePaginationValue(page: 1, pageSize: 10),
            hasPreviousPage: true,
            hasNextPage: false,
            currentPageItemCount: 7,
          ),
        ),
      );
      expect(find.text('1-7'), findsOneWidget);
      expect(_surface(tester, '이전 페이지').enabled, isFalse);
      expect(_surface(tester, '다음 페이지').enabled, isFalse);

      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            value: const SeedTablePaginationValue(page: 5, pageSize: 10),
            hasPreviousPage: true,
            hasNextPage: false,
            currentPageItemCount: 7,
          ),
        ),
      );
      expect(find.text('41-47'), findsOneWidget);
      expect(_surface(tester, '이전 페이지').enabled, isTrue);
      expect(_surface(tester, '다음 페이지').enabled, isFalse);

      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            value: const SeedTablePaginationValue(page: 5, pageSize: 10),
            hasPreviousPage: true,
            hasNextPage: true,
            currentPageItemCount: 99,
          ),
        ),
      );
      expect(find.text('41-50'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            value: const SeedTablePaginationValue(page: 5, pageSize: 10),
            hasPreviousPage: true,
            hasNextPage: true,
            currentPageItemCount: 0,
          ),
        ),
      );
      expect(find.text('0-0'), findsOneWidget);

      expect(
        () => SeedTablePagination(),
        throwsAssertionError,
      );
      expect(
        () => SeedTablePagination(
          totalItems: 10,
          hasPreviousPage: true,
          hasNextPage: true,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedTablePagination(
          hasPreviousPage: true,
          hasNextPage: true,
          pageOptions: const <int>[1],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('disabled table pagination blocks every control',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 237,
            defaultValue: const SeedTablePaginationValue(
              page: 3,
              pageSize: 25,
            ),
            disabled: true,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('51-75'), findsOneWidget);
      expect(find.text('/ 총 237개'), findsOneWidget);

      final SeedPressSurface pageSizeSurface = _surface(tester, '페이지당 표시 개수');
      expect(pageSizeSurface.enabled, isFalse);
      expect(pageSizeSurface.onTap, isNull);
      expect(pageSizeSurface.backgroundColor, colors.bgDisabled);
      expect(pageSizeSurface.cursor, SystemMouseCursors.forbidden);
      expect(_textWidget(tester, '25개').style?.color, colors.fgDisabled);
      expect(
        _dropdownIcon(tester, '페이지당 표시 개수').color,
        colors.fgDisabled,
      );

      final SeedPressSurface rangeSurface = _surface(tester, '표시 범위');
      expect(rangeSurface.enabled, isFalse);
      expect(rangeSurface.backgroundColor, colors.bgDisabled);
      expect(_textWidget(tester, '51-75').style?.color, colors.fgDisabled);

      expect(_surface(tester, '이전 페이지').enabled, isFalse);
      expect(_surface(tester, '다음 페이지').enabled, isFalse);
      expect(_iconTheme(tester, Icons.chevron_left).color, colors.fgDisabled);
      expect(_textWidget(tester, '씩 보기').style?.color, colors.fgNeutral);
      expect(_textWidget(tester, '/ 총 237개').style?.color, colors.fgNeutral);

      final Semantics? semantics = _rootSemantics(tester, '표 페이지 탐색');
      expect(semantics, isNotNull);
      expect(semantics!.properties.enabled, isFalse);

      await tester.tap(_surfaceFinder('페이지당 표시 개수'), warnIfMissed: false);
      await tester.tap(_surfaceFinder('표시 범위'), warnIfMissed: false);
      await tester.tap(_surfaceFinder('다음 페이지'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);
      expect(changes, isEmpty);
      expect(find.text('51-75'), findsOneWidget);
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      final SeedColors colors = SeedColors.dark;
      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 237,
            defaultValue: SeedTablePaginationValue(page: 3, pageSize: 25),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
          _surface(tester, '페이지당 표시 개수').backgroundColor, colors.bgTransparent);
      expect(_textWidget(tester, '25개').style?.color, colors.fgNeutral);
      expect(_textWidget(tester, '씩 보기').style?.color, colors.fgNeutral);
      expect(_textWidget(tester, '/ 총 237개').style?.color, colors.fgNeutral);
      expect(_borderColor(_surface(tester, '표시 범위')), colors.strokeNeutralWeak);
      expect(_iconTheme(tester, Icons.chevron_right).color, colors.fgNeutral);

      await _openMenu(tester, '표시 범위');
      final Container menuContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.byType(ListView),
              matching: find.byType(Container),
            )
            .first,
      );
      final BoxDecoration decoration =
          menuContainer.decoration! as BoxDecoration;
      expect(decoration.color, colors.bgLayerFloating);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      final BoxShadow shadow = decoration.boxShadow!.first;
      expect(shadow.color, const Color(0xCC000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);

      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 237,
            value: SeedTablePaginationValue(page: 3, pageSize: 25),
            disabled: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_surface(tester, '페이지당 표시 개수').backgroundColor, colors.bgDisabled);
      expect(_textWidget(tester, '25개').style?.color, colors.fgDisabled);
    });

    testWidgets('supports controlled values and constraints', (
      WidgetTester tester,
    ) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      SeedTablePaginationValue value = const SeedTablePaginationValue(
        page: 3,
        pageSize: 25,
      );
      late StateSetter setHostState;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setHostState = setState;
              return SeedTablePagination(
                totalItems: 237,
                value: value,
                onValueChange: (SeedTablePaginationValue next) {
                  changes.add(next);
                  setHostState(() {
                    value = next;
                  });
                },
              );
            },
          ),
        ),
      );
      expect(find.text('51-75'), findsOneWidget);
      await tester.tap(_surfaceFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 4, pageSize: 25),
        ],
      );
      expect(find.text('76-100'), findsOneWidget);

      await _openMenu(tester, '페이지당 표시 개수');
      await tester.tap(find.text('50개'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 4, pageSize: 25),
          SeedTablePaginationValue(page: 1, pageSize: 50),
        ],
      );
      expect(find.text('50개'), findsOneWidget);
      expect(find.text('1-50'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SeedTablePagination(
                totalItems: 237,
                value: const SeedTablePaginationValue(page: 3, pageSize: 25),
                onValueChange: changes.add,
              );
            },
          ),
        ),
      );
      await tester.tap(_surfaceFinder('다음 페이지'));
      await tester.pumpAndSettle();
      expect(find.text('51-75'), findsOneWidget);
      expect(
        changes.last,
        const SeedTablePaginationValue(page: 4, pageSize: 25),
      );
    });

    testWidgets('respects custom pageOptions and auto-generates up to 200',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 100,
            pageOptions: const <int>[5, 1, 99],
            defaultValue: const SeedTablePaginationValue(
              page: 3,
              pageSize: 10,
            ),
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.text('21-30'), findsOneWidget);
      await _openMenu(tester, '표시 범위');
      expect(find.text('1-10'), findsOneWidget);
      expect(find.text('41-50'), findsOneWidget);
      expect(find.text('11-20'), findsNothing);
      expect(find.text('91-100'), findsNothing);
      expect(_listItemCount(tester), 3);
      await tester.tap(find.text('41-50'));
      await tester.pumpAndSettle();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 5, pageSize: 10),
        ],
      );
      expect(find.text('41-50'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 2000,
            value: SeedTablePaginationValue(page: 1, pageSize: 10),
          ),
        ),
      );
      await _openMenu(tester, '표시 범위');
      expect(_listItemCount(tester), 200);
      expect(find.text('1-10'), findsNWidgets(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 10000,
            defaultValue: SeedTablePaginationValue(page: 500, pageSize: 10),
          ),
        ),
      );
      expect(find.text('4,991-5,000'), findsOneWidget);
      await _openMenu(tester, '표시 범위');
      expect(_listItemCount(tester), 200);
      expect(find.text('4,991-5,000'), findsNWidgets(2));
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('formats large totals and supports accessibility overrides',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1100, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 9999999999,
            defaultValue: SeedTablePaginationValue(
              page: 123456,
              pageSize: 10,
            ),
            pageOptions: <int>[1, 123456, 1000000000],
          ),
          width: 960,
        ),
      );
      expect(find.text('1,234,551-1,234,560'), findsOneWidget);
      expect(find.text('/ 총 9,999,999,999개'), findsOneWidget);
      expect(find.text('10개'), findsOneWidget);
      expect(
        tester.getSize(find.byType(SeedTablePagination)).width,
        960,
      );
      await _openMenu(tester, '표시 범위');
      expect(_listItemCount(tester), 3);
      expect(find.text('1,234,551-1,234,560'), findsNWidgets(2));

      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 95,
            semanticLabel: 'Orders pagination',
            pageSizeSemanticLabel: 'Rows per page',
            pageRangeSemanticLabel: 'Visible range',
            previousPageSemanticLabel: 'Previous page',
            nextPageSemanticLabel: 'Next page',
          ),
        ),
      );
      expect(_rootSemantics(tester, 'Orders pagination'), isNotNull);
      expect(_surface(tester, 'Rows per page').semanticLabel, 'Rows per page');
      expect(
        _surface(tester, 'Visible range').semanticLabel,
        'Visible range',
      );
      expect(
        _surface(tester, 'Previous page').semanticLabel,
        'Previous page',
      );
      expect(_surface(tester, 'Next page').semanticLabel, 'Next page');
      expect(_surfaceFinder('이전 페이지'), findsNothing);
    });

    testWidgets('customizes visible labels and number formatting',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 95,
            pageSizeSuffix: ' rows',
            pageSizeLabelBuilder: _customPageSizeLabel,
            pageRangeLabelBuilder: _customPageRangeLabel,
            totalLabelBuilder: _customTotalLabel,
          ),
        ),
      );
      expect(find.text('10/행'), findsOneWidget);
      expect(find.text(' rows'), findsOneWidget);
      expect(find.text('1~10'), findsOneWidget);
      expect(find.text('총 95'), findsOneWidget);
      await _openMenu(tester, '페이지당 표시 개수');
      expect(find.text('25/행'), findsOneWidget);
      expect(find.text('50/행'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _openMenu(tester, '표시 범위');
      expect(find.text('21~30'), findsOneWidget);
      expect(find.text('1~10'), findsNWidgets(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 95,
            numberFormatter: (int value) => '[$value]',
          ),
        ),
      );
      expect(find.text('[10]개'), findsOneWidget);
      expect(find.text('[1]-[10]'), findsOneWidget);
      expect(find.text('/ 총 [95]개'), findsOneWidget);
    });

    testWidgets('reports controlled out-of-range constraints once',
        (WidgetTester tester) async {
      final List<SeedTablePaginationValue> changes =
          <SeedTablePaginationValue>[];
      await tester.pumpWidget(
        _host(
          SeedTablePagination(
            totalItems: 95,
            value: const SeedTablePaginationValue(page: 99, pageSize: 10),
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.pump();
      expect(
        changes,
        const <SeedTablePaginationValue>[
          SeedTablePaginationValue(page: 10, pageSize: 10),
        ],
      );
      expect(find.text('91-95'), findsOneWidget);
      await tester.pump();
      expect(changes, hasLength(1));
    });

    testWidgets('dropdown trigger hover uses pressed background',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedTablePagination(totalItems: 95)),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(_surfaceFinder('페이지당 표시 개수')),
      );
      await tester.pumpAndSettle();
      expect(
        _surface(tester, '페이지당 표시 개수').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
        _surface(tester, '페이지당 표시 개수').backgroundColor,
        SeedColors.light.bgTransparent,
      );
      await tester.pumpWidget(
        _host(
          const SeedTablePagination(
            totalItems: 95,
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await mouse.moveTo(
        tester.getCenter(_surfaceFinder('페이지당 표시 개수')),
      );
      await tester.pumpAndSettle();
      expect(
        _surface(tester, '페이지당 표시 개수').backgroundColor,
        SeedColors.light.bgDisabled,
      );
    });

    testWidgets('closes dropdown with Escape and restores trigger focus',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTablePagination(totalItems: 95),
        ),
      );
      await _openMenu(tester, '페이지당 표시 개수');
      expect(find.byType(ListView), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);
      expect(find.text('10개'), findsOneWidget);

      await _openMenu(tester, '표시 범위');
      expect(find.byType(ListView), findsOneWidget);
      await tester.tap(find.text('31-40'));
      await tester.pumpAndSettle();
      expect(find.text('31-40'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });
  });
}

String _customPageSizeLabel(int pageSize) => '$pageSize/행';

String _customPageRangeLabel(int start, int end) => '$start~$end';

String _customTotalLabel(int totalItems) => '총 $totalItems';

int? _listItemCountOrNull(WidgetTester tester) {
  final Finder finder = find.byType(ListView);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return _listItemCount(tester);
}
