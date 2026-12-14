import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配菜单栏、子菜单、分隔线和选择型菜单项。

extension MaterialMenuAnchorUi on material.MenuAnchor {
  Widget get ui {
    if (!useCupertinoUi || layerLink != null) {
      return this;
    }
    final anchor = cupertino.CupertinoMenuAnchor(
      controller: controller,
      childFocusNode: childFocusNode,
      consumeOutsideTaps: consumeOutsideTap,
      onOpen: onOpen,
      onClose: onClose,
      onAnimationStatusChanged: onAnimationStatusChanged,
      useRootOverlay: useRootOverlay,
      constrainCrossAxis: !crossAxisUnconstrained,
      overlayPadding: reservedPadding ?? const EdgeInsets.all(8),
      constraints: _menuConstraints(style),
      builder: builder,
      menuChildren: menuChildren.map(_cupertinoEntry).toList(),
      child: child,
    );
    return Semantics(
      key: key,
      label: semanticLabel,
      child: anchor,
    );
  }
}

extension CupertinoMenuAnchorUi on cupertino.CupertinoMenuAnchor {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final trigger = builder;
    final limits = constraints;
    return material.MenuAnchor(
      key: key,
      controller: controller,
      childFocusNode: childFocusNode,
      consumeOutsideTap: consumeOutsideTaps,
      onOpen: onOpen,
      onClose: onClose,
      onAnimationStatusChanged: onAnimationStatusChanged,
      animated: true,
      useRootOverlay: useRootOverlay,
      crossAxisUnconstrained: !constrainCrossAxis,
      reservedPadding: overlayPadding,
      style: limits == null
          ? null
          : material.MenuStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(
                  limits.minWidth,
                  limits.minHeight,
                ),
              ),
              maximumSize: WidgetStatePropertyAll(
                Size(
                  limits.maxWidth,
                  limits.maxHeight,
                ),
              ),
            ),
      menuChildren: menuChildren.map(_materialEntry).toList(),
      builder: trigger == null && !enableLongPressToOpen
          ? null
          : (
              context,
              controller,
              child,
            ) {
              final control =
                  trigger?.call(context, controller, child) ??
                  child ??
                  const SizedBox.shrink();
              return enableLongPressToOpen
                  ? GestureDetector(
                      onLongPress: controller.open,
                      child: control,
                    )
                  : control;
            },
      child: child,
    );
  }
}

extension MaterialMenuBarUi on material.MenuBar {
  Widget get ui => useCupertinoUi
      ? _CupertinoMenuBar(
          key: key,
          source: this,
        )
      : this;
}

class _CupertinoMenuBar extends StatefulWidget {
  const _CupertinoMenuBar({
    super.key,
    required this.source,
  });

  final material.MenuBar source;

  @override
  State<_CupertinoMenuBar> createState() => _CupertinoMenuBarState();
}

class _CupertinoMenuBarState extends State<_CupertinoMenuBar> {
  final _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchorGroup(
      controller: widget.source.controller ?? _controller,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: widget.source.children.map(_cupertinoEntry).toList(),
      ),
    );
  }
}

extension MaterialSubmenuButtonUi on material.SubmenuButton {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) {
      return this;
    }
    final label = child ?? const SizedBox.shrink();
    return cupertino.CupertinoMenuAnchor(
      key: key,
      controller: controller,
      childFocusNode: focusNode,
      constraints: _menuConstraints(menuStyle),
      useRootOverlay: useRootOverlay,
      onOpen: onOpen,
      onClose: onClose,
      onAnimationStatusChanged: onAnimationStatusChanged,
      menuChildren: menuChildren.map(_cupertinoEntry).toList(),
      builder:
          (
            context,
            controller,
            _,
          ) => cupertino.CupertinoMenuItem(
            focusNode: focusNode,
            onHover: onHover,
            onFocusChange: onFocusChange,
            leading: leadingIcon,
            trailing:
                trailingIcon ??
                submenuIcon?.resolve({
                  if (controller.isOpen) WidgetState.selected,
                }) ??
                const Icon(
                  cupertino.CupertinoIcons.chevron_forward,
                  size: 16,
                ),
            padding: style?.padding?.resolve({}),
            requestCloseOnActivate: false,
            onPressed: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            child: label,
          ),
    );
  }
}

extension MaterialMenuItemUi on material.MenuItemButton {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) {
      return this;
    }
    return Semantics(
      key: key,
      label: semanticsLabel,
      child: cupertino.CupertinoMenuItem(
        onPressed: onPressed,
        onHover: onHover,
        onFocusChange: onFocusChange,
        focusNode: focusNode,
        autofocus: autofocus,
        requestFocusOnHover: requestFocusOnHover,
        requestCloseOnActivate: closeOnActivate,
        leading: leadingIcon,
        trailing: trailingIcon,
        padding: style?.padding?.resolve({}),
        mouseCursor: style?.mouseCursor == null
            ? null
            : WidgetStateProperty.resolveWith(
                (states) =>
                    style!.mouseCursor!.resolve(states) ?? MouseCursor.defer,
              ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

extension MaterialCheckboxMenuButtonUi on material.CheckboxMenuButton {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) {
      return this;
    }
    final callback = onChanged;
    return cupertino.CupertinoMenuItem(
      key: key,
      onPressed: callback == null
          ? null
          : () => callback(switch (value) {
              true => tristate ? null : false,
              false => true,
              null => false,
            }),
      onHover: onHover,
      onFocusChange: onFocusChange,
      focusNode: focusNode,
      requestCloseOnActivate: closeOnActivate,
      isDestructiveAction: isError,
      leading: Semantics(
        checked: value == true,
        mixed: value == null,
        child: _menuCheckmark(value),
      ),
      trailing: trailingIcon,
      child: child ?? const SizedBox.shrink(),
    );
  }
}

extension MaterialRadioMenuButtonUi<T> on material.RadioMenuButton<T> {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        // The root RadioGroup can drive Material's modern radio API.
        final registry = RadioGroup.maybeOf<T>(context);
        final selected = (registry?.groupValue ?? groupValue) == value;
        final callback =
            onChanged ??
            (registry == null
                ? null
                : (T? result) => registry.onChanged(result));
        return cupertino.CupertinoMenuItem(
          onPressed: callback == null
              ? null
              : () {
                  if (!selected || toggleable) {
                    callback(selected ? null : value);
                  }
                },
          onHover: onHover,
          onFocusChange: onFocusChange,
          focusNode: focusNode,
          requestCloseOnActivate: closeOnActivate,
          leading: Semantics(
            checked: selected,
            inMutuallyExclusiveGroup: true,
            child: _menuCheckmark(selected),
          ),
          trailing: trailingIcon,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

Widget _menuCheckmark(bool? checked) {
  return SizedBox(
    width: 18,
    child: switch (checked) {
      true => const Icon(
        cupertino.CupertinoIcons.check_mark,
        size: 17,
      ),
      false => null,
      null => const Icon(
        cupertino.CupertinoIcons.minus,
        size: 17,
      ),
    },
  );
}

extension CupertinoMenuDividerUi on cupertino.CupertinoMenuDivider {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) => material.Divider(
        color: color == cupertino.CupertinoMenuDivider.kDefaultColor
            ? null
            : cupertino.CupertinoDynamicColor.resolve(color, context),
      ),
    );
  }
}

extension CupertinoMenuItemUi on cupertino.CupertinoMenuItem {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        final colors = material.Theme.of(context).colorScheme;
        final limits = constraints;
        return material.MenuItemButton(
          onPressed: onPressed,
          autofocus: autofocus,
          focusNode: focusNode,
          onFocusChange: onFocusChange,
          onHover: onHover,
          requestFocusOnHover: requestFocusOnHover,
          closeOnActivate: requestCloseOnActivate,
          style: material.ButtonStyle(
            foregroundColor: isDestructiveAction
                ? WidgetStatePropertyAll(colors.error)
                : null,
            padding: padding == null ? null : WidgetStatePropertyAll(padding),
            minimumSize: limits == null
                ? null
                : WidgetStatePropertyAll(
                    Size(
                      limits.minWidth,
                      limits.minHeight,
                    ),
                  ),
            maximumSize: limits == null
                ? null
                : WidgetStatePropertyAll(
                    Size(
                      limits.maxWidth,
                      limits.maxHeight,
                    ),
                  ),
            mouseCursor: mouseCursor,
          ),
          leadingIcon: leading,
          trailingIcon: trailing,
          child: subtitle == null
              ? child
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [child, subtitle!],
                ),
        );
      },
    );
  }
}

extension CupertinoContextMenuActionUi on cupertino.CupertinoContextMenuAction {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) => material.MenuItemButton(
        onPressed: onPressed,
        trailingIcon: trailingIcon == null ? null : Icon(trailingIcon),
        style: material.MenuItemButton.styleFrom(
          foregroundColor: isDestructiveAction
              ? material.Theme.of(context).colorScheme.error
              : null,
          textStyle: isDefaultAction
              ? const TextStyle(
                  fontWeight: FontWeight.w600,
                )
              : null,
        ),
        child: child,
      ),
    );
  }
}

BoxConstraints? _menuConstraints(material.MenuStyle? style) {
  final fixed = style?.fixedSize?.resolve({});
  if (fixed != null && fixed.width.isFinite && fixed.height.isFinite) {
    return BoxConstraints.tight(fixed);
  }
  final min = style?.minimumSize?.resolve({});
  final max = style?.maximumSize?.resolve({});
  if (min == null && max == null) {
    return null;
  }
  return BoxConstraints(
    minWidth: min?.width ?? 0,
    minHeight: min?.height ?? 0,
    maxWidth: max?.width ?? double.infinity,
    maxHeight: max?.height ?? double.infinity,
  );
}

Widget _cupertinoEntry(Widget child) => switch (child) {
  material.SubmenuButton submenu => submenu.ui,
  material.MenuItemButton item => item.ui,
  material.CheckboxMenuButton item => item.ui,
  material.Divider divider => cupertino.CupertinoMenuDivider(
    key: divider.key,
  ),
  _ => child,
};

Widget _materialEntry(Widget child) => switch (child) {
  cupertino.CupertinoMenuAnchor submenu => submenu.ui,
  cupertino.CupertinoMenuItem item => item.ui,
  cupertino.CupertinoMenuDivider divider => divider.ui,
  _ => child,
};
