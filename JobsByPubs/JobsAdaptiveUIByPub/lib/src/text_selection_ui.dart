import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配文字选择菜单、拼写检查操作和放大镜。

extension MaterialAdaptiveSelectionToolbarUi
    on material.AdaptiveTextSelectionToolbar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final items = buttonItems;
    return items == null
        ? cupertino.CupertinoAdaptiveTextSelectionToolbar(
            key: key,
            anchors: anchors,
            children: children?.map(_toCupertinoSelectionButton).toList() ?? [],
          )
        : cupertino.CupertinoAdaptiveTextSelectionToolbar.buttonItems(
            key: key,
            anchors: anchors,
            buttonItems: items,
          );
  }
}

extension CupertinoAdaptiveSelectionToolbarUi
    on cupertino.CupertinoAdaptiveTextSelectionToolbar {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final items = buttonItems;
    final toolbar = items == null
        ? material.AdaptiveTextSelectionToolbar(
            key: key,
            anchors: anchors,
            children: children?.map(_toMaterialSelectionButton).toList() ?? [],
          )
        : material.AdaptiveTextSelectionToolbar.buttonItems(
            key: key,
            anchors: anchors,
            buttonItems: items,
          );
    return Builder(
      builder: (context) => provideMaterialUiLocalizations(context, toolbar),
    );
  }
}

extension MaterialTextSelectionToolbarUi on material.TextSelectionToolbar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final defaultBuilder = material.TextSelectionToolbar(
      anchorAbove: Offset.zero,
      anchorBelow: Offset.zero,
      children: const [SizedBox.shrink()],
    ).toolbarBuilder;
    final controls = children.map(_toCupertinoSelectionButton).toList();
    if (toolbarBuilder == defaultBuilder) {
      return cupertino.CupertinoTextSelectionToolbar(
        key: key,
        anchorAbove: anchorAbove,
        anchorBelow: anchorBelow,
        children: controls,
      );
    }
    return cupertino.CupertinoTextSelectionToolbar(
      key: key,
      anchorAbove: anchorAbove,
      anchorBelow: anchorBelow,
      children: controls,
      toolbarBuilder: (
        context,
        above,
        below,
        child,
      ) => toolbarBuilder(context, child),
    );
  }
}

extension CupertinoTextSelectionToolbarUi
    on cupertino.CupertinoTextSelectionToolbar {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final defaultBuilder = cupertino.CupertinoTextSelectionToolbar(
      anchorAbove: Offset.zero,
      anchorBelow: Offset.zero,
      children: const [SizedBox.shrink()],
    ).toolbarBuilder;
    final controls = children.map(_toMaterialSelectionButton).toList();
    if (toolbarBuilder == defaultBuilder) {
      return material.TextSelectionToolbar(
        key: key,
        anchorAbove: anchorAbove,
        anchorBelow: anchorBelow,
        children: controls,
      );
    }
    return material.TextSelectionToolbar(
      key: key,
      anchorAbove: anchorAbove,
      anchorBelow: anchorBelow,
      children: controls,
      toolbarBuilder: (context, child) => toolbarBuilder(
        context,
        anchorAbove,
        anchorBelow,
        child,
      ),
    );
  }
}

extension MaterialSelectionButtonUi on material.TextSelectionToolbarTextButton {
  Widget get ui => useCupertinoUi
      ? cupertino.CupertinoTextSelectionToolbarButton(
          key: key,
          onPressed: onPressed,
          child: child,
        )
      : this;
}

extension CupertinoSelectionButtonUi
    on cupertino.CupertinoTextSelectionToolbarButton {
  Widget get ui => useMaterialUi
      ? Builder(
          key: key,
          builder: (context) => provideMaterialUiLocalizations(
            context,
            Builder(
              builder: (context) => material.TextSelectionToolbarTextButton(
                onPressed: onPressed,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                child:
                    child ??
                    Text(
                      text ??
                          material.AdaptiveTextSelectionToolbar.getButtonLabel(
                            context,
                            buttonItem!,
                          ),
                    ),
              ),
            ),
          ),
        )
      : this;
}

extension MaterialDesktopSelectionToolbarUi
    on material.DesktopTextSelectionToolbar {
  Widget get ui => useCupertinoUi
      ? cupertino.CupertinoTextSelectionToolbar(
          key: key,
          anchorAbove: anchor,
          anchorBelow: anchor,
          children: children.map(_toCupertinoSelectionButton).toList(),
        )
      : this;
}

extension CupertinoDesktopSelectionToolbarUi
    on cupertino.CupertinoDesktopTextSelectionToolbar {
  Widget get ui => useMaterialUi
      ? material.TextSelectionToolbar(
          key: key,
          anchorAbove: anchor,
          anchorBelow: anchor,
          children: children.map(_toMaterialSelectionButton).toList(),
        )
      : this;
}

extension MaterialDesktopSelectionButtonUi
    on material.DesktopTextSelectionToolbarButton {
  Widget get ui => useCupertinoUi
      ? cupertino.CupertinoTextSelectionToolbarButton(
          key: key,
          onPressed: onPressed,
          child: child,
        )
      : this;
}

extension CupertinoDesktopSelectionButtonUi
    on cupertino.CupertinoDesktopTextSelectionToolbarButton {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final item = buttonItem;
    return (item == null
            ? cupertino.CupertinoTextSelectionToolbarButton(
                key: key,
                onPressed: onPressed,
                child: child ?? Text(text ?? ''),
              )
            : cupertino.CupertinoTextSelectionToolbarButton.buttonItem(
                key: key,
                buttonItem: item,
              ))
        .ui;
  }
}

extension MaterialSpellCheckToolbarUi on material.SpellCheckSuggestionsToolbar {
  Widget get ui => useCupertinoUi
      ? cupertino.CupertinoSpellCheckSuggestionsToolbar(
          key: key,
          anchors: TextSelectionToolbarAnchors(
            primaryAnchor: anchor,
          ),
          buttonItems: buttonItems,
        )
      : this;
}

extension CupertinoSpellCheckToolbarUi
    on cupertino.CupertinoSpellCheckSuggestionsToolbar {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      builder: (context) => provideMaterialUiLocalizations(
        context,
        material.SpellCheckSuggestionsToolbar(
          key: key,
          anchor: anchors.primaryAnchor,
          buttonItems: buttonItems,
        ),
      ),
    );
  }
}

Widget _toCupertinoSelectionButton(Widget child) => switch (child) {
  material.TextSelectionToolbarTextButton button => button.ui,
  material.DesktopTextSelectionToolbarButton button => button.ui,
  _ => child,
};

Widget _toMaterialSelectionButton(Widget child) => switch (child) {
  cupertino.CupertinoTextSelectionToolbarButton button => button.ui,
  cupertino.CupertinoDesktopTextSelectionToolbarButton button => button.ui,
  _ => child,
};

extension MaterialMagnifierUi on material.Magnifier {
  Widget get ui => useCupertinoUi
      ? cupertino.CupertinoMagnifier(
          key: key,
          additionalFocalPointOffset: additionalFocalPointOffset,
          size: size,
          clipBehavior: clipBehavior,
          shadows: shadows,
        )
      : this;
}

extension CupertinoMagnifierUi on cupertino.CupertinoMagnifier {
  Widget get ui {
    if (!useMaterialUi || magnificationScale != 1) {
      return this;
    }
    final surface = material.Magnifier(
      key: key,
      additionalFocalPointOffset: additionalFocalPointOffset,
      size: size,
      clipBehavior: clipBehavior,
    );
    return inOutAnimation == null
        ? surface
        : ScaleTransition(
            scale: inOutAnimation!,
            child: surface,
          );
  }
}
