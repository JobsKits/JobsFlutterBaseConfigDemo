import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'form_ui.dart' show withCupertinoInputSurface;
import 'platform.dart';
import 'selection_surface_ui.dart';

// 作用：适配下拉选项、输入控制与表单校验。

extension MaterialDropdownButtonFormFieldUi<T>
    on material.DropdownButtonFormField<T> {
  Widget get ui => useCupertinoUi ? withCupertinoInputSurface(this) : this;
}

extension MaterialDropdownMenuFormFieldUi<T>
    on material.DropdownMenuFormField<T> {
  Widget get ui => useCupertinoUi ? withCupertinoInputSurface(this) : this;
}

extension MaterialDropdownMenuUi<T> on material.DropdownMenu<T> {
  /// Uses a Cupertino input and anchored menu while keeping the menu controller.
  Widget get ui {
    if (!useCupertinoUi ||
        decorationBuilder != null ||
        inputDecorationTheme != null ||
        menuStyle != null ||
        dropdownMenuEntries.any((entry) => entry.style != null)) {
      return this;
    }
    return _CupertinoDropdownMenu(this);
  }
}

class _CupertinoDropdownMenu<T> extends StatefulWidget {
  _CupertinoDropdownMenu(this.source)
    : super(
        key: source.key,
      );

  final material.DropdownMenu<T> source;

  @override
  State<_CupertinoDropdownMenu<T>> createState() =>
      _CupertinoDropdownMenuState<T>();
}

class _CupertinoDropdownMenuState<T> extends State<_CupertinoDropdownMenu<T>>
    with RestorationMixin {
  final _ownedMenu = MenuController();
  final _ownedFocus = FocusNode();
  RestorableTextEditingController? _ownedText;
  String? _query;
  int? _highlight;

  material.DropdownMenu<T> get _source => widget.source;

  MenuController get _menu => _source.menuController ?? _ownedMenu;

  FocusNode get _focus => _source.focusNode ?? _ownedFocus;

  TextEditingController get _text => _source.controller ?? _ownedText!.value;

  bool get _readOnly =>
      _source.selectOnly ||
      !(_source.focusNode?.canRequestFocus ??
          _source.requestFocusOnTap ??
          false);

  @override
  String? get restorationId => _source.restorationId;

  @override
  void initState() {
    super.initState();
    if (_source.controller == null) {
      _createTextController();
    }
    _syncInitialSelection();
  }

  @override
  void didUpdateWidget(covariant _CupertinoDropdownMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.source;
    if (old.controller != _source.controller) {
      if (_source.controller == null) {
        _createTextController(old.controller?.value);
      } else if (_ownedText case final owned?) {
        unregisterFromRestoration(owned);
        owned.dispose();
        _ownedText = null;
      }
    }
    if (old.initialSelection != _source.initialSelection) {
      _syncInitialSelection();
    }
    if (old.dropdownMenuEntries != _source.dropdownMenuEntries ||
        old.enableFilter != _source.enableFilter ||
        old.enableSearch != _source.enableSearch) {
      _clearInteraction();
    }
    if (old.enabled && !_source.enabled && _menu.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_source.enabled) _menu.close();
      });
    }
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_ownedText case final owned?) {
      registerForRestoration(owned, 'controller');
    }
  }

  @override
  void dispose() {
    _ownedText?.dispose();
    _ownedFocus.dispose();
    super.dispose();
  }

  void _createTextController([TextEditingValue? previous]) {
    final owned = previous == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(previous);
    _ownedText = owned;
    if (!restorePending) registerForRestoration(owned, 'controller');
  }

  void _syncInitialSelection() {
    for (final entry in _source.dropdownMenuEntries) {
      if (entry.value == _source.initialSelection) {
        _writeLabel(entry.label);
        return;
      }
    }
  }

  void _writeLabel(String label) {
    _text.value = TextEditingValue(
      text: label,
      selection: TextSelection.collapsed(
        offset: label.length,
      ),
    );
  }

  void _clearInteraction() {
    _query = null;
    _highlight = null;
  }

  List<material.DropdownMenuEntry<T>> _entries() {
    final entries = _source.dropdownMenuEntries;
    final query = _query;
    if (query == null || !_source.enableFilter) return entries;
    if (_source.filterCallback case final filter?) {
      return filter(entries, query);
    }
    final lowerQuery = query.toLowerCase();
    return entries
        .where((entry) => entry.label.toLowerCase().contains(lowerQuery))
        .toList();
  }

  int? _highlightedIndex(List<material.DropdownMenuEntry<T>> entries) {
    final highlight = _highlight;
    if (highlight != null &&
        highlight < entries.length &&
        entries[highlight].enabled) {
      return highlight;
    }
    final query = _query;
    if (query == null || !_source.enableSearch) return null;
    final index = switch (_source.searchCallback) {
      final search? => search(entries, query),
      null when query.isEmpty => null,
      null => entries.indexWhere(
        (entry) => entry.label.toLowerCase().contains(query.toLowerCase()),
      ),
    };
    return index != null &&
            index >= 0 &&
            index < entries.length &&
            entries[index].enabled
        ? index
        : null;
  }

  void _toggleMenu() {
    if (_menu.isOpen) {
      _menu.close();
    } else {
      _clearInteraction();
      _menu.open();
    }
  }

  void _changeQuery(String value) {
    setState(() {
      _query = value;
      _highlight = null;
    });
    if (!_menu.isOpen) _menu.open();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_source.enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (_menu.isOpen) {
        _submit();
        return KeyEventResult.handled;
      }
      if (_readOnly) {
        _toggleMenu();
        return KeyEventResult.handled;
      }
    }
    if (!_menu.isOpen ||
        (key != LogicalKeyboardKey.arrowUp &&
            key != LogicalKeyboardKey.arrowDown)) {
      return KeyEventResult.ignored;
    }
    final entries = _entries();
    if (!entries.any((entry) => entry.enabled)) return KeyEventResult.ignored;
    final forward = key == LogicalKeyboardKey.arrowDown;
    final step = forward ? 1 : -1;
    var index = _highlightedIndex(entries) ?? (forward ? -1 : 0);
    do {
      index = (index + step) % entries.length;
    } while (!entries[index].enabled);
    setState(() => _highlight = index);
    _writeLabel(entries[index].label);
    return KeyEventResult.handled;
  }

  void _submit() {
    if (!_menu.isOpen) return;
    final entries = _entries();
    final highlighted = _highlightedIndex(entries);
    if (highlighted != null) {
      final entry = entries[highlighted];
      _writeLabel(entry.label);
      _source.onSelected?.call(entry.value);
    } else {
      _source.onSelected?.call(null);
    }
    _menu.close();
  }

  void _select(material.DropdownMenuEntry<T> entry) {
    _writeLabel(entry.label);
    _source.onSelected?.call(entry.value);
    if (!mounted) return;
    switch (_source.closeBehavior) {
      case material.DropdownMenuCloseBehavior.all:
        var highest = _menu;
        context.visitAncestorElements((element) {
          highest = switch (element.widget) {
            RawMenuAnchor(
              :final controller,
            ) =>
              controller,
            RawMenuAnchorGroup(
              :final controller,
            ) =>
              controller,
            _ => highest,
          };
          return true;
        });
        highest.close();
      case material.DropdownMenuCloseBehavior.self:
        _menu.close();
      case material.DropdownMenuCloseBehavior.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = _source;
    Widget result = RawMenuAnchor(
      controller: _menu,
      childFocusNode: _focus,
      onOpenRequested: (_, show) {
        if (source.enabled) show();
      },
      onClose: _clearInteraction,
      overlayBuilder: _buildMenu,
      builder:
          (
            context,
            controller,
            child,
          ) {
            final open = MenuController.maybeIsOpenOf(context) ?? false;
            final suffix = open
                ? source.selectedTrailingIcon ??
                      const Icon(cupertino.CupertinoIcons.chevron_up)
                : source.trailingIcon ??
                      const Icon(cupertino.CupertinoIcons.chevron_down);
            return Focus(
              canRequestFocus: false,
              onKeyEvent: _handleKey,
              child: Semantics(
                enabled: source.enabled,
                expanded: open,
                button: _readOnly,
                onExpand: source.enabled && !open ? _toggleMenu : null,
                onCollapse: source.enabled && open ? _toggleMenu : null,
                child: cupertino.CupertinoTextField(
                  controller: _text,
                  focusNode: _focus,
                  placeholder: source.hintText,
                  enabled: source.enabled,
                  readOnly: _readOnly,
                  enableInteractiveSelection: !_readOnly,
                  maxLines: source.maxLines,
                  textAlign: source.textAlign,
                  textAlignVertical: TextAlignVertical.center,
                  keyboardType: source.keyboardType,
                  textInputAction: source.textInputAction,
                  cursorHeight: source.cursorHeight,
                  scrollPadding: source.scrollPadding,
                  inputFormatters: source.inputFormatters,
                  style: source.textStyle,
                  prefix: source.leadingIcon,
                  suffix: source.showTrailingIcon
                      ? cupertino.CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          minimumSize: const Size.square(44),
                          focusNode: source.trailingIconFocusNode,
                          onPressed: source.enabled ? _toggleMenu : null,
                          child: suffix,
                        )
                      : null,
                  onTap: source.enabled ? _toggleMenu : null,
                  onChanged: _changeQuery,
                  onSubmitted: (_) => _submit(),
                ),
              ),
            );
          },
    );
    if (source.width case final width?) {
      result = SizedBox(
        width: width,
        child: result,
      );
    }
    if (source.expandedInsets case final insets?) {
      result = Padding(
        padding: insets,
        child: result,
      );
    }
    if (source.label != null ||
        source.helperText != null ||
        source.errorText != null) {
      final secondary = cupertino.CupertinoDynamicColor.resolve(
        cupertino.CupertinoColors.secondaryLabel,
        context,
      );
      final error = cupertino.CupertinoDynamicColor.resolve(
        cupertino.CupertinoColors.systemRed,
        context,
      );
      result = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          ?source.label,
          result,
          if (source.errorText case final message?)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(
                  color: error,
                ),
              ),
            )
          else if (source.helperText case final message?)
            Text(
              message,
              style: TextStyle(
                color: secondary,
              ),
            ),
        ],
      );
    }
    return result;
  }

  Widget _buildMenu(BuildContext context, RawMenuOverlayInfo info) {
    const edge = 8.0;
    const gap = 4.0;
    final anchor = info.anchorRect;
    final size = info.overlaySize;
    final entries = _entries();
    final highlighted = _highlightedIndex(entries);
    final width = math.min(
      anchor.width,
      math.max(
        0.0,
        size.width - 2 * edge,
      ),
    );
    final inputInsets = MediaQuery.viewInsetsOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    final bottom =
        size.height -
        math.max(
          inputInsets.bottom,
          safePadding.bottom,
        ) -
        edge;
    final top = safePadding.top + edge;
    final offset = _source.alignmentOffset ?? Offset.zero;
    final direction = Directionality.of(context);
    final directPosition = info.position;
    final desiredLeft = directPosition == null
        ? anchor.left +
              (direction == TextDirection.ltr ? offset.dx : -offset.dx)
        : anchor.left + directPosition.dx;
    final desiredTop = directPosition == null
        ? anchor.bottom + gap + offset.dy
        : anchor.top + directPosition.dy;
    final below = math.max(
      0.0,
      bottom - desiredTop,
    );
    final above = math.max(
      0.0,
      anchor.top - gap - top,
    );
    final expectedHeight = math.min(
      _source.menuHeight ?? 280.0,
      entries.length * 44.0 + 8,
    );
    final placeAbove =
        directPosition == null && below < expectedHeight && above > below;
    final height = math.min(
      expectedHeight,
      placeAbove ? above : below,
    );
    if (width <= 0 || height <= 0) return const SizedBox.shrink();
    final left = desiredLeft
        .clamp(
          edge,
          size.width - edge - width,
        )
        .toDouble();
    final position = placeAbove
        ? anchor.top - gap - height
        : math.max(top, desiredTop);
    final background = cupertino.CupertinoDynamicColor.resolve(
      cupertino.CupertinoColors.secondarySystemGroupedBackground,
      context,
    );
    final separator = cupertino.CupertinoDynamicColor.resolve(
      cupertino.CupertinoColors.separator,
      context,
    );
    final activeColor = cupertino.CupertinoDynamicColor.resolve(
      cupertino.CupertinoColors.tertiarySystemFill,
      context,
    );

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
            left: left,
            top: position,
            width: width,
            child: TapRegion(
              groupId: info.tapRegionGroupId,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(
                    color: separator,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: height,
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                    shrinkWrap: true,
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return Semantics(
                        enabled: entry.enabled && _source.enabled,
                        selected: highlighted == index,
                        child: ColoredBox(
                          color: highlighted == index
                              ? activeColor
                              : const Color(0x00000000),
                          child: cupertino.CupertinoButton(
                            alignment: AlignmentDirectional.centerStart,
                            minimumSize: const Size.square(44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            onPressed: entry.enabled && _source.enabled
                                ? () => _select(entry)
                                : null,
                            child: Row(
                              spacing: 8,
                              children: [
                                ?entry.leadingIcon,
                                Expanded(
                                  child: entry.labelWidget ?? Text(entry.label),
                                ),
                                ?entry.trailingIcon,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dropdown form configuration shared by Material and Cupertino presentation.
///
/// Stock [material.DropdownButtonFormField] and [material.DropdownMenuFormField]
/// conceal part of their editor configuration in builders tied to private state.
class JobsAdaptiveDropdownFormField<T> {
  const JobsAdaptiveDropdownFormField({
    required this.items,
    this.key,
    this.initialValue,
    this.enabled,
    this.onChanged,
    this.onTap,
    this.onSaved,
    this.validator,
    this.errorBuilder,
    this.forceErrorText,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.hint,
    this.disabledHint,
    this.selectedItemBuilder,
    this.decoration = const material.InputDecoration(),
    this.focusNode,
    this.autofocus = false,
    this.barrierDismissible = true,
  });

  final List<material.DropdownMenuItem<T>> items;
  final Key? key;
  final T? initialValue;
  final bool? enabled;
  final ValueChanged<T?>? onChanged;
  final VoidCallback? onTap;
  final FormFieldSetter<T>? onSaved;
  final FormFieldValidator<T>? validator;
  final FormFieldErrorBuilder? errorBuilder;
  final String? forceErrorText;
  final AutovalidateMode autovalidateMode;
  final Widget? hint;
  final Widget? disabledHint;
  final material.DropdownButtonBuilder? selectedItemBuilder;
  final material.InputDecoration decoration;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool barrierDismissible;

  FormField<T> get ui {
    if (useCupertinoUi) return _CupertinoDropdownFormField(this);
    return material.DropdownButtonFormField<T>(
      key: key,
      items: items,
      initialValue: initialValue,
      enabled: enabled,
      onChanged: onChanged,
      onTap: onTap,
      onSaved: onSaved,
      validator: validator,
      errorBuilder: errorBuilder,
      forceErrorText: forceErrorText,
      autovalidateMode: autovalidateMode,
      hint: hint,
      disabledHint: disabledHint,
      selectedItemBuilder: selectedItemBuilder,
      decoration: decoration,
      focusNode: focusNode,
      autofocus: autofocus,
      barrierDismissible: barrierDismissible,
    );
  }
}

class _CupertinoDropdownFormField<T> extends FormField<T> {
  _CupertinoDropdownFormField(JobsAdaptiveDropdownFormField<T> config)
    : source = config,
      super(
        key: config.key,
        initialValue: config.initialValue,
        enabled: config.enabled ?? true,
        onSaved: config.onSaved,
        validator: config.validator,
        errorBuilder: config.errorBuilder,
        forceErrorText: config.forceErrorText,
        autovalidateMode: config.autovalidateMode,
        builder: (field) => _buildField(config, field),
      );

  final JobsAdaptiveDropdownFormField<T> source;

  @override
  FormFieldState<T> createState() => _CupertinoDropdownFormFieldState<T>();
}

class _CupertinoDropdownFormFieldState<T> extends FormFieldState<T> {
  JobsAdaptiveDropdownFormField<T> get _source =>
      (widget as _CupertinoDropdownFormField<T>).source;

  @override
  void didUpdateWidget(covariant _CupertinoDropdownFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      setValue(widget.initialValue);
    }
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    _source.onChanged?.call(value);
  }

  @override
  void reset() {
    super.reset();
    _source.onChanged?.call(value);
  }
}

Widget _buildField<T>(
  JobsAdaptiveDropdownFormField<T> source,
  FormFieldState<T> field,
) {
  final decoration = source.decoration;
  final enabled = source.enabled ?? (source.onChanged != null);
  final issue = field.errorText ?? decoration.errorText;
  final value = source.items.any((item) => item.value == field.value)
      ? field.value
      : null;
  final hint =
      source.hint ??
      (decoration.hintText == null ? null : Text(decoration.hintText!));

  return cupertino.CupertinoFormRow(
    padding: decoration.contentPadding,
    prefix:
        decoration.label ??
        (decoration.labelText == null ? null : Text(decoration.labelText!)),
    helper:
        decoration.helper ??
        (decoration.helperText == null ? null : Text(decoration.helperText!)),
    error: issue != null
        ? field.widget.errorBuilder?.call(field.context, issue) ?? Text(issue)
        : decoration.error,
    child: material.DropdownButton<T>(
      items: source.items,
      value: value,
      onChanged: enabled ? field.didChange : null,
      hint: hint,
      disabledHint: source.disabledHint ?? hint,
      selectedItemBuilder: source.selectedItemBuilder,
      onTap: source.onTap,
      focusNode: source.focusNode,
      autofocus: source.autofocus,
      barrierDismissible: source.barrierDismissible,
    ).ui,
  );
}
