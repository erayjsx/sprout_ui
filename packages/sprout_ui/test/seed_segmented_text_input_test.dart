import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Center(
              child: SizedBox(width: 358, child: child),
            ),
          ),
        );
      },
    ),
  );
}

TextField _textField(WidgetTester tester, int index) {
  return tester.widget<TextField>(find.byType(TextField).at(index));
}

TextEditingController _controller(WidgetTester tester, int index) {
  return _textField(tester, index).controller!;
}

FocusNode _focusNode(WidgetTester tester, int index) {
  return _textField(tester, index).focusNode!;
}

BoxDecoration _overlayDecoration(WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find.byKey(
      const ValueKey<String>('seed_segmented_text_input_border_overlay'),
    ),
  );
  return container.decoration! as BoxDecoration;
}

Container _frameContainer(WidgetTester tester) {
  return tester.widget<Container>(
    find.byWidgetPredicate(
      (Widget widget) =>
          widget is Container &&
          widget.foregroundDecoration is BoxDecoration &&
          (widget.foregroundDecoration! as BoxDecoration).border != null,
    ),
  );
}

void main() {
  group('SeedSegmentedTextInput', () {
    testWidgets('renders source slots, metrics and semantics for large size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            semanticLabel: '주민등록번호',
            label: '주민등록번호',
            description: '설명을 써주세요',
            defaultValue: const <String>['931205', '1'],
            onValueChange: (_) {},
            children: const <Widget>[
              SeedSegmentedTextInputSegment(
                length: 6,
                semanticLabel: '생년월일 6자리',
                placeholder: '생년월일 6자리',
              ),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(
                length: 1,
                semanticLabel: '뒷자리 첫 번째 자리',
                align: SeedSegmentedTextInputAlign.center,
                sizing: SeedSegmentedTextInputSizing.fill,
                placeholderWidget: SeedSegmentedTextInputDots(count: 1),
                staticSuffix: SeedSegmentedTextInputDots(count: 6),
              ),
              SeedSegmentedTextInputSuffix(
                child: SizedBox(
                  key: ValueKey<String>('suffix-logo'),
                  width: 30,
                  height: 20,
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('주민등록번호'), findsOneWidget);
      expect(find.text('설명을 써주세요'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byKey(const ValueKey<String>('suffix-logo')), findsOneWidget);

      final Container frame = _frameContainer(tester);
      expect(tester.getSize(find.byWidget(frame)).height, 52);
      expect(frame.padding, const EdgeInsets.symmetric(horizontal: 16));
      final BoxDecoration frameDecoration = frame.decoration! as BoxDecoration;
      expect(frameDecoration.color, SeedColors.light.bgTransparent);
      expect(
        frameDecoration.borderRadius,
        BorderRadius.circular(SeedRadii.standard.r3),
      );

      final TextField first = _textField(tester, 0);
      expect(first.controller!.text, '931205');
      expect(first.style?.fontSize, 16);
      expect(first.style?.height, closeTo(22 / 16, 0.000001));
      expect(first.style?.fontWeight, FontWeight.w400);
      expect(first.style?.color, SeedColors.light.fgNeutral);
      expect(first.decoration!.hintText, isNull);
      expect(first.readOnly, isFalse);
      expect(first.enabled, isTrue);

      final TextField second = _textField(tester, 1);
      expect(second.controller!.text, '1');
      expect(second.decoration!.hintText, isNull);

      final Text separator = tester.widget<Text>(find.text(' - '));
      expect(separator.style?.fontSize, 16);
      expect(separator.style?.fontWeight, FontWeight.w400);
      expect(separator.style?.color, SeedColors.light.fgPlaceholder);

      final List<SeedSegmentedTextInputDots> dots = tester
          .widgetList<SeedSegmentedTextInputDots>(
            find.byType(SeedSegmentedTextInputDots),
          )
          .toList();
      expect(dots.length, 1);
      expect(dots[0].count, 6);
      expect(
        tester.getSize(
          find
              .descendant(
                of: find.byType(SeedSegmentedTextInputDots),
                matching: find.byType(Container),
              )
              .first,
        ),
        const Size(7, 7),
      );

      final SeedSegmentedTextInputSuffix suffixWidget =
          tester.widget<SeedSegmentedTextInputSuffix>(
        find.byType(SeedSegmentedTextInputSuffix),
      );
      expect(suffixWidget.child, isNotNull);
      final Padding suffixPadding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SeedSegmentedTextInputSuffix),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        suffixPadding.padding,
        const EdgeInsetsDirectional.only(start: 10),
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == '주민등록번호' &&
              widget.container == true &&
              widget.explicitChildNodes == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.label == '생년월일 6자리',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.label == '뒷자리 첫 번째 자리',
        ),
        findsOneWidget,
      );
    });

    testWidgets('supports medium size metrics and suffix spacing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            size: SeedSegmentedTextInputSize.medium,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSuffix(
                  child: SizedBox(width: 20, height: 20)),
            ],
          ),
        ),
      );

      final Container frame = _frameContainer(tester);
      expect(tester.getSize(find.byWidget(frame)).height, 40);
      expect(frame.padding, const EdgeInsets.symmetric(horizontal: 14));
      expect(
        (frame.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(SeedRadii.standard.r2),
      );
      final TextField field = _textField(tester, 0);
      expect(field.style?.fontSize, 14);
      expect(field.style?.height, closeTo(19 / 14, 0.000001));
      final Text separator = tester.widget<Text>(find.text(' - '));
      expect(separator.style?.fontSize, 14);
      final Padding suffixPadding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SeedSegmentedTextInputSuffix),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        suffixPadding.padding,
        const EdgeInsetsDirectional.only(start: 8),
      );
    });

    testWidgets('tapping blank area focuses the first empty segment',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            defaultValue: <String>['12', ''],
            children: <Widget>[
              SeedSegmentedTextInputSegment(length: 2, placeholder: '00'),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 2, placeholder: '00'),
            ],
          ),
        ),
      );
      final Rect frameRect = tester.getRect(
        find.byWidget(_frameContainer(tester)),
      );
      await tester.tapAt(
        Offset(frameRect.right - 16, frameRect.center.dy),
      );
      await tester.pump();
      expect(_focusNode(tester, 1).hasFocus, isTrue);
      final Iterable<Text> placeholders =
          tester.widgetList<Text>(find.text('00')).where(
                (Text text) =>
                    text.style?.color == SeedColors.light.fgPlaceholder,
              );
      expect(placeholders.length, 1);
    });

    testWidgets('moves to next segment on typing and reports values in order',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField).at(0), '93120');
      await tester.pump();
      expect(values.last, <String>['93120', '']);

      await tester.enterText(find.byType(TextField).at(0), '931205');
      await tester.pumpAndSettle();
      expect(values.last, <String>['931205', '']);
      expect(_focusNode(tester, 1).hasFocus, isTrue);

      await tester.enterText(find.byType(TextField).at(1), '1');
      await tester.pump();
      expect(values.last, <String>['931205', '1']);
      expect(_controller(tester, 0).text, '931205');
      expect(_controller(tester, 1).text, '1');
    });

    testWidgets('normalizes digits and custom normalization',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(
                length: 6,
                keyboardType: TextInputType.text,
                normalize: _upperCaseNormalize,
              ),
              SeedSegmentedTextInputSegment(length: 4),
            ],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField).at(0), 'ab-12');
      await tester.pump();
      expect(_controller(tester, 0).text, 'AB12');
      expect(values.last, <String>['AB12', '']);

      await tester.enterText(find.byType(TextField).at(1), '9a3-1');
      await tester.pump();
      expect(_controller(tester, 1).text, '931');
      expect(values.last, <String>['AB12', '931']);
    });

    testWidgets('rejects overflow in the middle of a full segment',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            defaultValue: const <String>['931205', ''],
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      final TextEditingController controller = _controller(tester, 0);
      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(0), '9301205');
      await tester.pump();
      expect(_controller(tester, 0).text, '931205');
      expect(_controller(tester, 0).selection.baseOffset, 2);
      expect(_controller(tester, 1).text, '');
      expect(values, isEmpty);
    });

    testWidgets('backspace on an empty segment deletes previous last character',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            defaultValue: const <String>['931205', ''],
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField).at(1));
      await tester.pump();
      expect(_focusNode(tester, 1).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(_controller(tester, 0).text, '93120');
      expect(_controller(tester, 1).text, '');
      expect(_focusNode(tester, 0).hasFocus, isTrue);
      expect(values.last, <String>['93120', '']);

      await tester.tap(find.byType(TextField).at(1));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(1), '1');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(_controller(tester, 1).text, '');
      expect(_focusNode(tester, 1).hasFocus, isTrue);
    });

    testWidgets('arrow keys move between segments at the edges',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            defaultValue: <String>['931205', ''],
            children: <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField).at(0));
      await tester.pump();
      final TextEditingController first = _controller(tester, 0);
      first.selection = const TextSelection.collapsed(offset: 6);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusNode(tester, 1).hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(_focusNode(tester, 0).hasFocus, isTrue);
      expect(_controller(tester, 0).selection.baseOffset, 6);
    });

    testWidgets(
        'masked segments render dots, keep caret at the end, and move with arrows',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            defaultValue: <String>['1234', '5678', '12', ''],
            children: <Widget>[
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSegment(length: 4, masked: true),
              SeedSegmentedTextInputSegment(length: 4, masked: true),
            ],
          ),
        ),
      );

      final TextField third = _textField(tester, 2);
      expect(third.style?.color, SeedColors.light.bgTransparent);
      expect(third.cursorColor, SeedColors.light.bgTransparent);

      final Iterable<Container> dotContainers =
          tester.widgetList<Container>(find.byType(Container)).where(
                (Container container) =>
                    container.constraints?.maxWidth == 7 &&
                    container.constraints?.maxHeight == 7,
              );
      expect(dotContainers.length, 8);

      await tester.tap(find.byType(TextField).at(2));
      await tester.pump();
      expect(_focusNode(tester, 2).hasFocus, isTrue);
      expect(
        find.byKey(const ValueKey<String>('seed_segmented_text_input_caret')),
        findsOneWidget,
      );
      final TextEditingController thirdController = _controller(tester, 2);
      thirdController.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      expect(thirdController.selection.baseOffset, 2);

      thirdController.selection =
          const TextSelection(baseOffset: 0, extentOffset: 2);
      await tester.pump();
      expect(thirdController.selection.start, 0);
      expect(thirdController.selection.end, 2);
      thirdController.selection = const TextSelection.collapsed(offset: 2);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_focusNode(tester, 3).hasFocus, isTrue);
      await tester.tap(find.byType(TextField).at(2));
      await tester.pump();
      expect(_focusNode(tester, 2).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(_focusNode(tester, 1).hasFocus, isTrue);
    });

    testWidgets(
        'paste distributes across segments and stops before masked segments',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSegment(length: 4),
              SeedSegmentedTextInputSegment(length: 4, masked: true),
              SeedSegmentedTextInputSegment(length: 4, masked: true),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField).at(0));
      await tester.pump();
      await tester.enterText(
          find.byType(TextField).at(0), '1234-5678-9012-3456');
      await tester.pumpAndSettle();
      expect(_controller(tester, 0).text, '1234');
      expect(_controller(tester, 1).text, '5678');
      expect(_controller(tester, 2).text, '');
      expect(_controller(tester, 3).text, '');
      expect(_focusNode(tester, 2).hasFocus, isTrue);
      expect(values.last, <String>['1234', '5678', '', '']);
    });

    testWidgets('birth date autofill normalizes and moves to next segment',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            defaultValue: const <String>['9312', '1'],
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(
                length: 6,
                autoComplete: 'bday',
              ),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField).at(0));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(0), '2000-01-01');
      await tester.pumpAndSettle();
      expect(_controller(tester, 0).text, '000101');
      expect(_controller(tester, 1).text, '1');
      expect(_focusNode(tester, 1).hasFocus, isTrue);
      expect(values.last, <String>['000101', '1']);
    });

    testWidgets(
        'static segments are excluded from values and hidden from semantics',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(
                staticText: SeedSegmentedTextInputDots(count: 7),
                align: SeedSegmentedTextInputAlign.center,
                sizing: SeedSegmentedTextInputSizing.fill,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      final Finder staticDots = find.byType(SeedSegmentedTextInputDots);
      expect(staticDots, findsOneWidget);
      expect(
        find.ancestor(of: staticDots, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      expect(
        find.ancestor(
            of: find.text(' - '), matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '9');
      await tester.pump();
      expect(values.last, <String>['9']);
    });

    testWidgets(
        'supports controlled value, invalid, disabled, readonly and focus states',
        (WidgetTester tester) async {
      final List<List<String>> values = <List<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            value: const <String>['9312', ''],
            onValueChange: values.add,
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField).at(0));
      await tester.pumpAndSettle();
      expect(_overlayDecoration(tester).border, isNotNull);
      expect(
        ((_overlayDecoration(tester).border! as Border).top).color,
        SeedColors.light.strokeNeutralContrast,
      );
      expect(
        ((_overlayDecoration(tester).border! as Border).top).width,
        2,
      );

      await tester.enterText(find.byType(TextField).at(0), '931205');
      await tester.pumpAndSettle();
      expect(values.last, <String>['931205', '']);
      expect(_controller(tester, 0).text, '9312');

      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            invalid: true,
            readOnly: true,
            required: true,
            label: '주민등록번호',
            errorMessage: '생년월일을 다시 확인해주세요',
            defaultValue: const <String>['931205', '1'],
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        ((_overlayDecoration(tester).border! as Border).top).color,
        SeedColors.light.strokeCriticalSolid,
      );
      final Container frame = _frameContainer(tester);
      expect(
        (frame.decoration! as BoxDecoration).color,
        SeedColors.light.bgDisabled,
      );
      expect(_textField(tester, 0).readOnly, isTrue);
      expect(_textField(tester, 0).style?.color, SeedColors.light.fgNeutral);
      expect(find.text('생년월일을 다시 확인해주세요'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('생년월일을 다시 확인해주세요')).style?.color,
        SeedColors.light.fgCritical,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.container == true &&
              widget.properties.isRequired == true &&
              widget.properties.validationResult ==
                  SemanticsValidationResult.invalid,
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            disabled: true,
            defaultValue: <String>['931205', '1'],
            children: <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_textField(tester, 0).enabled, isFalse);
      expect(_textField(tester, 0).style?.color, SeedColors.light.fgDisabled);
      expect(
        tester.widget<Text>(find.text(' - ')).style?.color,
        SeedColors.light.fgDisabled,
      );
      final Container disabledFrame = _frameContainer(tester);
      expect(
        (disabledFrame.decoration! as BoxDecoration).color,
        SeedColors.light.bgDisabled,
      );
      expect(
        ((_overlayDecoration(tester).border! as Border).top).color,
        SeedColors.light.bgTransparent,
      );
    });

    testWidgets(
        'supports custom focus node, callbacks and disabled cursor behavior',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      int focused = 0;
      int blurred = 0;
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            children: <Widget>[
              SeedSegmentedTextInputSegment(
                length: 3,
                focusNode: focusNode,
                onFocus: () => focused++,
                onBlur: () => blurred++,
              ),
            ],
          ),
        ),
      );
      expect(_textField(tester, 0).focusNode, same(focusNode));
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focused, 1);
      expect(focusNode.hasFocus, isTrue);
      expect(
        ((_overlayDecoration(tester).border! as Border).top).color,
        SeedColors.light.strokeNeutralContrast,
      );
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(blurred, 1);
      expect(
        ((_overlayDecoration(tester).border! as Border).top).color,
        SeedColors.light.bgTransparent,
      );
    });

    testWidgets('field header, indicator, required marker and footer render',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedSegmentedTextInput(
            label: '주민등록번호',
            indicator: '필수',
            showRequiredIndicator: true,
            required: true,
            description: '설명을 써주세요',
            children: const <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
            ],
          ),
        ),
      );

      expect(find.text('주민등록번호'), findsOneWidget);
      expect(find.text('필수'), findsOneWidget);
      expect(find.text('설명을 써주세요'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('주민등록번호'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, SeedColors.light.fgNeutral);
      final Text indicator = tester.widget<Text>(find.text('필수'));
      expect(indicator.style?.fontSize, 14);
      expect(indicator.style?.color, SeedColors.light.fgNeutralSubtle);
      final Text description = tester.widget<Text>(find.text('설명을 써주세요'));
      expect(description.style?.fontSize, 14);
      expect(description.style?.color, SeedColors.light.fgNeutralSubtle);
      final Finder requiredMark = find.byWidgetPredicate(
        (Widget widget) =>
            widget is CustomPaint && widget.size == const Size.square(6),
      );
      expect(requiredMark, findsOneWidget);
      final Padding requiredPadding = tester.widget<Padding>(
        find.ancestor(of: requiredMark, matching: find.byType(Padding)).first,
      );
      expect(
        requiredPadding.padding,
        const EdgeInsets.only(left: 2, top: 4),
      );
    });

    testWidgets('static prefix and suffix use spacing only for dots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            children: <Widget>[
              SeedSegmentedTextInputSegment(
                length: 1,
                placeholder: '0',
                staticPrefix: Text('#'),
                staticSuffix: SeedSegmentedTextInputDots(count: 2),
              ),
            ],
          ),
        ),
      );
      final Text prefix = tester.widget<Text>(find.text('#'));
      final double fieldLeft = tester.getTopLeft(find.byType(TextField)).dx;
      final double prefixRight = tester.getTopRight(find.text('#')).dx;
      expect(prefix.data, '#');
      expect(fieldLeft - prefixRight, lessThan(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('suffix padding follows inline start in rtl',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 358,
                  child: SeedSegmentedTextInput(
                    children: <Widget>[
                      SeedSegmentedTextInputSegment(length: 4),
                      SeedSegmentedTextInputSuffix(
                        child: SizedBox(width: 20, height: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final Padding suffixPadding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SeedSegmentedTextInputSuffix),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        suffixPadding.padding,
        const EdgeInsetsDirectional.only(start: 10),
      );
      expect(
        suffixPadding.padding.resolve(TextDirection.rtl),
        const EdgeInsets.only(right: 10),
      );
    });

    testWidgets('uses dark theme tokens and reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedTextInput(
            defaultValue: <String>['931205', '1'],
            children: <Widget>[
              SeedSegmentedTextInputSegment(length: 6),
              SeedSegmentedTextInputSeparator(text: ' - '),
              SeedSegmentedTextInputSegment(length: 1),
            ],
          ),
          theme: SeedTheme.dark(),
          disableAnimations: true,
        ),
      );

      expect(_textField(tester, 0).style?.color, SeedColors.dark.fgNeutral);
      expect(
        tester.widget<Text>(find.text(' - ')).style?.color,
        SeedColors.dark.fgPlaceholder,
      );
      final AnimatedContainer overlay = tester.widget<AnimatedContainer>(
        find.byKey(
          const ValueKey<String>('seed_segmented_text_input_border_overlay'),
        ),
      );
      expect(overlay.duration, Duration.zero);
      expect(
        (_frameContainer(tester).foregroundDecoration! as BoxDecoration)
            .border
            ?.toString(),
        isNotNull,
      );
    });

    testWidgets('dots widget renders count circles using inherited text color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: const Scaffold(
            body: Center(
              child: DefaultTextStyle(
                style: TextStyle(color: Color(0xFF123456)),
                child: SeedSegmentedTextInputDots(count: 3),
              ),
            ),
          ),
        ),
      );
      final Iterable<Container> dots = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(SeedSegmentedTextInputDots),
          matching: find.byType(Container),
        ),
      );
      expect(dots.length, 3);
      for (final Container dot in dots) {
        final BoxDecoration decoration = dot.decoration! as BoxDecoration;
        expect(decoration.color, const Color(0xFF123456));
        expect(decoration.shape, BoxShape.circle);
      }
    });
  });
}

String _upperCaseNormalize(String value) {
  return value.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
}
