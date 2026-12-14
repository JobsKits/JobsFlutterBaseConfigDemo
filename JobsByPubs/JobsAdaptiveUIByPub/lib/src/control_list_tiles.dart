part of 'control_ui.dart';

// 作用：适配带开关、复选框和单选框的整行选项。

extension MaterialSwitchListTileUi on material.SwitchListTile {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) return this;
    final callback = onChanged;
    final control = material.Switch.adaptive(
      value: value,
      onChanged: callback,
      // ignore: deprecated_member_use
      activeThumbColor: activeThumbColor ?? activeColor,
      activeTrackColor: activeTrackColor,
      inactiveThumbColor: inactiveThumbColor,
      inactiveTrackColor: inactiveTrackColor,
      activeThumbImage: activeThumbImage,
      onActiveThumbImageError: onActiveThumbImageError,
      inactiveThumbImage: inactiveThumbImage,
      onInactiveThumbImageError: onInactiveThumbImageError,
      thumbColor: thumbColor,
      trackColor: trackColor,
      trackOutlineColor: trackOutlineColor,
      thumbIcon: thumbIcon,
      dragStartBehavior: dragStartBehavior,
      mouseCursor: mouseCursor,
      focusNode: focusNode,
      onFocusChange: onFocusChange,
      autofocus: autofocus,
      applyCupertinoTheme: applyCupertinoTheme,
    ).ui;
    return _cupertinoControlRow(
      key: key,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      control: control,
      controlLeads: controlAffinity == material.ListTileControlAffinity.leading,
      minimumLeadingSize: 52,
      onTap: callback == null ? null : () => callback(!value),
      padding: contentPadding,
      tileColor: selected ? selectedTileColor ?? tileColor : tileColor,
      selected: selected,
    );
  }
}

extension MaterialCheckboxListTileUi on material.CheckboxListTile {
  Widget get ui {
    if (!useCupertinoUi || statesController != null) return this;
    final callback = enabled == false ? null : onChanged;
    Widget control = material.Checkbox(
      value: value,
      tristate: tristate,
      activeColor: activeColor,
      fillColor: fillColor,
      checkColor: checkColor,
      focusNode: focusNode,
      mouseCursor: mouseCursor,
      autofocus: autofocus,
      onChanged: callback,
      materialTapTargetSize: materialTapTargetSize,
      shape: checkboxShape,
      side: side,
      isError: isError,
      semanticLabel: checkboxSemanticLabel,
    ).ui;
    if (checkboxScaleFactor != 1.0) {
      control = Transform.scale(
        scale: checkboxScaleFactor,
        child: control,
      );
    }
    return _cupertinoControlRow(
      key: key,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      control: Focus(
        canRequestFocus: false,
        onFocusChange: onFocusChange,
        child: control,
      ),
      controlLeads: controlAffinity == material.ListTileControlAffinity.leading,
      minimumLeadingSize: 48,
      onTap: callback == null
          ? null
          : () => callback(switch (value) {
              false => true,
              true => tristate ? null : false,
              null => false,
            }),
      padding: contentPadding,
      tileColor: selected ? selectedTileColor ?? tileColor : tileColor,
      selected: selected,
    );
  }
}

extension MaterialRadioListTileUi<T> on material.RadioListTile<T> {
  Widget get ui {
    if (!useCupertinoUi ||
        statesController != null ||
        radioSide != null ||
        radioInnerRadius != null ||
        radioBackgroundColor != null) {
      return this;
    }
    return Builder(
      builder: (context) {
        final registry = RadioGroup.maybeOf<T>(context);
        // ignore: deprecated_member_use
        final legacyCallback = onChanged;
        // The source row invokes both handlers if both APIs were supplied.
        if (registry != null && legacyCallback != null) return this;
        final callback = enabled == false
            ? null
            : registry?.onChanged ?? legacyCallback;
        // ignore: deprecated_member_use
        final current = registry?.groupValue ?? groupValue;
        final checked = value == current;
        Widget control = material.Radio<T>(
          value: value,
          // ignore: deprecated_member_use
          groupValue: current,
          // ignore: deprecated_member_use
          onChanged: legacyCallback,
          enabled: callback != null,
          toggleable: toggleable,
          activeColor: activeColor,
          fillColor: fillColor,
          focusNode: focusNode,
          mouseCursor: mouseCursor,
          autofocus: autofocus,
        ).ui;
        if (radioScaleFactor != 1.0) {
          control = Transform.scale(
            scale: radioScaleFactor,
            child: control,
          );
        }
        return _cupertinoControlRow(
          key: key,
          title: title,
          subtitle: subtitle,
          secondary: secondary,
          control: Focus(
            canRequestFocus: false,
            onFocusChange: onFocusChange,
            child: control,
          ),
          controlLeads:
              controlAffinity != material.ListTileControlAffinity.trailing,
          minimumLeadingSize: 48,
          onTap: callback == null || (checked && !toggleable)
              ? null
              : () => callback(checked ? null : value),
          padding: contentPadding,
          tileColor: selected ? selectedTileColor ?? tileColor : tileColor,
          selected: selected,
        );
      },
    );
  }
}

Widget _cupertinoControlRow({
  required Key? key,
  required Widget? title,
  required Widget? subtitle,
  required Widget? secondary,
  required Widget control,
  required bool controlLeads,
  required double minimumLeadingSize,
  required VoidCallback? onTap,
  required EdgeInsetsGeometry? padding,
  required Color? tileColor,
  required bool selected,
}) {
  return MergeSemantics(
    key: key,
    child: Semantics(
      selected: selected,
      child: cupertino.CupertinoListTile(
        title: title ?? const SizedBox.shrink(),
        subtitle: subtitle,
        leading: controlLeads ? control : secondary,
        trailing: controlLeads ? secondary : control,
        leadingSize: controlLeads ? minimumLeadingSize : 28,
        onTap: onTap,
        padding: padding,
        backgroundColor: selected
            ? tileColor ?? cupertino.CupertinoColors.tertiarySystemFill
            : tileColor,
      ),
    ),
  );
}
