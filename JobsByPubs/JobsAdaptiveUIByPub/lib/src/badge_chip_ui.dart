import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：为徽标和不同用途的标签按钮提供 iOS 样式。

extension JobsMaterialBadgeUi on material.Badge {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        if (!isLabelVisible) {
          return child ?? const SizedBox.shrink();
        }
        final fill = cupertino.CupertinoDynamicColor.resolve(
          backgroundColor ?? cupertino.CupertinoColors.systemRed,
          context,
        );
        final foreground =
            textColor ??
            (fill.computeLuminance() > 0.179
                ? cupertino.CupertinoColors.black
                : cupertino.CupertinoColors.white);
        final size = label == null ? smallSize ?? 8.0 : largeSize ?? 18.0;
        final badge = Container(
          constraints: BoxConstraints(
            minWidth: size,
            minHeight: size,
          ),
          padding: label == null
              ? null
              : padding ??
                    const EdgeInsets.symmetric(
                      horizontal: 5,
                    ),
          decoration: ShapeDecoration(
            color: fill,
            shape: const StadiumBorder(),
          ),
          child: label == null
              ? null
              : DefaultTextStyle.merge(
                  style:
                      (textStyle ??
                              const TextStyle(
                                fontSize: 12,
                              ))
                          .copyWith(
                            color: foreground,
                          ),
                  child: label!,
                ),
        );
        if (child == null) {
          return badge;
        }
        final direction = Directionality.of(context);
        final shift =
            offset ??
            Offset(
              direction == TextDirection.ltr ? 4 : -4,
              -4,
            );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            Positioned.fill(
              child: Align(
                alignment: alignment ?? AlignmentDirectional.topEnd,
                child: Transform.translate(
                  offset: shift,
                  child: badge,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

extension JobsMaterialChipUi on material.Chip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

extension JobsActionChipUi on material.ActionChip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

extension JobsChoiceChipUi on material.ChoiceChip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

extension JobsFilterChipUi on material.FilterChip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

extension JobsInputChipUi on material.InputChip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

extension JobsRawChipUi on material.RawChip {
  Widget get ui => useCupertinoUi
      ? _CupertinoChip(
          key: key,
          source: this,
        )
      : this;
}

class _CupertinoChip extends StatelessWidget {
  const _CupertinoChip({
    super.key,
    required this.source,
  });

  final material.ChipAttributes source;

  @override
  Widget build(BuildContext context) {
    final tap = switch (source) {
      material.TappableChipAttributes(
        :final onPressed,
      ) =>
        onPressed,
      _ => null,
    };
    final select = switch (source) {
      material.SelectableChipAttributes(
        :final onSelected,
      ) =>
        onSelected,
      _ => null,
    };
    final selected = switch (source) {
      material.SelectableChipAttributes(
        :final selected,
      ) =>
        selected,
      _ => false,
    };
    final removable = switch (source) {
      material.DeletableChipAttributes chip => chip,
      _ => null,
    };
    final enabled = switch (source) {
      material.DisabledChipAttributes(
        :final isEnabled,
      ) =>
        isEnabled,
      _ => true,
    };
    final remove = enabled ? removable?.onDeleted : null;
    final tappable =
        source is material.SelectableChipAttributes ||
        source is material.TappableChipAttributes;
    final action = !enabled
        ? null
        : tap ?? (select == null ? null : () => select(!selected));
    final baseFill = selected
        ? cupertino.CupertinoColors.systemBlue
        : cupertino.CupertinoColors.tertiarySystemFill;
    final fill = cupertino.CupertinoDynamicColor.resolve(baseFill, context);
    final foreground = selected
        ? (fill.computeLuminance() > 0.179
              ? cupertino.CupertinoColors.black
              : cupertino.CupertinoColors.white)
        : cupertino.CupertinoColors.label.resolveFrom(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (source.avatar case final avatar?)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: 6,
            ),
            child: ConstrainedBox(
              constraints:
                  source.avatarBoxConstraints ??
                  const BoxConstraints(
                    maxWidth: 20,
                    maxHeight: 20,
                  ),
              child: avatar,
            ),
          ),
        DefaultTextStyle.merge(
          style:
              (source.labelStyle ??
                      const TextStyle(
                        fontSize: 15,
                      ))
                  .copyWith(
                    color: foreground,
                  ),
          child: source.label,
        ),
      ],
    );
    final control = tappable
        ? cupertino.CupertinoButton(
            minimumSize: const Size(44, 44),
            padding:
                source.padding ??
                const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
            focusNode: source.focusNode,
            mouseCursor: source.mouseCursor,
            onPressed: action,
            foregroundColor: foreground,
            child: content,
          )
        : Padding(
            padding: source.padding ?? const EdgeInsets.all(10),
            child: content,
          );

    return Semantics(
      selected: source is material.SelectableChipAttributes ? selected : null,
      enabled: tappable ? action != null : null,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            control,
            if (remove != null)
              Semantics(
                label:
                    removable!.deleteButtonTooltipMessage ??
                    Localizations.of<material.MaterialLocalizations>(
                      context,
                      material.MaterialLocalizations,
                    )?.deleteButtonTooltip ??
                    const material.DefaultMaterialLocalizations()
                        .deleteButtonTooltip,
                child: cupertino.CupertinoButton(
                  onPressed: remove,
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                  foregroundColor: foreground,
                  child: removable.deleteIcon ?? const Text('×'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
