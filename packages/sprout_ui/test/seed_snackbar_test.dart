import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double? width = 360,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        final Widget sizedChild =
            width == null ? child : SizedBox(width: width, child: child);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Center(
              child: sizedChild,
            ),
          ),
        );
      },
    ),
  );
}

BoxDecoration _rootDecoration(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(SeedSnackbar),
    matching: find.byType(DecoratedBox),
  );
  for (final Element element in finder.evaluate()) {
    final DecoratedBox box = element.widget as DecoratedBox;
    final Decoration decoration = box.decoration;
    if (decoration is BoxDecoration && decoration.color != null) {
      return decoration;
    }
  }
  throw StateError('Snackbar root decoration not found');
}

void main() {
  group('SeedSnackbar', () {
    testWidgets('renders source-backed default surface and message',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedSnackbar(
            message: '알림 메세지',
            timeout: null,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('알림 메세지'), findsOneWidget);
      expect(tester.getSize(find.byType(SeedSnackbar)), const Size(360, 44));
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, SeedColors.light.bgNeutralSolid);
      expect(decoration.borderRadius, BorderRadius.circular(8));
      final Text message = tester.widget<Text>(find.text('알림 메세지'));
      expect(message.style?.fontSize, 14);
      expect(message.style?.height, closeTo(19 / 14, 0.000001));
      expect(message.style?.fontWeight, FontWeight.w400);
      expect(message.style?.color, SeedColors.light.fgOnNeutralSolid);
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);
      expect(find.bySemanticsLabel('닫기'), findsOneWidget);
      final Iterable<Semantics> semanticsWidgets = tester
          .widgetList<Semantics>(
            find.descendant(
              of: find.byType(SeedSnackbar),
              matching: find.byType(Semantics),
            ),
          )
          .where((Semantics item) => item.properties.liveRegion == true);
      expect(semanticsWidgets, isNotEmpty);
      expect(semanticsWidgets.first.properties.liveRegion, isTrue);
      semantics.dispose();
    });

    testWidgets('caps width at 464', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSnackbar(
            message: '넓은 화면',
            timeout: null,
          ),
          width: null,
        ),
      );
      await tester.pump();
      expect(tester.getSize(find.byType(SeedSnackbar)).width, 464);
    });

    testWidgets('renders variant prefix icons with source colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedSnackbar(
                message: '저장했어요',
                variant: SeedSnackbarVariant.positive,
                timeout: null,
              ),
              SeedSnackbar(
                message: '실패했어요',
                variant: SeedSnackbarVariant.critical,
                timeout: null,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      final Icon positiveIcon =
          tester.widget<Icon>(find.byIcon(Icons.check_circle));
      expect(positiveIcon.size, 24);
      expect(positiveIcon.color, SeedColors.light.fgPositive);
      final Icon criticalIcon = tester.widget<Icon>(find.byIcon(Icons.error));
      expect(criticalIcon.size, 24);
      expect(criticalIcon.color, SeedColors.light.fgCritical);
      final Size iconBoxSize = tester.getSize(find.byIcon(Icons.check_circle));
      expect(iconBoxSize, const Size(24, 24));
    });

    testWidgets('supports custom prefix icon slot',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSnackbar(
            message: '사용자 아이콘',
            prefixIcon: Icon(Icons.star),
            timeout: null,
          ),
        ),
      );
      await tester.pump();
      final Icon icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.color, isNull);
      final IconTheme theme = tester.widget<IconTheme>(
        find
            .ancestor(
                of: find.byIcon(Icons.star), matching: find.byType(IconTheme))
            .first,
      );
      expect(theme.data.color, SeedColors.light.fgOnNeutralSolid);
      expect(theme.data.size, 24);
    });

    testWidgets('renders action button metrics and dismisses on tap',
        (WidgetTester tester) async {
      int actionCount = 0;
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            message: '게시글을 삭제했어요',
            actionLabel: '되돌리기',
            onAction: () => actionCount++,
            onClose: () => closeCount++,
            timeout: null,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      final Text actionText = tester.widget<Text>(find.text('되돌리기'));
      expect(actionText.style?.fontSize, 14);
      expect(actionText.style?.height, closeTo(19 / 14, 0.000001));
      expect(actionText.style?.fontWeight, FontWeight.w700);
      expect(actionText.style?.color, SeedColors.light.fgBrand);
      final SeedPressSurface action = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(action.padding, const EdgeInsets.symmetric(horizontal: 8));
      expect(action.minHeight, 44);
      expect(action.backgroundColor, isNull);
      expect(action.pressedBackgroundColor, isNull);
      expect(action.focusRingInside, isTrue);
      expect(action.borderRadius, BorderRadius.circular(4));
      expect(action.isButton, isTrue);
      final Rect actionRect = tester.getRect(find.byType(SeedPressSurface));
      final Rect actionTextRect = tester.getRect(find.text('되돌리기'));
      final Rect messageRect = tester.getRect(find.text('게시글을 삭제했어요'));
      expect(actionTextRect.height, closeTo(19, 0.000001));
      expect(actionTextRect.center.dy, closeTo(actionRect.center.dy, 0.000001));
      expect(actionTextRect.center.dx, closeTo(actionRect.center.dx, 0.000001));
      expect(messageRect.center.dy, closeTo(actionRect.center.dy, 0.000001));
      await tester.tap(find.text('되돌리기'));
      await tester.pump();
      expect(actionCount, 1);
      expect(closeCount, 0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(closeCount, 1);
      expect(find.text('되돌리기'), findsNothing);
    });

    testWidgets('auto dismisses after timeout and waits remove delay',
        (WidgetTester tester) async {
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            message: '자동 닫힘',
            timeout: const Duration(milliseconds: 150),
            onClose: () => closeCount++,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(closeCount, 0);
      expect(find.text('자동 닫힘'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 70));
      expect(closeCount, 0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(closeCount, 1);
      expect(find.text('자동 닫힘'), findsNothing);
    });

    testWidgets('pauses timeout while pointer is held',
        (WidgetTester tester) async {
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            message: '터치 유지',
            timeout: const Duration(milliseconds: 200),
            onClose: () => closeCount++,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.byType(SeedSnackbar)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(closeCount, 0);
      expect(find.text('터치 유지'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump(const Duration(milliseconds: 220));
      expect(closeCount, 1);
    });

    testWidgets('updates timeout transitions while visible',
        (WidgetTester tester) async {
      int closeCount = 0;
      const ValueKey<String> snackKey = ValueKey<String>('timeout-update');
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            key: snackKey,
            message: 'Timeout change',
            timeout: null,
            onClose: () => closeCount++,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Timeout change'), findsOneWidget);
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            key: snackKey,
            message: 'Timeout change',
            timeout: const Duration(milliseconds: 100),
            onClose: () => closeCount++,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump(const Duration(milliseconds: 210));
      expect(closeCount, 1);
      expect(find.text('Timeout change'), findsNothing);
    });

    testWidgets('controller dismiss closes programmatically',
        (WidgetTester tester) async {
      final SeedSnackbarController controller = SeedSnackbarController();
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedSnackbar(
            message: '프로그램 닫기',
            controller: controller,
            onClose: () => closeCount++,
            removeDelay: const Duration(milliseconds: 10),
            timeout: null,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(controller.isAttached, isTrue);
      controller.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(closeCount, 1);
      expect(find.text('프로그램 닫기'), findsNothing);
    });

    testWidgets('enters with opacity and scale motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSnackbar(
            message: '등장 모션',
            timeout: null,
          ),
        ),
      );
      final Opacity startOpacity =
          tester.widget<Opacity>(find.byType(Opacity).first);
      expect(startOpacity.opacity, closeTo(0, 0.001));
      final Transform startTransform =
          tester.widget<Transform>(find.byType(Transform).first);
      expect(startTransform.transform.storage[0], closeTo(0.8, 0.001));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final Opacity endOpacity =
          tester.widget<Opacity>(find.byType(Opacity).first);
      expect(endOpacity.opacity, closeTo(1, 0.001));
      final Transform endTransform =
          tester.widget<Transform>(find.byType(Transform).first);
      expect(endTransform.transform.storage[0], closeTo(1, 0.001));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('region respects safe area and offset',
        (WidgetTester tester) async {
      const Key regionKey = ValueKey<String>('region');
      const Key childKey = ValueKey<String>('child');
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              padding: EdgeInsets.fromLTRB(4, 0, 6, 20),
            ),
            child: const Center(
              child: SizedBox(
                key: regionKey,
                width: 300,
                height: 300,
                child: SeedSnackbarRegion(
                  offset: 10,
                  child: SizedBox(key: childKey, width: 100, height: 10),
                ),
              ),
            ),
          ),
        ),
      );
      final AnimatedPadding padding = tester.widget<AnimatedPadding>(
        find.byType(AnimatedPadding),
      );
      expect(padding.padding, const EdgeInsets.fromLTRB(12, 8, 14, 38));
      expect(padding.duration, SeedMotion.d4);
      expect(padding.curve, SeedMotion.easing);
      final Rect regionRect = tester.getRect(find.byKey(regionKey));
      final Rect childRect = tester.getRect(find.byKey(childKey));
      expect(childRect.bottom, regionRect.bottom - 38);
      expect(childRect.width, 100);
      expect(
        childRect.center.dx,
        (regionRect.left + 12 + regionRect.right - 14) / 2,
      );
    });
  });

  group('showSeedSnackbar', () {
    Widget overlayHost(Widget child) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SeedTheme.light(),
        builder: (BuildContext context, Widget? appChild) {
          final MediaQueryData media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(disableAnimations: true),
            child: appChild ?? const SizedBox.shrink(),
          );
        },
        home: child,
      );
    }

    testWidgets('shows overlay snackbar and replaces immediately',
        (WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        overlayHost(
          Builder(
            builder: (BuildContext context) {
              captured = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      bool firstCompleted = false;
      unawaited(showSeedSnackbar(
        context: captured,
        message: '첫 번째',
        variant: SeedSnackbarVariant.positive,
        timeout: null,
      ).then((_) {
        firstCompleted = true;
      }));
      await tester.pump();
      await tester.pump();
      expect(find.text('첫 번째'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      unawaited(showSeedSnackbar(
        context: captured,
        message: '두 번째',
        strategy: SeedSnackbarStrategy.immediate,
        timeout: null,
      ));
      await tester.pump();
      await tester.pump();
      expect(firstCompleted, isTrue);
      expect(find.text('첫 번째'), findsNothing);
      expect(find.text('두 번째'), findsOneWidget);
      expect(find.byType(SeedSnackbarRegion), findsOneWidget);
    });

    testWidgets(
        'overlay snackbar uses theme text style without fallback underline',
        (WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        overlayHost(
          Builder(
            builder: (BuildContext context) {
              captured = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      unawaited(showSeedSnackbar(
        context: captured,
        message: 'Profile saved',
        variant: SeedSnackbarVariant.positive,
        actionLabel: 'Undo',
        timeout: null,
      ));
      await tester.pump();
      await tester.pump();
      final RenderParagraph message = tester.renderObject<RenderParagraph>(
        find.text('Profile saved'),
      );
      expect(message.text.style?.decoration, TextDecoration.none);
      expect(message.text.style?.fontFamily, isNot('monospace'));
      final RenderParagraph action = tester.renderObject<RenderParagraph>(
        find.text('Undo'),
      );
      expect(action.text.style?.decoration, TextDecoration.none);
      expect(action.text.style?.fontFamily, isNot('monospace'));
    });

    testWidgets('queues snackbars until current closes',
        (WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        overlayHost(
          Builder(
            builder: (BuildContext context) {
              captured = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      unawaited(showSeedSnackbar(
        context: captured,
        message: '먼저',
        timeout: const Duration(milliseconds: 150),
        removeDelay: const Duration(milliseconds: 20),
        strategy: SeedSnackbarStrategy.queued,
      ));
      unawaited(showSeedSnackbar(
        context: captured,
        message: '나중',
        timeout: null,
        strategy: SeedSnackbarStrategy.queued,
      ));
      await tester.pump();
      await tester.pump();
      expect(find.text('먼저'), findsOneWidget);
      expect(find.text('나중'), findsNothing);
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump();
      await tester.pump();
      expect(find.text('먼저'), findsNothing);
      expect(find.text('나중'), findsOneWidget);
    });
  });
}
