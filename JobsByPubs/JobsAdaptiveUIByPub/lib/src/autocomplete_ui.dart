import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'control_ui.dart';
import 'platform.dart';

// 作用：把自动补全输入和候选项列表适配到 iOS 控件。

/// Uses Cupertino presentation with Flutter's shared autocomplete behavior.
extension MaterialAutocompleteUi<T extends Object> on material.Autocomplete<T> {
  Widget get ui {
    if (!useCupertinoUi) return this;

    final defaultField = material.Autocomplete<T>(
      optionsBuilder: optionsBuilder,
    ).fieldViewBuilder;
    return RawAutocomplete<T>(
      key: key,
      displayStringForOption: displayStringForOption,
      focusNode: focusNode,
      textEditingController: textEditingController,
      initialValue: initialValue,
      optionsBuilder: optionsBuilder,
      optionsViewOpenDirection: optionsViewOpenDirection,
      onSelected: onSelected,
      fieldViewBuilder: fieldViewBuilder == defaultField
          ? _buildCupertinoAutocompleteField
          : (
              context,
              controller,
              focus,
              submit,
            ) {
              final editor = fieldViewBuilder(
                context,
                controller,
                focus,
                submit,
              );
              return editor is material.TextField ? editor.ui : editor;
            },
      optionsViewBuilder:
          optionsViewBuilder ??
          (
            context,
            select,
            options,
          ) {
            final textStyle = cupertino.CupertinoTheme.of(context)
                .textTheme
                .textStyle;
            final lineHeight = MediaQuery.textScalerOf(context)
                .scale(textStyle.fontSize ?? 17);
            return _CupertinoAutocompleteOptions<T>(
              options: options.toList(
                growable: false,
              ),
              highlightedIndex: AutocompleteHighlightedOption.of(context),
              displayStringForOption: displayStringForOption,
              onSelected: select,
              maxHeight: optionsMaxHeight,
              rowHeight: math.max(
                44,
                lineHeight + 20,
              ),
            );
          },
    );
  }
}

Widget _buildCupertinoAutocompleteField(
  BuildContext context,
  TextEditingController controller,
  FocusNode focus,
  VoidCallback submit,
) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      cupertino.CupertinoTextFormFieldRow(
        controller: controller,
        focusNode: focus,
        padding: EdgeInsets.zero,
        decoration: const BoxDecoration(
          color: cupertino.CupertinoColors.secondarySystemGroupedBackground,
          borderRadius: BorderRadius.all(Radius.circular(8)),
          border: Border.fromBorderSide(
            BorderSide(
              color: cupertino.CupertinoColors.opaqueSeparator,
              width: 0,
            ),
          ),
        ),
        onFieldSubmitted: (_) => submit(),
      ),
    ],
  );
}

class _CupertinoAutocompleteOptions<T extends Object> extends StatefulWidget {
  const _CupertinoAutocompleteOptions({
    required this.options,
    required this.highlightedIndex,
    required this.displayStringForOption,
    required this.onSelected,
    required this.maxHeight,
    required this.rowHeight,
  });

  final List<T> options;
  final int highlightedIndex;
  final AutocompleteOptionToString<T> displayStringForOption;
  final AutocompleteOnSelected<T> onSelected;
  final double maxHeight;
  final double rowHeight;

  @override
  State<_CupertinoAutocompleteOptions<T>> createState() =>
      _CupertinoAutocompleteOptionsState<T>();
}

class _CupertinoAutocompleteOptionsState<T extends Object>
    extends State<_CupertinoAutocompleteOptions<T>> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant _CupertinoAutocompleteOptions<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightedIndex == oldWidget.highlightedIndex &&
        widget.rowHeight == oldWidget.rowHeight &&
        widget.maxHeight == oldWidget.maxHeight) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final top = widget.highlightedIndex * widget.rowHeight;
      final bottom = top + widget.rowHeight;
      final visibleTop = position.pixels;
      final visibleBottom = visibleTop + position.viewportDimension;

      if (top < visibleTop) {
        position.jumpTo(
          top.clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      } else if (bottom > visibleBottom) {
        position.jumpTo(
          (bottom - position.viewportDimension).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background = cupertino.CupertinoColors.systemBackground.resolveFrom(
      context,
    );
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: ColoredBox(
        color: background,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: widget.maxHeight,
          ),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            controller: _scrollController,
            itemCount: widget.options.length,
            itemExtent: widget.rowHeight,
            itemBuilder: (context, index) {
              final option = widget.options[index];
              final highlighted = index == widget.highlightedIndex;
              return Semantics(
                button: true,
                selected: highlighted,
                child: cupertino.CupertinoListTile(
                  title: Text(widget.displayStringForOption(option)),
                  backgroundColor: highlighted
                      ? cupertino.CupertinoColors.tertiarySystemFill
                      : null,
                  onTap: () => widget.onSelected(option),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
