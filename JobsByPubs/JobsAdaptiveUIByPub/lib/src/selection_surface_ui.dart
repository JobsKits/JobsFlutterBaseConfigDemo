import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';
import 'slot_ui.dart' show MaterialPopupMenuDividerUi, isPlatformPopupMenuItem;

// 作用：适配滚轮选择器、下拉按钮和弹出选项菜单。

extension CupertinoPickerUi on cupertino.CupertinoPicker {
  /// Uses a Material-styled wheel on Android with the same selection delegate.
  Widget get ui => useMaterialUi ? _MaterialPicker(this) : this;
}

class _MaterialPicker extends StatefulWidget {
  _MaterialPicker(this.source)
    : super(
        key: source.key,
      );

  final cupertino.CupertinoPicker source;

  @override
  State<_MaterialPicker> createState() => _MaterialPickerState();
}

class _MaterialPickerState extends State<_MaterialPicker> {
  FixedExtentScrollController? _ownedController;

  FixedExtentScrollController get _controller =>
      widget.source.scrollController ??
      (_ownedController ??= FixedExtentScrollController());

  void _selectItem(int index) {
    _controller.animateToItem(
      index,
      duration: const Duration(
        milliseconds: 220,
      ),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final theme = material.Theme.of(context);
    final colors = theme.colorScheme;
    final selectionOverlay = source.selectionOverlay;
    final defaultOverlay =
        selectionOverlay is cupertino.CupertinoPickerDefaultSelectionOverlay
        ? DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: colors.outlineVariant,
                ),
              ),
              color: colors.primaryContainer.withValues(
                alpha: 0.18,
              ),
            ),
          )
        : selectionOverlay;

    return ColoredBox(
      color:
          cupertino.CupertinoDynamicColor.maybeResolve(
            source.backgroundColor,
            context,
          ) ??
          colors.surface,
      child: DefaultTextStyle(
        style: theme.textTheme.titleMedium!.copyWith(
          color: colors.onSurface,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListWheelScrollView.useDelegate(
              controller: _controller,
              physics: const FixedExtentScrollPhysics(),
              // A flatter wheel leaves the rows readable as a Material list.
              diameterRatio: source.diameterRatio.clamp(3.0, double.infinity),
              offAxisFraction: source.offAxisFraction,
              useMagnifier: source.useMagnifier,
              magnification: source.magnification,
              itemExtent: source.itemExtent,
              squeeze: source.squeeze,
              onSelectedItemChanged: source.onSelectedItemChanged,
              changeReportingBehavior: source.changeReportingBehavior,
              childDelegate: _MaterialPickerDelegate(
                source.childDelegate,
                _selectItem,
              ),
            ),
            if (defaultOverlay != null)
              IgnorePointer(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    height:
                        source.itemExtent *
                        (source.useMagnifier ? source.magnification : 1),
                    child: defaultOverlay,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MaterialPickerDelegate implements ListWheelChildDelegate {
  const _MaterialPickerDelegate(
    this.source,
    this.onTap,
  );

  final ListWheelChildDelegate source;
  final ValueChanged<int> onTap;

  @override
  Widget? build(BuildContext context, int index) {
    final child = source.build(context, index);
    if (child == null) {
      return null;
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => onTap(index),
      child: child,
    );
  }

  @override
  int? get estimatedChildCount => source.estimatedChildCount;

  @override
  int trueIndexOf(int index) => source.trueIndexOf(index);

  @override
  bool shouldRebuild(covariant _MaterialPickerDelegate oldDelegate) {
    return source.runtimeType != oldDelegate.source.runtimeType ||
        source.shouldRebuild(oldDelegate.source) ||
        onTap != oldDelegate.onTap;
  }
}

extension DropdownButtonUi<T> on material.DropdownButton<T> {
  /// Presents the current choices in an iOS action sheet. Dropdown-specific
  /// sizing, elevation and decoration follow the sheet's presentation.
  Widget get ui => useCupertinoUi ? _CupertinoDropdown(this) : this;
}

class _CupertinoDropdown<T> extends StatefulWidget {
  _CupertinoDropdown(this.source)
    : super(
        key: source.key,
      );

  final material.DropdownButton<T> source;

  @override
  State<_CupertinoDropdown<T>> createState() => _CupertinoDropdownState<T>();
}

class _CupertinoDropdownState<T> extends State<_CupertinoDropdown<T>> {
  bool _showing = false;

  Future<void> _show(
    List<material.DropdownMenuItem<T>> items,
    int selectedIndex,
  ) async {
    if (_showing) {
      return;
    }
    _showing = true;
    try {
      final selection = _showCupertinoChoices<material.DropdownMenuItem<T>>(
        context,
        useRootNavigator: false,
        barrierDismissible: widget.source.barrierDismissible,
        actions: (context) => [
          for (final (index, item) in items.indexed)
            _CupertinoChoiceAction(
              enabled: item.enabled,
              selected: selectedIndex == index,
              onPressed: () {
                item.onTap?.call();
                Navigator.of(context).pop(item);
              },
              child: item.child,
            ),
        ],
      );
      widget.source.onTap?.call();
      final item = await selection;
      if (mounted && item != null) {
        widget.source.onChanged?.call(item.value);
      }
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final items = source.items ?? <material.DropdownMenuItem<T>>[];
    final enabled = items.isNotEmpty && source.onChanged != null;
    final selectedIndex = items.indexWhere(
      (item) =>
          item.value == source.value && (item.value != null || item.enabled),
    );
    final Widget title;
    if (selectedIndex >= 0) {
      final selectedWidgets = source.selectedItemBuilder?.call(context);
      title = selectedWidgets?[selectedIndex] ?? items[selectedIndex].child;
    } else {
      title =
          (enabled ? source.hint : source.disabledHint ?? source.hint) ??
          const SizedBox.shrink();
    }
    final style = source.style;
    final buttonTitle = style == null
        ? title
        : DefaultTextStyle.merge(
            style: style,
            child: title,
          );

    return cupertino.CupertinoButton(
      focusNode: source.focusNode,
      autofocus: source.autofocus,
      focusColor: source.focusColor,
      foregroundColor: enabled
          ? source.iconEnabledColor
          : source.iconDisabledColor,
      alignment: source.alignment,
      padding: source.padding,
      mouseCursor: source.mouseCursor,
      sizeStyle: source.isDense
          ? cupertino.CupertinoButtonSize.small
          : cupertino.CupertinoButtonSize.large,
      onPressed: enabled ? () => _show(items, selectedIndex) : null,
      child: Row(
        mainAxisSize: source.isExpanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (source.isExpanded)
            Expanded(
              child: buttonTitle,
            )
          else
            Flexible(
              child: buttonTitle,
            ),
          const SizedBox(
            width: 8,
          ),
          source.icon ??
              Icon(
                cupertino.CupertinoIcons.chevron_up_chevron_down,
                size: source.iconSize,
              ),
        ],
      ),
    );
  }
}

extension PopupMenuButtonUi<T> on material.PopupMenuButton<T> {
  /// Presents common PopupMenuItem types in an iOS action sheet.
  /// Custom items keep their own presentation. Opening the converted sheet
  /// uses its button rather than a `GlobalKey<PopupMenuButtonState>`.
  Widget get ui => useCupertinoUi ? _CupertinoPopupMenu(this) : this;
}

class _CupertinoPopupMenu<T> extends StatefulWidget {
  _CupertinoPopupMenu(this.source)
    : super(
        key: source.key,
      );

  final material.PopupMenuButton<T> source;

  @override
  State<_CupertinoPopupMenu<T>> createState() => _CupertinoPopupMenuState<T>();
}

class _CupertinoPopupMenuState<T> extends State<_CupertinoPopupMenu<T>> {
  bool _showing = false;

  Future<void> _show() async {
    if (_showing) {
      return;
    }
    final source = widget.source;
    final items = source.itemBuilder(context);
    if (items.isEmpty) {
      return;
    }
    _showing = true;
    try {
      source.onOpened?.call();
      if (!mounted) {
        return;
      }
      final selected = await _showCupertinoChoices<T>(
        context,
        useRootNavigator: source.useRootNavigator,
        routeSettings: source.routeSettings,
        requestFocus: source.requestFocus,
        actions: (context) => [
          for (final item in items)
            _menuAction(
              context,
              item,
              source.initialValue,
            ),
        ],
      );
      if (!mounted) {
        return;
      }
      if (selected == null) {
        widget.source.onCanceled?.call();
      } else {
        widget.source.onSelected?.call(selected);
      }
    } finally {
      _showing = false;
    }
  }

  Widget _menuAction(
    BuildContext context,
    material.PopupMenuEntry<T> entry,
    T? initialValue,
  ) {
    if (entry is material.PopupMenuDivider) {
      return entry.ui;
    }
    final popupItemType = material.PopupMenuItem<T>;
    final checkedItemType = material.CheckedPopupMenuItem<T>;
    if (entry is material.PopupMenuItem<T> &&
        (entry.runtimeType == popupItemType ||
            entry.runtimeType == checkedItemType ||
            isPlatformPopupMenuItem<T>(entry))) {
      final child = entry.child ?? const SizedBox.shrink();
      final checked =
          entry is material.CheckedPopupMenuItem<T> && entry.checked;
      return _CupertinoChoiceAction(
        enabled: entry.enabled,
        selected: initialValue != null && entry.represents(initialValue),
        onPressed: () {
          Navigator.of(context).pop(entry.value);
          entry.onTap?.call();
        },
        child: checked
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    cupertino.CupertinoIcons.check_mark,
                    size: 18,
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Flexible(
                    child: child,
                  ),
                ],
              )
            : child,
      );
    }
    // A custom entry keeps its own widget and route behavior inside the sheet.
    return material.Material(
      type: material.MaterialType.transparency,
      child: entry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final localizations = Localizations.of<material.MaterialLocalizations>(
      context,
      material.MaterialLocalizations,
    );
    return Semantics(
      label:
          source.tooltip ??
          localizations?.showMenuTooltip ??
          const material.DefaultMaterialLocalizations().showMenuTooltip,
      child: cupertino.CupertinoButton(
        padding: source.padding,
        onPressed: source.enabled ? _show : null,
        foregroundColor: source.iconColor,
        child:
            source.child ??
            source.icon ??
            Icon(
              cupertino.CupertinoIcons.ellipsis,
              size: source.iconSize,
            ),
      ),
    );
  }
}

Future<T?> _showCupertinoChoices<T>(
  BuildContext context, {
  required List<Widget> Function(BuildContext) actions,
  required bool useRootNavigator,
  bool barrierDismissible = true,
  RouteSettings? routeSettings,
  bool? requestFocus,
}) {
  final navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );
  return cupertino.showCupertinoModalPopup<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    semanticsDismissible: barrierDismissible,
    routeSettings: routeSettings,
    requestFocus: requestFocus,
    builder: (context) => themes.wrap(
      cupertino.CupertinoActionSheet(
        actions: actions(context),
        cancelButton: cupertino.CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            cupertino.CupertinoLocalizations.of(context).cancelButtonLabel,
          ),
        ),
      ),
    ),
  );
}

class _CupertinoChoiceAction extends StatelessWidget {
  const _CupertinoChoiceAction({
    required this.enabled,
    required this.selected,
    required this.onPressed,
    required this.child,
  });

  final bool enabled;
  final bool selected;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return SizedBox(
        width: double.infinity,
        child: cupertino.CupertinoButton(
          onPressed: null,
          child: child,
        ),
      );
    }
    return cupertino.CupertinoActionSheetAction(
      isDefaultAction: selected,
      onPressed: onPressed,
      child: child,
    );
  }
}
