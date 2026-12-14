import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配菜单选项、分隔线和下拉选项，并保留其原有类型。

extension MaterialPopupMenuItemUi<T> on material.PopupMenuItem<T> {
  /// Adapts the row while remaining valid in a typed popup menu entry list.
  material.PopupMenuItem<T> get ui {
    if (!useCupertinoUi) {
      return this;
    }

    final source = this;
    if (source is material.CheckedPopupMenuItem<T>) {
      return MaterialCheckedPopupMenuItemUi<T>(source).ui;
    }
    final sourceType = material.PopupMenuItem<T>;
    return source.runtimeType == sourceType
        ? _CupertinoPopupMenuItem<T>(source)
        : source;
  }
}

extension MaterialCheckedPopupMenuItemUi<T>
    on material.CheckedPopupMenuItem<T> {
  /// Adapts the checkmark and row while keeping the value and typed slot.
  material.CheckedPopupMenuItem<T> get ui {
    final sourceType = material.CheckedPopupMenuItem<T>;
    return useCupertinoUi && runtimeType == sourceType
        ? _CupertinoCheckedPopupMenuItem<T>(this)
        : this;
  }
}

extension MaterialPopupMenuDividerUi on material.PopupMenuDivider {
  material.PopupMenuDivider get ui {
    return useCupertinoUi && runtimeType == material.PopupMenuDivider
        ? _CupertinoPopupMenuDivider(this)
        : this;
  }
}

extension MaterialDropdownMenuItemUi<T> on material.DropdownMenuItem<T> {
  /// Styles the item label. Its owning dropdown still handles selection.
  material.DropdownMenuItem<T> get ui {
    if (!useCupertinoUi || runtimeType != material.DropdownMenuItem<T>) {
      return this;
    }

    return material.DropdownMenuItem<T>(
      key: key,
      value: value,
      onTap: onTap,
      enabled: enabled,
      alignment: alignment,
      child: _CupertinoSlotLabel(
        enabled: enabled,
        child: child,
      ),
    );
  }
}

/// Identifies typed row adapters for the separately adapted popup menu owner.
bool isPlatformPopupMenuItem<T>(material.PopupMenuEntry<T> entry) {
  return entry is _CupertinoPopupMenuItem<T> ||
      entry is _CupertinoCheckedPopupMenuItem<T>;
}

class _CupertinoPopupMenuItem<T> extends material.PopupMenuItem<T> {
  _CupertinoPopupMenuItem(material.PopupMenuItem<T> source)
    : super(
        key: source.key,
        value: source.value,
        onTap: source.onTap,
        enabled: source.enabled,
        height: source.height,
        padding: source.padding,
        textStyle: source.textStyle,
        labelTextStyle: source.labelTextStyle,
        mouseCursor: source.mouseCursor,
        child: source.child,
      );

  @override
  material.PopupMenuItemState<T, material.PopupMenuItem<T>> createState() {
    return _CupertinoPopupMenuItemState<T>();
  }
}

class _CupertinoPopupMenuItemState<T>
    extends material.PopupMenuItemState<T, material.PopupMenuItem<T>> {
  @override
  Widget build(BuildContext context) {
    return _CupertinoPopupRow<T>(
      source: widget,
      invoke: handleTap,
    );
  }
}

class _CupertinoCheckedPopupMenuItem<T>
    extends material.CheckedPopupMenuItem<T> {
  _CupertinoCheckedPopupMenuItem(material.CheckedPopupMenuItem<T> source)
    : super(
        key: source.key,
        value: source.value,
        checked: source.checked,
        onTap: source.onTap,
        enabled: source.enabled,
        height: source.height,
        padding: source.padding,
        labelTextStyle: source.labelTextStyle,
        mouseCursor: source.mouseCursor,
        child: source.child,
      );

  @override
  material.PopupMenuItemState<T, material.CheckedPopupMenuItem<T>>
  createState() {
    return _CupertinoCheckedPopupMenuState<T>();
  }
}

class _CupertinoCheckedPopupMenuState<T>
    extends material.PopupMenuItemState<T, material.CheckedPopupMenuItem<T>> {
  bool? _quickCheck;

  @override
  void handleTap() {
    setState(() => _quickCheck = !widget.checked);
    super.handleTap();
  }

  @override
  Widget build(BuildContext context) {
    return _CupertinoPopupRow<T>(
      source: widget,
      invoke: handleTap,
      checked: _quickCheck ?? widget.checked,
    );
  }
}

class _CupertinoPopupRow<T> extends StatelessWidget {
  const _CupertinoPopupRow({
    required this.source,
    required this.invoke,
    this.checked,
  });

  final material.PopupMenuItem<T> source;
  final VoidCallback invoke;
  final bool? checked;

  @override
  Widget build(BuildContext context) {
    final value = checked;
    final states = <WidgetState>{
      if (!source.enabled) WidgetState.disabled,
      if (value == true) WidgetState.selected,
    };
    final labelStyle =
        source.labelTextStyle?.resolve(states) ?? source.textStyle;
    final content = source.child ?? const SizedBox.shrink();
    final label = _CupertinoSlotLabel(
      enabled: source.enabled,
      style: labelStyle,
      child: value == null
          ? content
          : Row(
              children: [
                AnimatedOpacity(
                  opacity: value ? 1 : 0,
                  duration: const Duration(
                    milliseconds: 150,
                  ),
                  child: const Icon(
                    cupertino.CupertinoIcons.check_mark,
                    size: 17,
                  ),
                ),
                const SizedBox(
                  width: 9,
                ),
                Flexible(
                  child: content,
                ),
              ],
            ),
    );

    return Semantics(
      role: value == null
          ? SemanticsRole.menuItem
          : SemanticsRole.menuItemCheckbox,
      button: true,
      enabled: source.enabled,
      checked: value,
      child: cupertino.CupertinoButton(
        onPressed: source.enabled ? invoke : null,
        mouseCursor: source.mouseCursor,
        padding:
            source.padding ??
            const EdgeInsets.symmetric(
              horizontal: 16,
            ),
        minimumSize: Size(0, source.height),
        alignment: AlignmentDirectional.centerStart,
        child: label,
      ),
    );
  }
}

class _CupertinoSlotLabel extends StatelessWidget {
  const _CupertinoSlotLabel({
    required this.enabled,
    this.style,
    required this.child,
  });

  final bool enabled;
  final TextStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final baseStyle = cupertino.CupertinoTheme.of(context).textTheme.textStyle;
    final color = enabled
        ? cupertino.CupertinoColors.label.resolveFrom(context)
        : cupertino.CupertinoColors.tertiaryLabel.resolveFrom(context);
    return DefaultTextStyle.merge(
      style: baseStyle
          .copyWith(
            color: color,
          )
          .merge(style),
      child: IconTheme.merge(
        data: IconThemeData(
          color: color,
        ),
        child: child,
      ),
    );
  }
}

class _CupertinoPopupMenuDivider extends material.PopupMenuDivider {
  _CupertinoPopupMenuDivider(material.PopupMenuDivider source)
    : super(
        key: source.key,
        height: source.height,
        thickness: source.thickness,
        indent: source.indent,
        endIndent: source.endIndent,
        radius: source.radius,
        color: source.color,
      );

  @override
  State<material.PopupMenuDivider> createState() {
    return _CupertinoPopupMenuDividerState();
  }
}

class _CupertinoPopupMenuDividerState extends State<material.PopupMenuDivider> {
  @override
  Widget build(BuildContext context) {
    final color =
        cupertino.CupertinoDynamicColor.maybeResolve(widget.color, context) ??
        cupertino.CupertinoColors.separator.resolveFrom(context);
    final onePixel = 1 / MediaQuery.devicePixelRatioOf(context);
    final thickness = widget.thickness;
    return SizedBox(
      height: widget.height,
      child: Center(
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: widget.indent ?? 0,
            end: widget.endIndent ?? 0,
          ),
          child: SizedBox(
            width: double.infinity,
            height: thickness == null || thickness == 0 ? onePixel : thickness,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: widget.radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
