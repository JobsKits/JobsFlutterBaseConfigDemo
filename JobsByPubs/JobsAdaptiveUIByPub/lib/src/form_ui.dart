import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配文本表单、搜索框和表单分组。

/// Styles the input surface without replacing the SDK's private form builder.
extension MaterialTextFormFieldUi on material.TextFormField {
  Widget get ui => useCupertinoUi ? withCupertinoInputSurface(this) : this;
}

/// Adds Material field decoration around the original editor and form state.
extension CupertinoTextFormFieldRowUi on cupertino.CupertinoTextFormFieldRow {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Focus(
      skipTraversal: true,
      canRequestFocus: false,
      child: Builder(
        builder: (context) => material.Material(
          type: material.MaterialType.transparency,
          child: material.InputDecorator(
            isFocused: Focus.of(context).hasFocus,
            decoration: material.InputDecoration(
              enabled: enabled,
            ),
            child: this,
          ),
        ),
      ),
    );
  }
}

/// Keeps validators, focus, keyboard and private input-build options attached to
/// the original FormField while supplying target-platform defaults.
Widget withCupertinoInputSurface(Widget source) {
  return Builder(
    builder: (context) {
      final theme = material.Theme.of(context);
      final separator = cupertino.CupertinoColors.separator.resolveFrom(
        context,
      );
      final primary = cupertino.CupertinoTheme.of(context).primaryColor;
      final shape = material.OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(
          color: separator,
        ),
      );
      return provideMaterialUiLocalizations(
        context,
        material.Theme(
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              filled: true,
              fillColor: cupertino
                  .CupertinoColors
                  .secondarySystemGroupedBackground
                  .resolveFrom(context),
              border: shape,
              enabledBorder: shape,
              focusedBorder: shape.copyWith(
                borderSide: BorderSide(
                  color: primary,
                ),
              ),
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
            ),
          ),
          child: material.Material(
            type: material.MaterialType.transparency,
            child: source,
          ),
        ),
      );
    },
  );
}

/// Common editor and form configuration, applied to the destination's form field.
class JobsAdaptiveTextFormField {
  const JobsAdaptiveTextFormField({
    this.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.prefix,
    this.placeholder,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.readOnly = false,
    this.enabled = true,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.onSaved,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.restorationId,
  }) : assert(initialValue == null || controller == null);

  final Key? key;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final Widget? prefix;
  final String? placeholder;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final bool readOnly;
  final bool enabled;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode autovalidateMode;
  final String? restorationId;

  FormField<String> get ui {
    if (useCupertinoUi) {
      return cupertino.CupertinoTextFormFieldRow(
        key: key,
        controller: controller,
        initialValue: initialValue,
        focusNode: focusNode,
        prefix: prefix,
        placeholder: placeholder,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autofocus: autofocus,
        readOnly: readOnly,
        enabled: enabled,
        obscureText: obscureText,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        onFieldSubmitted: onFieldSubmitted,
        onSaved: onSaved,
        validator: validator,
        autovalidateMode: autovalidateMode,
        restorationId: restorationId,
      );
    }
    return material.TextFormField(
      key: key,
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      decoration: material.InputDecoration(
        label: prefix,
        hintText: placeholder,
      ),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autofocus: autofocus,
      readOnly: readOnly,
      enabled: enabled,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onFieldSubmitted: onFieldSubmitted,
      onSaved: onSaved,
      validator: validator,
      autovalidateMode: autovalidateMode,
      restorationId: restorationId,
    );
  }
}

extension CupertinoSearchTextFieldUi on cupertino.CupertinoSearchTextField {
  Widget get ui => useMaterialUi
      ? _MaterialSearchField(
          source: this,
        )
      : this;
}

class _MaterialSearchField extends StatefulWidget {
  _MaterialSearchField({required this.source})
    : super(
        key: source.key,
      );

  final cupertino.CupertinoSearchTextField source;

  @override
  State<_MaterialSearchField> createState() => _MaterialSearchFieldState();
}

class _MaterialSearchFieldState extends State<_MaterialSearchField>
    with RestorationMixin {
  RestorableTextEditingController? _localController;

  cupertino.CupertinoSearchTextField get _source => widget.source;

  TextEditingController get _controller =>
      _source.controller ?? _localController!.value;

  @override
  String? get restorationId => _source.restorationId;

  @override
  void initState() {
    super.initState();
    if (_source.controller == null) _createLocalController();
  }

  void _createLocalController([TextEditingValue? previousValue]) {
    _localController = previousValue == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(previousValue);
    if (!restorePending) {
      registerForRestoration(
        _localController!,
        'controller',
      );
    }
  }

  @override
  void didUpdateWidget(covariant _MaterialSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.source.controller;
    if (_source.controller == null && previous != null) {
      _createLocalController(previous.value);
    } else if (_source.controller != null && previous == null) {
      unregisterFromRestoration(_localController!);
      _localController!.dispose();
      _localController = null;
    }
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_localController case final controller?) {
      registerForRestoration(controller, 'controller');
    }
  }

  @override
  void dispose() {
    _localController?.dispose();
    super.dispose();
  }

  void _handleSuffixTap() {
    if (_source.onSuffixTap case final callback?) {
      callback();
      return;
    }
    final changed = _controller.text.isNotEmpty;
    _controller.clear();
    if (changed) _source.onChanged?.call('');
  }

  bool _showsSuffix(String text) => switch (_source.suffixMode) {
    cupertino.OverlayVisibilityMode.never => false,
    cupertino.OverlayVisibilityMode.always => true,
    cupertino.OverlayVisibilityMode.editing => text.isNotEmpty,
    cupertino.OverlayVisibilityMode.notEditing => text.isEmpty,
  };

  @override
  Widget build(BuildContext context) {
    final theme = material.Theme.of(context);
    final translations = material.MaterialLocalizations.of(context);
    final iconColor =
        _source.itemColor == cupertino.CupertinoColors.secondaryLabel
        ? theme.colorScheme.onSurfaceVariant
        : _source.itemColor;
    final iconTheme = IconThemeData(
      color: cupertino.CupertinoDynamicColor.resolve(iconColor, context),
      size: MediaQuery.textScalerOf(context).scale(_source.itemSize),
    );
    final decoration = _source.decoration;
    final leading =
        _source.prefixIcon ==
            const cupertino.CupertinoSearchTextField().prefixIcon
        ? const Icon(material.Icons.search)
        : _source.prefixIcon;
    final clearIcon =
        _source.suffixIcon ==
            const cupertino.CupertinoSearchTextField().suffixIcon
        ? const Icon(material.Icons.close)
        : _source.suffixIcon;

    return ValueListenableBuilder(
      valueListenable: _controller,
      builder:
          (
            context,
            text,
            _,
          ) {
            final field = material.TextField(
              controller: _controller,
              focusNode: _source.focusNode,
              autofocus: _source.autofocus,
              enabled: _source.enabled,
              keyboardType: _source.keyboardType,
              textInputAction: TextInputAction.search,
              autocorrect: _source.autocorrect,
              smartQuotesType: _source.smartQuotesType,
              smartDashesType: _source.smartDashesType,
              enableIMEPersonalizedLearning:
                  _source.enableIMEPersonalizedLearning,
              style: _source.style,
              cursorWidth: _source.cursorWidth,
              cursorHeight: _source.cursorHeight,
              cursorRadius: _source.cursorRadius,
              cursorOpacityAnimates: _source.cursorOpacityAnimates,
              cursorColor: _source.cursorColor,
              onChanged: _source.onChanged,
              onSubmitted: _source.onSubmitted,
              onTap: _source.onTap,
              decoration: material.InputDecoration(
                hintText: _source.placeholder ?? translations.searchFieldLabel,
                hintStyle: _source.placeholderStyle,
                contentPadding: _source.padding,
                filled: decoration == null,
                fillColor:
                    cupertino.CupertinoDynamicColor.maybeResolve(
                      _source.backgroundColor,
                      context,
                    ) ??
                    theme.colorScheme.surfaceContainerHighest,
                border: decoration != null
                    ? material.InputBorder.none
                    : material.OutlineInputBorder(
                        borderRadius:
                            _source.borderRadius ??
                            const BorderRadius.all(Radius.circular(24)),
                        borderSide: BorderSide.none,
                      ),
                prefixIcon: Padding(
                  padding: _source.prefixInsets,
                  child: IconTheme(
                    data: iconTheme,
                    child: leading,
                  ),
                ),
                suffixIcon: _showsSuffix(text.text)
                    ? Padding(
                        padding: _source.suffixInsets,
                        child: material.IconButton(
                          tooltip: _source.onSuffixTap == null
                              ? translations.deleteButtonTooltip
                              : clearIcon.semanticLabel,
                          icon: IconTheme(
                            data: iconTheme,
                            child: clearIcon,
                          ),
                          onPressed: _source.enabled == false
                              ? null
                              : _handleSuffixTap,
                        ),
                      )
                    : null,
              ),
            );
            return decoration == null
                ? field
                : DecoratedBox(
                    decoration: decoration,
                    child: field,
                  );
          },
    );
  }
}

extension CupertinoFormRowUi on cupertino.CupertinoFormRow {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      key: key,
      builder: (context) {
        final theme = material.Theme.of(context);
        final errorWidget = error;
        final supportingText = theme.textTheme.bodySmall ?? const TextStyle();
        return Padding(
          padding:
              padding ??
              const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (prefix case final title?)
                Row(
                  spacing: 12,
                  children: [
                    Flexible(
                      child: title,
                    ),
                    Expanded(
                      flex: 2,
                      child: _convertFormChild(child),
                    ),
                  ],
                )
              else
                _convertFormChild(child),
              if (helper case final message?)
                DefaultTextStyle.merge(
                  style: supportingText,
                  child: message,
                ),
              if (errorWidget != null)
                Semantics(
                  liveRegion: true,
                  child: DefaultTextStyle.merge(
                    style: supportingText.copyWith(
                      color: theme.colorScheme.error,
                    ),
                    child: errorWidget,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

extension CupertinoFormSectionUi on cupertino.CupertinoFormSection {
  Widget get ui {
    if (!useMaterialUi) return this;
    final box = decoration;
    if (box?.gradient != null ||
        box?.image != null ||
        box?.border != null ||
        box?.boxShadow != null) {
      return this;
    }

    return Builder(
      key: key,
      builder: (context) {
        final theme = material.Theme.of(context);
        final areaColor =
            backgroundColor == cupertino.CupertinoColors.systemGroupedBackground
            ? theme.colorScheme.surface
            : cupertino.CupertinoDynamicColor.resolve(backgroundColor, context);
        final borderRadius = box?.borderRadius;
        return ColoredBox(
          color: areaColor,
          child: Padding(
            padding: margin,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (header case final title?)
                  Semantics(
                    header: true,
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.titleSmall ?? const TextStyle(),
                      child: title,
                    ),
                  ),
                material.Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: clipBehavior,
                  color: cupertino.CupertinoDynamicColor.maybeResolve(
                    box?.color,
                    context,
                  ),
                  shape: borderRadius == null
                      ? null
                      : RoundedRectangleBorder(
                          borderRadius: borderRadius,
                        ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < children.length; index++) ...[
                        if (index > 0)
                          const material.Divider(
                            height: 1,
                          ),
                        _convertFormChild(children[index]),
                      ],
                    ],
                  ),
                ),
                if (footer case final note?)
                  DefaultTextStyle.merge(
                    style: theme.textTheme.bodySmall ?? const TextStyle(),
                    child: note,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _convertFormChild(Widget child) => switch (child) {
  cupertino.CupertinoFormRow() => child.ui,
  cupertino.CupertinoSearchTextField() => child.ui,
  _ => child,
};
