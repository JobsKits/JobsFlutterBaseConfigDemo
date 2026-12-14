part of 'control_ui.dart';

// 作用：适配两套 UI 的文本输入框及其常见设置。

/// Adapts the common editor configuration and a basic input decoration.
extension MaterialTextFieldUi on material.TextField {
  Widget get ui {
    if (!useCupertinoUi || _requiresMaterialField(this)) return this;
    final input = decoration;
    final constructor = input == null
        ? cupertino.CupertinoTextField.borderless
        : cupertino.CupertinoTextField.new;
    final field = constructor(
      key: key,
      groupId: groupId,
      controller: controller,
      focusNode: focusNode,
      undoController: undoController,
      placeholder: input?.hintText,
      placeholderStyle:
          input?.hintStyle ??
          const TextStyle(
            fontWeight: FontWeight.w400,
            color: cupertino.CupertinoColors.placeholderText,
          ),
      padding: input?.contentPadding ?? const EdgeInsets.all(7),
      prefix: input?.prefixIcon ?? input?.prefix,
      suffix: input?.suffixIcon ?? input?.suffix,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      readOnly: readOnly,
      showCursor: showCursor,
      autofocus: autofocus,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      autocorrect: autocorrect ?? true,
      smartDashesType: smartDashesType,
      smartQuotesType: smartQuotesType,
      enableSuggestions: enableSuggestions,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      maxLengthEnforcement: maxLengthEnforcement,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      onTap: onTap,
      onTapOutside: onTapOutside,
      inputFormatters: inputFormatters,
      enabled: enabled ?? input?.enabled ?? true,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      cursorRadius: cursorRadius ?? const Radius.circular(2),
      cursorOpacityAnimates: cursorOpacityAnimates ?? true,
      cursorColor: cursorColor,
      selectionHeightStyle: selectionHeightStyle,
      selectionWidthStyle: selectionWidthStyle,
      keyboardAppearance: keyboardAppearance,
      scrollPadding: scrollPadding,
      dragStartBehavior: dragStartBehavior,
      enableInteractiveSelection: enableInteractiveSelection,
      selectAllOnFocus: selectAllOnFocus,
      selectionControls: selectionControls,
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      contentInsertionConfiguration: contentInsertionConfiguration,
      clipBehavior: clipBehavior,
      restorationId: restorationId,
      stylusHandwritingEnabled: stylusHandwritingEnabled,
      enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
      enableInlinePrediction: enableInlinePrediction,
      contextMenuBuilder:
          contextMenuBuilder == const material.TextField().contextMenuBuilder
          ? const cupertino.CupertinoTextField().contextMenuBuilder
          : contextMenuBuilder,
      spellCheckConfiguration: spellCheckConfiguration,
      magnifierConfiguration: magnifierConfiguration,
    );
    final label = input?.labelText;
    Widget control = field;
    if (label != null) {
      control = Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            ExcludeSemantics(
              child: Text(
                label,
                style: cupertino.CupertinoTheme.of(context).textTheme.textStyle
                    .merge(input?.labelStyle),
              ),
            ),
            Semantics(
              label: label,
              child: field,
            ),
          ],
        ),
      );
    }
    return mouseCursor == null
        ? control
        : MouseRegion(
            cursor: mouseCursor!,
            child: control,
          );
  }
}

bool _requiresMaterialField(material.TextField field) {
  final input = field.decoration;
  if (field.statesController != null ||
      field.onAppPrivateCommand != null ||
      field.ignorePointers == true ||
      !field.canRequestFocus ||
      field.onTapAlwaysCalled ||
      field.onTapUpOutside != null ||
      field.buildCounter != null ||
      field.cursorErrorColor != null ||
      field.hintLocales != null ||
      field.maxLength == material.TextField.noMaxLength) {
    return true;
  }
  if (input == null) return false;
  // Keep richer Material decoration and the behaviors tied to it.
  return (field.expands && input.labelText != null) ||
      input.label != null ||
      input.hint != null ||
      input.error != null ||
      input.errorText != null ||
      input.helper != null ||
      input.helperText != null ||
      input.counter != null ||
      input.counterText != null ||
      input.icon != null ||
      input.prefixText != null ||
      input.suffixText != null ||
      (input.prefix != null && input.prefixIcon != null) ||
      (input.suffix != null && input.suffixIcon != null);
}

/// Adapts the common editor configuration to a Material [material.TextField].
extension CupertinoTextFieldUi on cupertino.CupertinoTextField {
  Widget get ui {
    if (!useMaterialUi ||
        onTapUpOutside != null ||
        clearButtonMode != cupertino.OverlayVisibilityMode.never ||
        (prefix != null &&
            prefixMode != cupertino.OverlayVisibilityMode.always) ||
        (suffix != null &&
            suffixMode != cupertino.OverlayVisibilityMode.always)) {
      return this;
    }
    return material.TextField(
      key: key,
      groupId: groupId,
      controller: controller,
      focusNode: focusNode,
      undoController: undoController,
      decoration: material.InputDecoration(
        hintText: placeholder,
        hintStyle: placeholderStyle,
        contentPadding: padding,
        border: decoration == null ? material.InputBorder.none : null,
        prefixIcon: prefix,
        suffixIcon: suffix,
      ),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      readOnly: readOnly,
      showCursor: showCursor,
      autofocus: autofocus,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      autocorrect: autocorrect,
      smartDashesType: smartDashesType,
      smartQuotesType: smartQuotesType,
      enableSuggestions: enableSuggestions,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      maxLengthEnforcement: maxLengthEnforcement,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      onTap: onTap,
      onTapOutside: onTapOutside,
      inputFormatters: inputFormatters,
      enabled: enabled,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      cursorRadius: cursorRadius,
      cursorOpacityAnimates: cursorOpacityAnimates,
      cursorColor: cursorColor,
      selectionHeightStyle: selectionHeightStyle,
      selectionWidthStyle: selectionWidthStyle,
      keyboardAppearance: keyboardAppearance,
      scrollPadding: scrollPadding,
      dragStartBehavior: dragStartBehavior,
      enableInteractiveSelection: enableInteractiveSelection,
      selectAllOnFocus: selectAllOnFocus,
      selectionControls: selectionControls,
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      contentInsertionConfiguration: contentInsertionConfiguration,
      clipBehavior: clipBehavior,
      restorationId: restorationId,
      stylusHandwritingEnabled: stylusHandwritingEnabled,
      enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
      enableInlinePrediction: enableInlinePrediction,
      contextMenuBuilder:
          contextMenuBuilder ==
              const cupertino.CupertinoTextField().contextMenuBuilder
          ? const material.TextField().contextMenuBuilder
          : contextMenuBuilder,
      spellCheckConfiguration: spellCheckConfiguration,
      magnifierConfiguration: magnifierConfiguration,
    );
  }
}
