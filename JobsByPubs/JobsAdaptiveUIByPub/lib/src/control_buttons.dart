part of 'control_ui.dart';

// 作用：适配文字、图标、浮动按钮和其他常见按钮。

/// Adapts the standard Material text, filled, elevated and outlined buttons.
extension MaterialButtonUi on material.ButtonStyleButton {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) return this;
    final button = this;
    final constructor = switch (button) {
      material.FilledButton() ||
      material.ElevatedButton() => cupertino.CupertinoButton.filled,
      material.OutlinedButton() => cupertino.CupertinoButton.tinted,
      material.TextButton() => cupertino.CupertinoButton.new,
      _ => null,
    };
    if (constructor == null) return this;

    final states = {
      if (!enabled) WidgetState.disabled,
      if (isSelected == true) WidgetState.selected,
    };
    final buttonStyle = style;
    final foreground = buttonStyle?.foregroundColor?.resolve(states);
    final shape = buttonStyle?.shape?.resolve(states);
    final radius = shape is RoundedRectangleBorder ? shape.borderRadius : null;
    final label = child ?? const SizedBox.shrink();
    final textStyle = buttonStyle?.textStyle?.resolve(states);
    Widget control = constructor(
      key: key,
      onPressed: onPressed,
      onLongPress: onLongPress,
      autofocus: autofocus,
      focusNode: focusNode,
      onFocusChange: onFocusChange,
      mouseCursor: buttonStyle?.mouseCursor?.resolve(states),
      alignment: buttonStyle?.alignment ?? Alignment.center,
      padding: buttonStyle?.padding?.resolve(states),
      minimumSize: buttonStyle?.minimumSize?.resolve(states),
      borderRadius: radius is BorderRadius ? radius : null,
      color: buttonStyle?.backgroundColor?.resolve(states),
      foregroundColor: foreground,
      child: textStyle == null
          ? label
          : DefaultTextStyle.merge(
              style: textStyle,
              child: label,
            ),
    );
    final hover = onHover;
    if (hover != null) {
      control = MouseRegion(
        onEnter: (_) => hover(true),
        onExit: (_) => hover(false),
        child: control,
      );
    }
    return _buttonTooltip(tooltip, control);
  }
}

extension CupertinoButtonUi on cupertino.CupertinoButton {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) {
        // Cupertino does not expose which named constructor created the button.
        final hasFill =
            color != null ||
            disabledColor != cupertino.CupertinoColors.quaternarySystemFill;
        final background = _resolveCupertinoColor(color, context);
        final foreground = _resolveCupertinoColor(foregroundColor, context);
        final focus = _resolveCupertinoColor(focusColor, context);
        // ignore: deprecated_member_use
        final oldMinimumSize = minSize;
        final minimum =
            minimumSize ??
            (oldMinimumSize == null ? null : Size.square(oldMinimumSize));
        final shape = borderRadius == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: borderRadius!,
              );
        final commonStyle = material.ButtonStyle(
          backgroundColor: background == null && !hasFill
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? _resolveCupertinoColor(disabledColor, context)
                      : background,
                ),
          foregroundColor: WidgetStatePropertyAll(foreground),
          minimumSize: WidgetStatePropertyAll(minimum),
          padding: WidgetStatePropertyAll(padding),
          shape: WidgetStatePropertyAll(shape),
          mouseCursor: WidgetStatePropertyAll(mouseCursor),
          alignment: alignment,
          overlayColor: focus == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) =>
                      states.contains(WidgetState.focused) ? focus : null,
                ),
        );
        if (hasFill) {
          return material.FilledButton(
            key: key,
            onPressed: onPressed,
            onLongPress: onLongPress,
            autofocus: autofocus,
            focusNode: focusNode,
            onFocusChange: onFocusChange,
            style: commonStyle,
            child: child,
          );
        }
        return material.TextButton(
          key: key,
          onPressed: onPressed,
          onLongPress: onLongPress,
          autofocus: autofocus,
          focusNode: focusNode,
          onFocusChange: onFocusChange,
          style: commonStyle,
          child: child,
        );
      },
    );
  }
}

extension MaterialIconButtonUi on material.IconButton {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) return this;
    final selected = isSelected == true;
    final states = {
      if (onPressed == null && onLongPress == null) WidgetState.disabled,
      if (selected) WidgetState.selected,
    };
    final effectiveColor =
        style?.foregroundColor?.resolve(states) ??
        (states.contains(WidgetState.disabled) ? disabledColor : color);
    Widget control = cupertino.CupertinoButton(
      key: key,
      padding: padding ?? style?.padding?.resolve(states),
      minimumSize: style?.minimumSize?.resolve(states),
      sizeStyle: cupertino.CupertinoButtonSize.small,
      alignment: alignment ?? Alignment.center,
      color: style?.backgroundColor?.resolve(states),
      foregroundColor: effectiveColor,
      onPressed: onPressed,
      onLongPress: onLongPress,
      autofocus: autofocus,
      focusNode: focusNode,
      focusColor: focusColor,
      mouseCursor: mouseCursor,
      child: IconTheme.merge(
        data: IconThemeData(
          size: iconSize,
          color: effectiveColor,
        ),
        child: selected ? selectedIcon ?? icon : icon,
      ),
    );
    if (constraints != null) {
      control = ConstrainedBox(
        constraints: constraints!,
        child: control,
      );
    }
    final hover = onHover;
    if (hover != null) {
      control = MouseRegion(
        onEnter: (_) => hover(true),
        onExit: (_) => hover(false),
        child: control,
      );
    }
    if (isSelected != null) {
      control = Semantics(
        selected: selected,
        child: control,
      );
    }
    return _buttonTooltip(tooltip, control);
  }
}

extension MaterialFloatingActionButtonUi on material.FloatingActionButton {
  Widget get ui {
    if (!useCupertinoUi) return this;
    if (isExtended) {
      return Builder(
        builder: (context) {
          // Flutter keeps the extended label private, so retain the button.
          final theme = material.FloatingActionButtonTheme.of(context);
          final ios = cupertino.CupertinoTheme.of(context);
          return material.FloatingActionButtonTheme(
            data: theme.copyWith(
              backgroundColor:
                  theme.backgroundColor ??
                  (onPressed == null
                      ? cupertino.CupertinoColors.quaternarySystemFill
                            .resolveFrom(context)
                      : ios.primaryColor),
              foregroundColor:
                  theme.foregroundColor ?? ios.primaryContrastingColor,
              shape: theme.shape ?? const StadiumBorder(),
              extendedTextStyle:
                  theme.extendedTextStyle ?? ios.textTheme.actionTextStyle,
              elevation: theme.elevation ?? 0,
              disabledElevation: theme.disabledElevation ?? 0,
              focusElevation: theme.focusElevation ?? 0,
              highlightElevation: theme.highlightElevation ?? 0,
              hoverElevation: theme.hoverElevation ?? 0,
            ),
            child: this,
          );
        },
      );
    }
    final control = _buttonTooltip(
      tooltip,
      cupertino.CupertinoButton.filled(
        key: key,
        onPressed: onPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        focusColor: focusColor,
        mouseCursor: mouseCursor,
        color: backgroundColor,
        foregroundColor: foregroundColor,
        sizeStyle: mini
            ? cupertino.CupertinoButtonSize.small
            : cupertino.CupertinoButtonSize.large,
        child: child ?? const SizedBox.shrink(),
      ),
    );
    final tag = heroTag;
    return tag == null
        ? control
        : Hero(
            tag: tag,
            child: control,
          );
  }
}

Widget _buttonTooltip(String? message, Widget child) =>
    message == null || message.isEmpty
    ? child
    : material.Tooltip(
        message: message,
        child: child,
      );
