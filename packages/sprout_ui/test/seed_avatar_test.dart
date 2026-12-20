import 'dart:async';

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
    home: Scaffold(
      body: Center(child: child),
    ),
  );
}

class _PendingImageProvider extends ImageProvider<_PendingImageProvider> {
  const _PendingImageProvider();

  @override
  Future<_PendingImageProvider> obtainKey(ImageConfiguration configuration) {
    return Future<_PendingImageProvider>.value(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _PendingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
  }
}

class _SizeSpec {
  const _SizeSpec(
    this.size,
    this.dimension,
    this.maskOffset,
    this.maskSize,
    this.badgeOffset,
    this.badgeSize,
    this.gap,
    this.strokeWidth,
  );

  final SeedAvatarSize size;
  final double dimension;
  final double maskOffset;
  final double maskSize;
  final double badgeOffset;
  final double badgeSize;
  final double gap;
  final double strokeWidth;
}

const List<_SizeSpec> _sizeSpecs = <_SizeSpec>[
  _SizeSpec(SeedAvatarSize.s20, 20, 0, 0, 0, 0, -5, 1),
  _SizeSpec(SeedAvatarSize.s24, 24, 14, 12, 15, 10, -6, 1),
  _SizeSpec(SeedAvatarSize.s36, 36, 20, 18, 22, 14, -8, 2),
  _SizeSpec(SeedAvatarSize.s42, 42, 24, 20, 26, 16, -10, 2),
  _SizeSpec(SeedAvatarSize.s48, 48, 28, 22, 30, 18, -12, 2),
  _SizeSpec(SeedAvatarSize.s56, 56, 34, 24, 36, 20, -13, 3),
  _SizeSpec(SeedAvatarSize.s64, 64, 40, 26, 42, 22, -16, 3),
  _SizeSpec(SeedAvatarSize.s80, 80, 52, 32, 54, 28, -20, 4),
  _SizeSpec(SeedAvatarSize.s96, 96, 62, 38, 65, 32, -24, 5),
  _SizeSpec(SeedAvatarSize.s108, 108, 70, 44, 74, 36, -27, 5),
];

void main() {
  group('SeedAvatar', () {
    test('exposes source-backed metrics for every size', () {
      for (final _SizeSpec spec in _sizeSpecs) {
        expect(spec.size.dimension, spec.dimension, reason: spec.size.name);
        expect(
          spec.size.badgeMaskOffset,
          spec.maskOffset,
          reason: spec.size.name,
        );
        expect(spec.size.badgeMaskSize, spec.maskSize, reason: spec.size.name);
        expect(spec.size.badgeOffset, spec.badgeOffset, reason: spec.size.name);
        expect(spec.size.badgeSize, spec.badgeSize, reason: spec.size.name);
        expect(spec.size.stackGap, spec.gap, reason: spec.size.name);
        expect(
          spec.size.stackStrokeWidth,
          spec.strokeWidth,
          reason: spec.size.name,
        );
      }
      expect(SeedAvatarBadgeMask.values, <SeedAvatarBadgeMask>[
        SeedAvatarBadgeMask.none,
        SeedAvatarBadgeMask.circle,
        SeedAvatarBadgeMask.flower,
        SeedAvatarBadgeMask.shield,
      ]);
    });

    testWidgets('uses source defaults and renders each size', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const SeedAvatar()));
      expect(find.byType(SeedAvatar), findsOneWidget);
      expect(tester.getSize(find.byType(SeedAvatar)), const Size(48, 48));
      final SeedAvatar defaultAvatar =
          tester.widget<SeedAvatar>(find.byType(SeedAvatar));
      expect(defaultAvatar.badgeMask, SeedAvatarBadgeMask.none);
      expect(defaultAvatar.size, isNull);

      for (final _SizeSpec spec in _sizeSpecs) {
        await tester.pumpWidget(
          _host(SeedAvatar(size: spec.size, fallback: const Text('L'))),
        );
        expect(
          tester.getSize(find.byType(SeedAvatar)),
          Size(spec.dimension, spec.dimension),
          reason: spec.size.name,
        );
        expect(find.text('L'), findsOneWidget);
      }
    });

    testWidgets('renders ImageProvider with cover fit above fallback', (
      WidgetTester tester,
    ) async {
      const _PendingImageProvider provider = _PendingImageProvider();
      await tester.pumpWidget(
        _host(
          const SeedAvatar(
            size: SeedAvatarSize.s64,
            imageProvider: provider,
            fallback: Text('fallback'),
          ),
        ),
      );
      final Image image = tester.widget<Image>(find.byType(Image));
      expect(image.image, same(provider));
      expect(image.fit, BoxFit.cover);
      expect(image.width, 64);
      expect(image.height, 64);
      expect(find.text('fallback'), findsOneWidget);
    });

    testWidgets('accepts a Widget image and rejects conflicting images', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SeedAvatar(
            image: SizedBox(key: ValueKey<String>('custom-image')),
            fallback: Text('fallback'),
          ),
        ),
      );
      expect(
          find.byKey(const ValueKey<String>('custom-image')), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(
        () => SeedAvatar(
          image: const SizedBox(),
          imageProvider: const _PendingImageProvider(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('positions and sizes badge for every supported size', (
      WidgetTester tester,
    ) async {
      for (final _SizeSpec spec in _sizeSpecs) {
        final Key badgeKey = ValueKey<String>('badge-${spec.size.name}');
        await tester.pumpWidget(
          _host(
            SeedAvatar(
              size: spec.size,
              badge: SizedBox(key: badgeKey),
              badgeMask: SeedAvatarBadgeMask.circle,
            ),
          ),
        );
        if (spec.size == SeedAvatarSize.s20) {
          expect(find.byKey(badgeKey), findsNothing);
          continue;
        }
        expect(find.byKey(badgeKey), findsOneWidget, reason: spec.size.name);
        final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedAvatar));
        final Offset badgeTopLeft = tester.getTopLeft(find.byKey(badgeKey));
        expect(
          badgeTopLeft - rootTopLeft,
          Offset(spec.badgeOffset, spec.badgeOffset),
          reason: spec.size.name,
        );
        expect(
          tester.getSize(find.byKey(badgeKey)),
          Size(spec.badgeSize, spec.badgeSize),
          reason: spec.size.name,
        );
      }
    });

    testWidgets('renders every badge mask and supports semantics', (
      WidgetTester tester,
    ) async {
      for (final SeedAvatarBadgeMask mask in SeedAvatarBadgeMask.values) {
        await tester.pumpWidget(
          _host(
            SeedAvatar(
              size: SeedAvatarSize.s64,
              badgeMask: mask,
              badge: const SizedBox(key: ValueKey<String>('mask-badge')),
            ),
          ),
        );
        expect(
            find.byKey(const ValueKey<String>('mask-badge')), findsOneWidget);
        expect(find.byType(ClipPath), findsNWidgets(2));
      }
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedAvatar(
            semanticLabel: 'Profile image',
            fallback: Text('L'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Profile image'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('uses dark palette for default identity placeholder', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SeedAvatar(size: SeedAvatarSize.s80),
          theme: SeedTheme.dark(),
        ),
      );
      expect(tester.getSize(find.byType(SeedAvatar)), const Size(80, 80));
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('SeedAvatarStack', () {
    testWidgets('uses source gap, stroke, radius and inherits size', (
      WidgetTester tester,
    ) async {
      for (final _SizeSpec spec in _sizeSpecs) {
        await tester.pumpWidget(
          _host(
            SeedAvatarStack(
              size: spec.size,
              children: const <Widget>[
                SeedAvatar(key: ValueKey<int>(0)),
                SeedAvatar(key: ValueKey<int>(1)),
                SeedAvatar(key: ValueKey<int>(2)),
                SeedAvatar(key: ValueKey<int>(3)),
              ],
            ),
          ),
        );
        final Offset rootTopLeft =
            tester.getTopLeft(find.byType(SeedAvatarStack));
        const double count = 4;
        final double expectedWidth =
            spec.dimension + (count - 1) * (spec.dimension + spec.gap);
        expect(
          tester.getSize(find.byType(SeedAvatarStack)),
          Size(expectedWidth, spec.dimension),
          reason: spec.size.name,
        );
        for (int index = 0; index < count.toInt(); index++) {
          final Finder avatarFinder = find.byKey(ValueKey<int>(index));
          expect(
            tester.getSize(avatarFinder),
            Size(spec.dimension, spec.dimension),
            reason: spec.size.name,
          );
          expect(
            tester.getTopLeft(avatarFinder).dx - rootTopLeft.dx,
            index * (spec.dimension + spec.gap),
            reason: spec.size.name,
          );
          expect(
            tester.getTopLeft(avatarFinder).dy,
            rootTopLeft.dy,
            reason: spec.size.name,
          );
        }
        final List<DecoratedBox> decorations = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(SeedAvatarStack),
                matching: find.byType(DecoratedBox),
              ),
            )
            .toList();
        expect(decorations.length, 4);
        for (final DecoratedBox box in decorations) {
          final BoxDecoration decoration = box.decoration as BoxDecoration;
          expect(
            decoration.borderRadius,
            BorderRadius.circular(SeedRadii.standard.full),
          );
          expect(decoration.boxShadow!.length, 1);
          expect(
            decoration.boxShadow!.single.color,
            SeedColors.light.bgLayerDefault,
          );
          expect(decoration.boxShadow!.single.spreadRadius, spec.strokeWidth);
          expect(decoration.boxShadow!.single.blurRadius, 0);
        }
      }
    });

    testWidgets('explicit child size overrides stack size and dark stroke', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SeedAvatarStack(
            size: SeedAvatarSize.s64,
            children: <Widget>[
              SeedAvatar(key: ValueKey<int>(0)),
              SeedAvatar(key: ValueKey<int>(1), size: SeedAvatarSize.s36),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final Offset rootTopLeft =
          tester.getTopLeft(find.byType(SeedAvatarStack));
      expect(
        tester.getSize(find.byType(SeedAvatarStack)),
        const Size(84, 64),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<int>(0))),
        const Size(64, 64),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<int>(1))),
        const Size(36, 36),
      );
      final Offset secondTopLeft = tester.getTopLeft(
        find.byKey(const ValueKey<int>(1)),
      );
      expect(secondTopLeft.dx - rootTopLeft.dx, 48);
      expect(secondTopLeft.dy - rootTopLeft.dy, 14);
      final DecoratedBox firstBox = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byKey(const ValueKey<int>(0)),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final BoxDecoration decoration = firstBox.decoration as BoxDecoration;
      expect(
        decoration.boxShadow!.single.color,
        SeedColors.dark.bgLayerDefault,
      );
      expect(decoration.boxShadow!.single.spreadRadius, 3);
    });

    testWidgets('renders empty stack at zero size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedAvatarStack(children: <Widget>[])),
      );
      expect(tester.getSize(find.byType(SeedAvatarStack)), Size.zero);
    });
  });
}
