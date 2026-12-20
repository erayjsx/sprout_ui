import 'dart:ui' show SemanticsInputType;

import 'package:flutter/services.dart'
    show LengthLimitingTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_app_bar.dart';
import 'seed_press_surface.dart';

const double _barHeight = 56;
const double _barPaddingX = 6;
const double _inputHeight = 44;
const double _inputPaddingLeft = 16;
const double _inputPaddingRight = 4;
const double _clearPadding = 12;
const double _clearIconSize = 20;
const String _defaultSemanticLabel = '검색';
const String _defaultClearButtonLabel = '지우기';
const String _defaultBackButtonLabel = '뒤로';
const String _defaultCloseLabel = '닫기';

class SeedSearchBar extends StatefulWidget {
  const SeedSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.onValueChange,
    this.onSubmitted,
    this.onSubmit,
    this.onClear,
    this.onTap,
    this.onTapOutside,
    this.placeholder,
    this.semanticLabel = _defaultSemanticLabel,
    this.clearButtonLabel = _defaultClearButtonLabel,
    this.onBack,
    this.showBackButton = false,
    this.backButtonSemanticLabel = _defaultBackButtonLabel,
    this.onClose,
    this.closeLabel = _defaultCloseLabel,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.blurOnSubmit = true,
    this.maxLength,
    this.inputFormatters,
    this.keyboardType,
    this.textInputAction = TextInputAction.search,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onValueChange;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onSubmit;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final TapRegionCallback? onTapOutside;
  final String? placeholder;
  final String semanticLabel;
  final String clearButtonLabel;
  final VoidCallback? onBack;
  final bool showBackButton;
  final String backButtonSemanticLabel;
  final VoidCallback? onClose;
  final String closeLabel;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool blurOnSubmit;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;

  @override
  State<SeedSearchBar> createState() => _SeedSearchBarState();
}

class _SeedSearchBarState extends State<SeedSearchBar> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  late FocusNode _clearFocusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _attachController();
    _attachFocusNode();
    _clearFocusNode = FocusNode(debugLabel: 'SeedSearchBarClear');
  }

  void _attachController() {
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = TextEditingController(text: widget.initialValue ?? '');
      _ownsController = true;
    }
    _controller.addListener(_handleTextChanged);
  }

  void _attachFocusNode() {
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
      _ownsFocusNode = false;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
  }

  @override
  void didUpdateWidget(covariant SeedSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleTextChanged);
      if (_ownsController) {
        _controller.dispose();
      }
      _attachController();
    }
    if (oldWidget.focusNode != widget.focusNode) {
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _attachFocusNode();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    _clearFocusNode.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleChanged(String value) {
    widget.onChanged?.call(value);
    widget.onValueChange?.call(value);
  }

  void _handleEditingComplete() {
    _controller.clearComposing();
  }

  void _handleSubmitted(String value) {
    widget.onSubmitted?.call(value);
    widget.onSubmit?.call(value);
    if (widget.blurOnSubmit) {
      _focusNode.unfocus();
    }
  }

  void _handleClear() {
    if (!widget.enabled || widget.readOnly) {
      return;
    }
    final bool hadFocus = _focusNode.hasFocus || _clearFocusNode.hasFocus;
    _controller.clear();
    _handleChanged('');
    widget.onClear?.call();
    if (hadFocus) {
      _focusNode.requestFocus();
    }
  }

  void _handleClose() {
    if (widget.onClose != null) {
      widget.onClose!.call();
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool showBack = widget.showBackButton || widget.onBack != null;
    final double topInset = media.padding.top;
    final double totalHeight = _barHeight + topInset;
    final Widget searchInput = _buildSearchInput(colors, radii);

    final Widget bar = ColoredBox(
      color: colors.bgLayerFloating,
      child: SizedBox(
        height: totalHeight,
        child: Padding(
          padding: EdgeInsets.only(
            top: topInset,
            left: media.padding.left + _barPaddingX,
            right: media.padding.right + _barPaddingX,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (showBack)
                SeedAppBarBackButton(
                  key: const ValueKey<String>('seed_search_bar_back_button'),
                  onPressed: widget.onBack,
                  semanticLabel: widget.backButtonSemanticLabel,
                ),
              Expanded(child: searchInput),
              SeedAppBarTextButton(
                key: const ValueKey<String>('seed_search_bar_close_button'),
                label: widget.closeLabel,
                onPressed: _handleClose,
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: bar,
    );
  }

  Widget _buildSearchInput(SeedColors colors, SeedRadii radii) {
    final bool isDisabled = !widget.enabled;
    final Color valueColor = isDisabled ? colors.fgDisabled : colors.fgNeutral;
    final Color placeholderColor =
        isDisabled ? colors.fgDisabled : colors.fgPlaceholder;
    final TextStyle textStyle = SeedTypography.fromScale(
      6,
      weight: SeedTypography.regular,
    );
    final List<TextInputFormatter>? resolvedFormatters =
        (widget.inputFormatters == null && widget.maxLength == null)
            ? null
            : <TextInputFormatter>[
                ...?widget.inputFormatters,
                if (widget.maxLength != null)
                  LengthLimitingTextInputFormatter(widget.maxLength),
              ];
    final bool showClear =
        widget.enabled && !widget.readOnly && _controller.text.isNotEmpty;

    final Widget textField = TextField(
      key: const ValueKey<String>('seed_search_bar_input'),
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: false,
      keyboardType: widget.keyboardType ?? TextInputType.text,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: resolvedFormatters,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      maxLines: 1,
      minLines: 1,
      onChanged: _handleChanged,
      onEditingComplete: _handleEditingComplete,
      onSubmitted: _handleSubmitted,
      onTap: widget.onTap,
      onTapOutside: widget.onTapOutside ??
          (PointerDownEvent _) {
            _focusNode.unfocus();
          },
      style: textStyle.copyWith(color: valueColor),
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: textStyle.copyWith(color: placeholderColor),
        hintMaxLines: 1,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        filled: false,
      ),
    );

    final Widget labeledInput = Semantics(
      label: widget.semanticLabel,
      inputType: SemanticsInputType.search,
      child: textField,
    );

    final Widget inputContainer = Container(
      key: const ValueKey<String>('seed_search_bar_input_root'),
      height: _inputHeight,
      padding: const EdgeInsets.only(
        left: _inputPaddingLeft,
        right: _inputPaddingRight,
      ),
      decoration: BoxDecoration(
        color: colors.bgNeutralWeak,
        borderRadius: BorderRadius.circular(radii.r25),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: labeledInput),
          if (showClear)
            SeedPressSurface(
              key: const ValueKey<String>('seed_search_bar_clear_button'),
              onTap: _handleClear,
              enabled: true,
              backgroundColor: colors.bgTransparent,
              pressedBackgroundColor: colors.bgTransparent,
              borderRadius: BorderRadius.circular(radii.full),
              padding: const EdgeInsets.all(_clearPadding),
              semanticLabel: widget.clearButtonLabel,
              isButton: true,
              focusNode: _clearFocusNode,
              child: Icon(
                Icons.cancel,
                size: _clearIconSize,
                color: colors.fgNeutralSubtle,
              ),
            ),
        ],
      ),
    );

    return TextFieldTapRegion(child: inputContainer);
  }
}
