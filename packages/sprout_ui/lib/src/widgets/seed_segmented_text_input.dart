import 'dart:math' as math;
import 'dart:ui' show FontFeature, SemanticsValidationResult;

import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedSegmentedTextInputSize { large, medium }

enum SeedSegmentedTextInputSizing { fit, fill }

enum SeedSegmentedTextInputAlign { start, center }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX2 = 8;
const double _dimensionX4 = 16;
const double _borderWidth = 1;
const double _focusBorderWidth = 2;
const double _dotSize = 7;
const double _dotGap = 8;
const double _dotsInlinePadding = 4;
const double _staticGap = 8;

class SeedSegmentedTextInput extends StatefulWidget {
  const SeedSegmentedTextInput({
    super.key,
    this.children = const <Widget>[],
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.required = false,
    this.size = SeedSegmentedTextInputSize.large,
    this.label,
    this.labelWeight = SeedTypography.medium,
    this.showRequiredIndicator = false,
    this.indicator,
    this.description,
    this.errorMessage,
    this.semanticLabel,
  });

  final List<Widget> children;
  final List<String>? value;
  final List<String>? defaultValue;
  final ValueChanged<List<String>>? onValueChange;
  final bool disabled;
  final bool readOnly;
  final bool invalid;
  final bool required;
  final SeedSegmentedTextInputSize size;
  final String? label;
  final FontWeight labelWeight;
  final bool showRequiredIndicator;
  final String? indicator;
  final String? description;
  final String? errorMessage;
  final String? semanticLabel;

  @override
  State<SeedSegmentedTextInput> createState() => _SeedSegmentedTextInputState();
}

class _SeedSegmentedTextInputState extends State<SeedSegmentedTextInput> {
  late List<String> _values;
  final Map<int, _SegmentRegistration> _registrations =
      <int, _SegmentRegistration>{};
  final Set<int> _focusedIndexes = <int>{};
  int _inputSegmentCount = 0;

  @override
  void initState() {
    super.initState();
    _values = List<String>.from(widget.defaultValue ?? const <String>[]);
  }

  List<String> get _resolvedValues => widget.value ?? _values;

  String valueAt(int index) {
    final List<String> values = _resolvedValues;
    return index < values.length ? values[index] : '';
  }

  void setSegmentValues(Map<int, String> updates) {
    if (updates.isEmpty) {
      return;
    }
    final List<String> current = List<String>.from(_resolvedValues);
    int count = math.max(_inputSegmentCount, current.length);
    for (final int index in updates.keys) {
      if (index + 1 > count) {
        count = index + 1;
      }
    }
    final List<String> next = List<String>.generate(
      count,
      (int index) => updates.containsKey(index)
          ? updates[index]!
          : (index < current.length ? current[index] : ''),
      growable: false,
    );
    bool same = next.length == current.length;
    if (same) {
      for (int index = 0; index < next.length; index++) {
        if (next[index] != current[index]) {
          same = false;
          break;
        }
      }
    }
    if (same) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _values = List<String>.from(next);
      });
    } else {
      setState(() {});
    }
    widget.onValueChange?.call(List<String>.unmodifiable(next));
  }

  void registerSegment(int index, _SegmentRegistration registration) {
    _registrations[index] = registration;
  }

  void unregisterSegment(int index, Object owner) {
    final _SegmentRegistration? existing = _registrations[index];
    if (existing != null && identical(existing.owner, owner)) {
      _registrations.remove(index);
    }
  }

  void setSegmentFocused(int index, bool focused) {
    final bool changed =
        focused ? _focusedIndexes.add(index) : _focusedIndexes.remove(index);
    if (changed && mounted) {
      setState(() {});
    }
  }

  _SegmentRegistration? previousSegment(int index) {
    int? best;
    for (final int key in _registrations.keys) {
      if (key < index && (best == null || key > best)) {
        best = key;
      }
    }
    return best == null ? null : _registrations[best];
  }

  _SegmentRegistration? nextSegment(int index) {
    int? best;
    for (final int key in _registrations.keys) {
      if (key > index && (best == null || key < best)) {
        best = key;
      }
    }
    return best == null ? null : _registrations[best];
  }

  void focusSegment(int index, {int? caret}) {
    final _SegmentRegistration? registration = _registrations[index];
    if (registration == null) {
      return;
    }
    registration.focusNode.requestFocus();
    final String text = registration.controller.text;
    final int offset =
        caret == null ? text.length : caret.clamp(0, text.length);
    registration.controller.selection = TextSelection.collapsed(offset: offset);
  }

  void focusDefaultSegment() {
    final List<int> indices = _registrations.keys
        .where((int index) => !_registrations[index]!.disabled)
        .toList()
      ..sort();
    if (indices.isEmpty) {
      return;
    }
    int target = indices.first;
    for (final int index in indices) {
      final _SegmentRegistration registration = _registrations[index]!;
      if (valueAt(index).length < registration.length) {
        target = index;
        break;
      }
    }
    focusSegment(target);
  }

  void distributeFrom(int startIndex, String text) {
    final List<int> indices = _registrations.keys
        .where((int index) => index >= startIndex)
        .toList()
      ..sort();
    if (indices.isEmpty) {
      return;
    }
    final Map<int, String> updates = <int, String>{};
    String rest = text;
    int focusIndex = startIndex;
    int? focusCaret;
    bool hasFocusTarget = false;
    for (int position = 0; position < indices.length; position++) {
      final int index = indices[position];
      final _SegmentRegistration? registration = _registrations[index];
      if (registration == null) {
        continue;
      }
      final int length = registration.length;
      final String chunk =
          rest.length > length ? rest.substring(0, length) : rest;
      rest = rest.length > length ? rest.substring(length) : '';
      updates[index] = chunk;
      final _SegmentRegistration? next = position + 1 < indices.length
          ? _registrations[indices[position + 1]]
          : null;
      final bool isFull = chunk.length == length;
      if (isFull && next != null && !next.disabled) {
        focusIndex = next.index;
        focusCaret = 0;
      } else {
        focusIndex = index;
        focusCaret = null;
      }
      hasFocusTarget = true;
      final bool canFillNext =
          next != null && !next.masked && !next.readOnly && !next.disabled;
      if (!isFull || rest.isEmpty || !canFillNext) {
        break;
      }
    }
    if (updates.isNotEmpty) {
      setSegmentValues(updates);
    }
    if (hasFocusTarget) {
      focusSegment(focusIndex, caret: focusCaret);
    }
  }

  static int _countInputSegments(List<Widget> children) {
    int count = 0;
    for (final Widget child in children) {
      if (child is SeedSegmentedTextInputSegment && child.staticText == null) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool disabled = widget.disabled;
    final bool readOnly = widget.readOnly;
    final bool invalid = widget.invalid;
    final _SegmentedTextInputMetrics metrics =
        _SegmentedTextInputMetrics.resolve(widget.size);
    final BorderRadius radius = BorderRadius.circular(metrics.radius);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool showFocus = _focusedIndexes.isNotEmpty && !readOnly && !disabled;
    final Color overlayColor = invalid
        ? colors.strokeCriticalSolid
        : (showFocus ? colors.strokeNeutralContrast : colors.bgTransparent);
    final Color backgroundColor =
        disabled || readOnly ? colors.bgDisabled : colors.bgTransparent;

    _inputSegmentCount = _countInputSegments(widget.children);
    final bool hasFill = widget.children.any(
      (Widget child) =>
          child is SeedSegmentedTextInputSegment &&
          child.sizing == SeedSegmentedTextInputSizing.fill,
    );

    final List<Widget> rowChildren = <Widget>[];
    int inputIndex = 0;
    bool spacerInserted = false;
    for (final Widget child in widget.children) {
      if (child is SeedSegmentedTextInputSegment) {
        final bool isStatic = child.staticText != null;
        Widget segment = child;
        if (!isStatic) {
          segment = _SegmentIndexScope(index: inputIndex, child: child);
          inputIndex++;
        }
        if (child.sizing == SeedSegmentedTextInputSizing.fill) {
          rowChildren.add(Expanded(child: segment));
        } else {
          rowChildren.add(segment);
        }
      } else if (child is SeedSegmentedTextInputSuffix) {
        if (!hasFill && !spacerInserted) {
          rowChildren.add(const Spacer());
          spacerInserted = true;
        }
        rowChildren.add(child);
      } else {
        rowChildren.add(child);
      }
    }

    final Widget frame = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: disabled
          ? null
          : () {
              if (_focusedIndexes.isEmpty) {
                focusDefaultSegment();
              }
            },
      child: Container(
        constraints: BoxConstraints(minHeight: metrics.minHeight),
        padding: EdgeInsets.symmetric(horizontal: metrics.paddingX),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: colors.strokeNeutralWeak,
            width: _borderWidth,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: rowChildren,
        ),
      ),
    );

    final Widget overlay = Positioned.fill(
      child: IgnorePointer(
        child: AnimatedContainer(
          key: const ValueKey<String>(
            'seed_segmented_text_input_border_overlay',
          ),
          duration: reduceMotion ? Duration.zero : SeedMotion.d2,
          curve: SeedMotion.easing,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: overlayColor,
              width: _focusBorderWidth,
            ),
          ),
        ),
      ),
    );

    final Widget inputArea = ClipRRect(
      borderRadius: radius,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[frame, overlay],
      ),
    );

    Widget? header;
    if (widget.label != null ||
        widget.indicator != null ||
        widget.showRequiredIndicator) {
      final TextStyle labelStyle = SeedTypography.fromScale(
        5,
        weight: widget.labelWeight,
      ).copyWith(color: colors.fgNeutral);
      final TextStyle indicatorStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
      ).copyWith(
        color: colors.fgNeutralSubtle,
        height: 22 / 14,
      );
      header = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.label != null)
              Flexible(
                child: Text(
                  widget.label!,
                  style: labelStyle,
                ),
              ),
            if (widget.showRequiredIndicator)
              Padding(
                padding: const EdgeInsets.only(
                  left: _dimensionX0_5,
                  top: _dimensionX1,
                ),
                child: _SegmentedTextRequiredIndicator(
                  color: colors.fgCritical,
                ),
              ),
            if (widget.indicator != null)
              Padding(
                padding: const EdgeInsets.only(left: _dimensionX1),
                child: Text(
                  widget.indicator!,
                  maxLines: 1,
                  style: indicatorStyle,
                ),
              ),
          ],
        ),
      );
    }

    final bool showError = invalid && widget.errorMessage != null;
    final bool showDescription = widget.description != null;
    Widget? footer;
    if (showError || showDescription) {
      final TextStyle helperStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
      ).copyWith(
        color: showError ? colors.fgCritical : colors.fgNeutralSubtle,
      );
      Widget? leading;
      if (showError) {
        leading = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1.5, right: 6),
              child: Icon(
                Icons.error,
                size: _dimensionX4,
                color: colors.fgCritical,
              ),
            ),
            Expanded(
              child: Text(
                widget.errorMessage!,
                style: helperStyle,
              ),
            ),
          ],
        );
      } else if (showDescription) {
        leading = Text(
          widget.description!,
          style: helperStyle,
        );
      }
      footer = Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (leading != null) Expanded(child: leading),
          ],
        ),
      );
    }

    final String? resolvedSemanticLabel = widget.semanticLabel ?? widget.label;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: resolvedSemanticLabel,
      enabled: !disabled,
      readOnly: readOnly,
      isRequired: widget.required ? true : null,
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: _SeedSegmentedTextInputScope(
        owner: this,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _dimensionX2,
          children: <Widget>[
            if (header != null) header,
            inputArea,
            if (footer != null) footer,
          ],
        ),
      ),
    );
  }
}

class _SeedSegmentedTextInputScope extends InheritedWidget {
  const _SeedSegmentedTextInputScope({
    required this.owner,
    required super.child,
  });

  final _SeedSegmentedTextInputState owner;

  static _SeedSegmentedTextInputState? maybeOwnerOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedSegmentedTextInputScope>()
        ?.owner;
  }

  @override
  bool updateShouldNotify(covariant _SeedSegmentedTextInputScope oldWidget) {
    return true;
  }
}

class _SegmentIndexScope extends InheritedWidget {
  const _SegmentIndexScope({
    required this.index,
    required super.child,
  });

  final int index;

  static _SegmentIndexScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SegmentIndexScope>();
  }

  @override
  bool updateShouldNotify(covariant _SegmentIndexScope oldWidget) {
    return index != oldWidget.index;
  }
}

class _SegmentRegistration {
  const _SegmentRegistration({
    required this.index,
    required this.owner,
    required this.length,
    required this.masked,
    required this.readOnly,
    required this.disabled,
    required this.focusNode,
    required this.controller,
  });

  final int index;
  final Object owner;
  final int length;
  final bool masked;
  final bool readOnly;
  final bool disabled;
  final FocusNode focusNode;
  final TextEditingController controller;
}

class SeedSegmentedTextInputSegment extends StatefulWidget {
  const SeedSegmentedTextInputSegment({
    super.key,
    this.length,
    this.staticText,
    this.masked = false,
    this.keyboardType,
    this.autoComplete,
    this.normalize,
    this.placeholder,
    this.placeholderWidget,
    this.staticPrefix,
    this.staticSuffix,
    this.sizing = SeedSegmentedTextInputSizing.fit,
    this.align = SeedSegmentedTextInputAlign.start,
    this.readOnly = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.onFocus,
    this.onBlur,
  })  : assert(
          staticText != null || (length != null && length > 0),
          'Input segments require a positive length.',
        ),
        assert(
          staticText == null || length == null,
          'Static segments cannot define length.',
        );

  final int? length;
  final Widget? staticText;
  final bool masked;
  final TextInputType? keyboardType;
  final String? autoComplete;
  final String Function(String value)? normalize;
  final String? placeholder;
  final Widget? placeholderWidget;
  final Widget? staticPrefix;
  final Widget? staticSuffix;
  final SeedSegmentedTextInputSizing sizing;
  final SeedSegmentedTextInputAlign align;
  final bool readOnly;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final VoidCallback? onFocus;
  final VoidCallback? onBlur;

  bool get _isStatic => staticText != null;

  @override
  State<SeedSegmentedTextInputSegment> createState() =>
      _SeedSegmentedTextInputSegmentState();
}

class _SeedSegmentedTextInputSegmentState
    extends State<SeedSegmentedTextInputSegment> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  _SeedSegmentedTextInputState? _owner;
  int? _index;
  bool _focused = false;
  bool _syncing = false;
  String _lastText = '';
  TextSelection _lastSelection = const TextSelection.collapsed(offset: 0);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.addListener(_handleControllerChanged);
    _attachFocusNode();
  }

  void _attachFocusNode() {
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant SeedSegmentedTextInputSegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChanged);
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _attachFocusNode();
    }
    if (widget._isStatic) {
      _removeRegistration();
      return;
    }
    if (_owner != null && _index != null) {
      _owner!.registerSegment(_index!, _registration());
    }
    _syncValueFromOwner();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget._isStatic) {
      _removeRegistration();
      return;
    }
    final _SeedSegmentedTextInputState? owner =
        _SeedSegmentedTextInputScope.maybeOwnerOf(context);
    final int? index = _SegmentIndexScope.maybeOf(context)?.index;
    if (owner != _owner || index != _index) {
      _removeRegistration();
      _owner = owner;
      _index = index;
    }
    if (_owner != null && _index != null) {
      _owner!.registerSegment(_index!, _registration());
      _syncValueFromOwner();
    }
  }

  void _removeRegistration() {
    if (_owner != null && _index != null) {
      _owner!.unregisterSegment(_index!, this);
    }
    _owner = null;
    _index = null;
  }

  @override
  void dispose() {
    _removeRegistration();
    _controller.removeListener(_handleControllerChanged);
    _controller.dispose();
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  bool get _effectiveReadOnly =>
      (_owner?.widget.readOnly ?? false) || widget.readOnly;

  bool get _effectiveDisabled => _owner?.widget.disabled ?? false;

  _SegmentRegistration _registration() {
    return _SegmentRegistration(
      index: _index!,
      owner: this,
      length: widget.length!,
      masked: widget.masked,
      readOnly: _effectiveReadOnly,
      disabled: _effectiveDisabled,
      focusNode: _focusNode,
      controller: _controller,
    );
  }

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }
    final bool focused = _focusNode.hasFocus;
    if (focused != _focused) {
      setState(() {
        _focused = focused;
      });
      if (_owner != null && _index != null) {
        _owner!.setSegmentFocused(_index!, focused);
      }
      if (focused) {
        widget.onFocus?.call();
      } else {
        widget.onBlur?.call();
      }
    }
  }

  void _handleControllerChanged() {
    if (_syncing) {
      return;
    }
    TextEditingValue value = _controller.value;
    if (widget.masked && !_effectiveReadOnly) {
      final int end = value.text.length;
      final bool valid = value.selection.isValid;
      final bool atEnd =
          valid && value.selection.start == end && value.selection.end == end;
      final bool selectsAll = valid &&
          value.selection.start == 0 &&
          value.selection.end == end &&
          end > 0;
      if (valid && !atEnd && !selectsAll) {
        final TextSelection collapsed = TextSelection.collapsed(offset: end);
        _syncing = true;
        _controller.selection = collapsed;
        _syncing = false;
        value = _controller.value;
      }
    }
    if (value.text == _lastText && value.selection != _lastSelection) {
      _lastSelection = value.selection;
    }
  }

  void _syncValueFromOwner() {
    final _SeedSegmentedTextInputState? owner = _owner;
    final int? index = _index;
    if (owner == null || index == null) {
      return;
    }
    final String target = owner.valueAt(index);
    if (_controller.text == target) {
      _lastText = target;
      _lastSelection = _controller.selection.isValid
          ? _controller.selection
          : TextSelection.collapsed(offset: target.length);
      return;
    }
    final TextSelection selection = TextSelection.collapsed(
      offset: target.length,
    );
    _syncing = true;
    _controller.value = TextEditingValue(
      text: target,
      selection: selection,
      composing: TextRange.empty,
    );
    _syncing = false;
    _lastText = target;
    _lastSelection = selection;
  }

  void _applyControllerValue(String text, TextSelection selection) {
    _syncing = true;
    _controller.value = TextEditingValue(
      text: text,
      selection: selection,
      composing: TextRange.empty,
    );
    _syncing = false;
    _lastText = text;
    _lastSelection = selection;
  }

  String _normalizeValue(String value) {
    final String Function(String value)? custom = widget.normalize;
    if (custom != null) {
      return custom(value);
    }
    final TextInputType type = widget.keyboardType ?? TextInputType.number;
    if (type == TextInputType.number) {
      return value.replaceAll(RegExp(r'\D'), '');
    }
    return value;
  }

  bool get _isBirthDateAutofill {
    final String? autoComplete = widget.autoComplete;
    if (autoComplete == null) {
      return false;
    }
    return autoComplete.split(RegExp(r'\s+')).contains('bday');
  }

  static final RegExp _separatedDate = RegExp(
    r'^\s*(\d{4})\D+(\d{1,2})\D+(\d{1,2})\D*$',
  );
  static final RegExp _compactDate = RegExp(
    r'^\s*(\d{4})(\d{2})(\d{2})\s*$',
  );

  static String? _normalizeBirthDate(
    String value,
    int length, {
    bool allowCompact = true,
  }) {
    if (length != 6 && length != 8) {
      return null;
    }
    final RegExpMatch? match = _separatedDate.firstMatch(value) ??
        (allowCompact ? _compactDate.firstMatch(value) : null);
    if (match == null) {
      return null;
    }
    final String year = match.group(1)!;
    final String month = match.group(2)!.padLeft(2, '0');
    final String day = match.group(3)!.padLeft(2, '0');
    final String date = '$year$month$day';
    return length == 6 ? date.substring(2) : date;
  }

  void _commitSegment(int index, String text, TextSelection selection) {
    final _SeedSegmentedTextInputState? owner = _owner;
    if (owner == null) {
      return;
    }
    owner.setSegmentValues(<int, String>{index: text});
    _applyControllerValue(text, selection);
  }

  void _handleChanged(String raw) {
    if (_syncing) {
      return;
    }
    final _SeedSegmentedTextInputState? owner = _owner;
    final int? index = _index;
    final int? length = widget.length;
    if (owner == null || index == null || length == null) {
      return;
    }
    final String previous = owner.valueAt(index);
    final TextSelection previousSelection = _lastSelection.isValid
        ? _lastSelection
        : TextSelection.collapsed(offset: previous.length);
    final TextEditingValue current = _controller.value;
    final bool composing = current.composing.isValid &&
        current.composing.start != current.composing.end;
    if (composing) {
      final String normalized = _normalizeValue(raw);
      if (normalized.length <= length) {
        owner.setSegmentValues(<int, String>{index: normalized});
        if (normalized == raw) {
          _lastText = raw;
          _lastSelection = current.selection;
        } else {
          _applyControllerValue(
            normalized,
            TextSelection.collapsed(offset: normalized.length),
          );
        }
      } else {
        _applyControllerValue(previous, previousSelection);
      }
      return;
    }
    if (_isBirthDateAutofill) {
      final String? birthDate = _normalizeBirthDate(raw, length);
      if (birthDate != null) {
        owner.distributeFrom(index, birthDate);
        _syncValueFromOwner();
        return;
      }
    }
    final String normalized = _normalizeValue(raw);
    final int selectionStart =
        previousSelection.isValid ? previousSelection.start : previous.length;
    final int selectionEnd =
        previousSelection.isValid ? previousSelection.end : previous.length;
    final int replaced = selectionEnd - selectionStart;
    final int insertedLength = raw.length - (previous.length - replaced);
    if (insertedLength > 1) {
      if (selectionEnd < previous.length) {
        if (normalized.length > length) {
          _applyControllerValue(previous, previousSelection);
          return;
        }
        final int caret =
            (selectionStart + insertedLength).clamp(0, normalized.length);
        _commitSegment(
          index,
          normalized,
          TextSelection.collapsed(offset: caret),
        );
        return;
      }
      owner.distributeFrom(index, normalized);
      _syncValueFromOwner();
      return;
    }
    if (normalized.length > length) {
      _applyControllerValue(previous, previousSelection);
      return;
    }
    final bool typedAtEnd = previousSelection.isCollapsed &&
        previousSelection.end == previous.length &&
        normalized.length > previous.length;
    final int caret = current.selection.isValid
        ? current.selection.end.clamp(0, normalized.length)
        : normalized.length;
    _commitSegment(
      index,
      normalized,
      TextSelection.collapsed(offset: caret),
    );
    if (typedAtEnd && normalized.length == length) {
      final _SegmentRegistration? next = owner.nextSegment(index);
      if (next != null && !next.disabled) {
        owner.focusSegment(next.index, caret: 0);
      }
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final _SeedSegmentedTextInputState? owner = _owner;
    final int? index = _index;
    if (owner == null || index == null) {
      return KeyEventResult.ignored;
    }
    final HardwareKeyboard keyboard = HardwareKeyboard.instance;
    if (keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final String value = owner.valueAt(index);
    final bool readOnly = _effectiveReadOnly;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      if (value.isNotEmpty || readOnly) {
        return KeyEventResult.ignored;
      }
      final _SegmentRegistration? previous = owner.previousSegment(index);
      if (previous == null || previous.disabled) {
        return KeyEventResult.ignored;
      }
      if (!previous.readOnly) {
        final String previousValue = owner.valueAt(previous.index);
        final String nextValue = previousValue.isEmpty
            ? ''
            : previousValue.substring(0, previousValue.length - 1);
        owner.setSegmentValues(<int, String>{previous.index: nextValue});
      }
      owner.focusSegment(previous.index);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      final _SegmentRegistration? next = owner.nextSegment(index);
      if (next == null || next.disabled) {
        return KeyEventResult.ignored;
      }
      final TextSelection selection = _controller.selection;
      final bool collapsed = !selection.isValid || selection.isCollapsed;
      final bool atEnd = !selection.isValid || selection.end == value.length;
      if (!widget.masked && !(collapsed && atEnd)) {
        return KeyEventResult.ignored;
      }
      owner.focusSegment(next.index, caret: 0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      final _SegmentRegistration? previous = owner.previousSegment(index);
      if (previous == null || previous.disabled) {
        return KeyEventResult.ignored;
      }
      final TextSelection selection = _controller.selection;
      final bool collapsed = !selection.isValid || selection.isCollapsed;
      final bool atStart = !selection.isValid || selection.start == 0;
      if (!widget.masked && !(collapsed && atStart)) {
        return KeyEventResult.ignored;
      }
      owner.focusSegment(previous.index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildStaticContent(
    BuildContext context,
    SeedColors colors,
    SeedTypography typography,
    _SegmentedTextInputMetrics metrics,
    bool disabled,
  ) {
    final TextStyle style = metrics.textStyle.copyWith(
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      color: disabled ? colors.fgDisabled : colors.fgNeutral,
    );
    return ExcludeSemantics(
      child: DefaultTextStyle(
        style: style,
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          alignment: Alignment.centerLeft,
          child: widget.staticText!,
        ),
      ),
    );
  }

  Widget _buildStaticSide(
    Widget child,
    TextStyle style,
  ) {
    return ExcludeSemantics(
      child: DefaultTextStyle(
        style: style,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final _SeedSegmentedTextInputState? owner =
        _SeedSegmentedTextInputScope.maybeOwnerOf(context);
    final SeedSegmentedTextInputSize size =
        owner?.widget.size ?? SeedSegmentedTextInputSize.large;
    final _SegmentedTextInputMetrics metrics =
        _SegmentedTextInputMetrics.resolve(size);
    final bool disabled = owner?.widget.disabled ?? false;
    if (widget._isStatic) {
      final Widget staticContent = _buildStaticContent(
        context,
        colors,
        typography,
        metrics,
        disabled,
      );
      if (widget.align == SeedSegmentedTextInputAlign.center) {
        return Align(
          alignment: Alignment.center,
          widthFactor: 1,
          heightFactor: 1,
          child: staticContent,
        );
      }
      return staticContent;
    }
    final int index = _index ?? 0;
    final String value = owner?.valueAt(index) ?? '';
    final bool readOnly = _effectiveReadOnly;
    final bool invalid = owner?.widget.invalid ?? false;
    final bool required = owner?.widget.required ?? false;
    final int length = widget.length!;
    final Color valueColor = disabled ? colors.fgDisabled : colors.fgNeutral;
    final Color placeholderColor =
        disabled ? colors.fgDisabled : colors.fgPlaceholder;
    final Color staticColor = disabled ? colors.fgDisabled : colors.fgNeutral;
    final TextStyle baseStyle = metrics.textStyle.copyWith(
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final TextStyle placeholderStyle =
        baseStyle.copyWith(color: placeholderColor);
    final TextStyle staticStyle = baseStyle.copyWith(color: staticColor);
    final TextInputType keyboardType =
        widget.keyboardType ?? TextInputType.number;
    final Widget textField = TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: !disabled,
      readOnly: readOnly,
      autofocus: widget.autofocus,
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints:
          widget.autoComplete == null ? null : <String>[widget.autoComplete!],
      maxLines: 1,
      textAlign: TextAlign.start,
      style: baseStyle.copyWith(
        color: widget.masked ? colors.bgTransparent : valueColor,
      ),
      cursorColor: widget.masked ? colors.bgTransparent : colors.fgNeutral,
      onChanged: _handleChanged,
      decoration: const InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        filled: false,
      ),
    );
    final Widget keyFocus = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKeyEvent,
      child: textField,
    );
    final bool expandValue =
        widget.sizing == SeedSegmentedTextInputSizing.fill &&
            widget.align == SeedSegmentedTextInputAlign.start &&
            widget.staticSuffix == null;

    Widget valueContainer;
    if (widget.masked) {
      final double dotsWidth =
          _dotsInlinePadding * 2 + length * _dotSize + (length - 1) * _dotGap;
      final Widget dotsStack = SizedBox(
        width: dotsWidth,
        height: metrics.lineHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            _MaskedDots(
              count: length,
              filledCount: value.length.clamp(0, length),
              focused: _focused && !readOnly && !disabled,
              valueColor: valueColor,
              placeholderColor: placeholderColor,
              caretColor: colors.fgNeutral,
              caretWidth: metrics.caretWidth,
              caretHeight: metrics.caretHeight,
              lineHeight: metrics.lineHeight,
            ),
            Positioned.fill(child: keyFocus),
          ],
        ),
      );
      if (expandValue) {
        valueContainer = Expanded(child: dotsStack);
      } else {
        valueContainer = dotsStack;
      }
    } else {
      final Widget sizer = ExcludeSemantics(
        child: Opacity(
          opacity: 0,
          child: Text(
            '0' * length,
            maxLines: 1,
            softWrap: false,
            style: baseStyle,
          ),
        ),
      );
      Widget? placeholderContent;
      if (value.isEmpty) {
        if (widget.placeholderWidget != null) {
          placeholderContent = DefaultTextStyle(
            style: placeholderStyle,
            child: widget.placeholderWidget!,
          );
        } else if (widget.placeholder != null) {
          placeholderContent = Text(
            widget.placeholder!,
            maxLines: 1,
            softWrap: false,
            style: placeholderStyle,
          );
        }
      }
      final Widget? placeholderOverlay = placeholderContent == null
          ? null
          : IgnorePointer(
              child: ExcludeSemantics(child: placeholderContent),
            );
      final Alignment stackAlignment = widget.staticSuffix != null
          ? Alignment.centerRight
          : Alignment.centerLeft;
      final Widget textStack = Stack(
        alignment: stackAlignment,
        clipBehavior: Clip.none,
        children: <Widget>[
          sizer,
          if (placeholderOverlay != null) placeholderOverlay,
          Positioned.fill(child: keyFocus),
        ],
      );
      if (expandValue) {
        valueContainer = Expanded(child: textStack);
      } else {
        valueContainer = textStack;
      }
    }

    final List<Widget> segmentChildren = <Widget>[
      if (widget.staticPrefix != null) ...<Widget>[
        _buildStaticSide(widget.staticPrefix!, staticStyle),
        if (widget.staticPrefix is SeedSegmentedTextInputDots)
          const SizedBox(width: _staticGap),
      ],
      valueContainer,
      if (widget.staticSuffix != null) ...<Widget>[
        if (widget.staticSuffix is SeedSegmentedTextInputDots)
          const SizedBox(width: _staticGap),
        _buildStaticSide(widget.staticSuffix!, staticStyle),
      ],
    ];

    final Widget row = Row(
      mainAxisSize: widget.sizing == SeedSegmentedTextInputSizing.fill
          ? MainAxisSize.max
          : MainAxisSize.min,
      mainAxisAlignment: widget.align == SeedSegmentedTextInputAlign.center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: segmentChildren,
    );

    return Semantics(
      label: widget.semanticLabel,
      hint: value.isEmpty && !widget.masked ? widget.placeholder : null,
      enabled: !disabled,
      readOnly: readOnly,
      isRequired: required ? true : null,
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: row,
    );
  }
}

class SeedSegmentedTextInputSeparator extends StatelessWidget {
  const SeedSegmentedTextInputSeparator({
    super.key,
    this.text,
    this.child,
  })  : assert(
          text == null || child == null,
          'Provide either text or child, not both.',
        ),
        assert(
          text != null || child != null,
          'SeedSegmentedTextInputSeparator requires text or child.',
        );

  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final _SeedSegmentedTextInputState? owner =
        _SeedSegmentedTextInputScope.maybeOwnerOf(context);
    final SeedSegmentedTextInputSize size =
        owner?.widget.size ?? SeedSegmentedTextInputSize.large;
    final bool disabled = owner?.widget.disabled ?? false;
    final _SegmentedTextInputMetrics metrics =
        _SegmentedTextInputMetrics.resolve(size);
    final TextStyle style = metrics.textStyle.copyWith(
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      color: disabled ? colors.fgDisabled : colors.fgPlaceholder,
    );
    final Widget content = text != null
        ? Text(
            text!,
            maxLines: 1,
            softWrap: false,
            style: style,
          )
        : DefaultTextStyle(
            style: style,
            maxLines: 1,
            softWrap: false,
            child: child!,
          );
    return ExcludeSemantics(child: content);
  }
}

class SeedSegmentedTextInputSuffix extends StatelessWidget {
  const SeedSegmentedTextInputSuffix({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final _SeedSegmentedTextInputState? owner =
        _SeedSegmentedTextInputScope.maybeOwnerOf(context);
    final SeedSegmentedTextInputSize size =
        owner?.widget.size ?? SeedSegmentedTextInputSize.large;
    final _SegmentedTextInputMetrics metrics =
        _SegmentedTextInputMetrics.resolve(size);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: metrics.suffixPaddingStart),
      child: child,
    );
  }
}

class SeedSegmentedTextInputDots extends StatelessWidget {
  const SeedSegmentedTextInputDots({
    super.key,
    required this.count,
  }) : assert(count >= 0);

  final int count;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final Color color =
        DefaultTextStyle.of(context).style.color ?? colors.fgNeutral;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _dotGap,
        children: List<Widget>.generate(
          count,
          (int _) => Container(
            width: _dotSize,
            height: _dotSize,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _MaskedDots extends StatelessWidget {
  const _MaskedDots({
    required this.count,
    required this.filledCount,
    required this.focused,
    required this.valueColor,
    required this.placeholderColor,
    required this.caretColor,
    required this.caretWidth,
    required this.caretHeight,
    required this.lineHeight,
  });

  final int count;
  final int filledCount;
  final bool focused;
  final Color valueColor;
  final Color placeholderColor;
  final Color caretColor;
  final double caretWidth;
  final double caretHeight;
  final double lineHeight;

  @override
  Widget build(BuildContext context) {
    final double step = _dotSize + _dotGap;
    final double dotTop = (lineHeight - _dotSize) / 2;
    final double caretTop = (lineHeight - caretHeight) / 2;
    final int caretIndex = filledCount;
    final double caretLeft =
        _dotsInlinePadding + step * caretIndex - _dotGap / 2 - caretWidth / 2;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            for (int index = 0; index < count; index++)
              Positioned(
                left: _dotsInlinePadding + step * index,
                top: dotTop,
                child: Container(
                  width: _dotSize,
                  height: _dotSize,
                  decoration: BoxDecoration(
                    color: index < filledCount ? valueColor : placeholderColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (focused)
              Positioned(
                left: caretLeft,
                top: caretTop,
                child: Container(
                  key: const ValueKey<String>(
                    'seed_segmented_text_input_caret',
                  ),
                  width: caretWidth,
                  height: caretHeight,
                  decoration: BoxDecoration(
                    color: caretColor,
                    borderRadius: BorderRadius.circular(caretWidth),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedTextInputMetrics {
  const _SegmentedTextInputMetrics({
    required this.minHeight,
    required this.paddingX,
    required this.radius,
    required this.lineHeight,
    required this.textStyle,
    required this.caretWidth,
    required this.caretHeight,
    required this.suffixPaddingStart,
  });

  final double minHeight;
  final double paddingX;
  final double radius;
  final double lineHeight;
  final TextStyle textStyle;
  final double caretWidth;
  final double caretHeight;
  final double suffixPaddingStart;

  static _SegmentedTextInputMetrics resolve(SeedSegmentedTextInputSize size) {
    switch (size) {
      case SeedSegmentedTextInputSize.large:
        return _SegmentedTextInputMetrics(
          minHeight: 52,
          paddingX: _dimensionX4,
          radius: SeedRadii.standard.r3,
          lineHeight: 22,
          textStyle: SeedTypography.fromScale(
            5,
            weight: SeedTypography.regular,
          ),
          caretWidth: 1.5,
          caretHeight: 20,
          suffixPaddingStart: 10,
        );
      case SeedSegmentedTextInputSize.medium:
        return _SegmentedTextInputMetrics(
          minHeight: 40,
          paddingX: 14,
          radius: SeedRadii.standard.r2,
          lineHeight: 19,
          textStyle: SeedTypography.fromScale(
            4,
            weight: SeedTypography.regular,
          ),
          caretWidth: 1,
          caretHeight: 17,
          suffixPaddingStart: _dimensionX2,
        );
    }
  }
}

class _SegmentedTextRequiredIndicator extends StatelessWidget {
  const _SegmentedTextRequiredIndicator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(6),
      painter: _SegmentedTextRequiredIndicatorPainter(color: color),
    );
  }
}

class _SegmentedTextRequiredIndicatorPainter extends CustomPainter {
  const _SegmentedTextRequiredIndicatorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Path path = Path()
      ..moveTo(3.75002, 1.55859)
      ..lineTo(4.41318, 1.09468)
      ..cubicTo(4.75243, 0.857361, 5.21982, 0.939865, 5.45732, 1.27899)
      ..cubicTo(5.69499, 1.61836, 5.61243, 2.08615, 5.27295, 2.32366)
      ..lineTo(4.30763, 2.99902)
      ..lineTo(5.27372, 3.67612)
      ..cubicTo(5.61285, 3.91381, 5.69517, 4.38137, 5.45761, 4.72059)
      ..cubicTo(5.21999, 5.0599, 4.7523, 5.14233, 4.41299, 4.90471)
      ..lineTo(3.75002, 4.44043)
      ..lineTo(3.75002, 5.25)
      ..cubicTo(3.75002, 5.66421, 3.41423, 6, 3.00002, 6)
      ..cubicTo(2.5858, 6, 2.25002, 5.66421, 2.25002, 5.25)
      ..lineTo(2.25002, 4.44043)
      ..lineTo(1.58704, 4.90471)
      ..cubicTo(1.24773, 5.14233, 0.780041, 5.0599, 0.542418, 4.72059)
      ..cubicTo(0.304856, 4.38137, 0.387176, 3.91381, 0.726309, 3.67612)
      ..lineTo(1.6924, 2.99902)
      ..lineTo(0.727079, 2.32366)
      ..cubicTo(0.387603, 2.08615, 0.305043, 1.61836, 0.542707, 1.27899)
      ..cubicTo(0.780206, 0.939865, 1.2476, 0.857361, 1.58685, 1.09468)
      ..lineTo(2.25002, 1.55859)
      ..lineTo(2.25002, 0.75)
      ..cubicTo(2.25002, 0.335786, 2.5858, 0, 3.00002, 0)
      ..cubicTo(3.41423, 0, 3.75002, 0.335786, 3.75002, 0.75)
      ..close();
    canvas.save();
    canvas.scale(size.width / 6, size.height / 6);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _SegmentedTextRequiredIndicatorPainter oldDelegate,
  ) {
    return oldDelegate.color != color;
  }
}
