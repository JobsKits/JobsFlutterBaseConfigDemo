import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配列表项、列表区域、卡片和滚动条。

extension JobsMaterialListTileUi on material.ListTile {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    return Builder(
      key: key,
      builder: (context) {
        final color = enabled
            ? selected
                  ? selectedColor ?? textColor
                  : textColor
            : cupertino.CupertinoColors.inactiveGray.resolveFrom(context);
        final main = title ?? const SizedBox.shrink();
        final tile = cupertino.CupertinoListTile(
          title: titleTextStyle == null && color == null
              ? main
              : DefaultTextStyle.merge(
                  style: (titleTextStyle ?? const TextStyle()).copyWith(
                    color: color,
                  ),
                  child: main,
                ),
          subtitle: subtitle == null || subtitleTextStyle == null
              ? subtitle
              : DefaultTextStyle.merge(
                  style: subtitleTextStyle!,
                  child: subtitle!,
                ),
          leading: leading,
          trailing: trailing,
          padding: contentPadding,
          leadingToTitle: horizontalTitleGap ?? 16,
          backgroundColor: selected
              ? selectedTileColor ??
                    cupertino.CupertinoColors.tertiarySystemFill
              : tileColor,
          onTap: enabled ? onTap : null,
        );
        return Semantics(
          enabled: enabled,
          selected: selected,
          child: Focus(
            focusNode: focusNode,
            autofocus: autofocus,
            canRequestFocus: enabled,
            onFocusChange: onFocusChange,
            child: GestureDetector(
              onLongPress: enabled ? onLongPress : null,
              child: tile,
            ),
          ),
        );
      },
    );
  }
}

extension JobsCupertinoListTileUi on cupertino.CupertinoListTile {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final last = additionalInfo == null
        ? trailing
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [additionalInfo!, ?trailing],
          );
    return Builder(
      key: key,
      builder: (context) => material.Material(
        type: material.MaterialType.transparency,
        child: material.ListTile(
          title: title,
          subtitle: subtitle,
          leading: leading,
          trailing: last,
          titleAlignment: material.ListTileTitleAlignment.center,
          tileColor: cupertino.CupertinoDynamicColor.maybeResolve(
            backgroundColor,
            context,
          ),
          contentPadding: padding,
          horizontalTitleGap: leadingToTitle,
          minLeadingWidth: leadingSize,
          onTap: onTap,
        ),
      ),
    );
  }
}

extension JobsCupertinoListSectionUi on cupertino.CupertinoListSection {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    final rows = children ?? const <Widget>[];
    return Padding(
      key: key,
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header case final heading?)
            Padding(
              padding: EdgeInsets.only(
                top: topMargin ?? 0,
                bottom: 8,
              ),
              child: heading,
            ),
          if (rows.isNotEmpty)
            material.Card(
              clipBehavior: clipBehavior,
              margin: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < rows.length; index++) ...[
                    if (index > 0)
                      material.Divider(
                        height: 1,
                        indent: dividerMargin + additionalDividerMargin,
                      ),
                    switch (rows[index]) {
                      cupertino.CupertinoListTile row => row.ui,
                      final row => row,
                    },
                  ],
                ],
              ),
            ),
          if (footer case final note?)
            Padding(
              padding: const EdgeInsets.only(
                top: 8,
              ),
              child: note,
            ),
        ],
      ),
    );
  }
}

extension JobsMaterialCardUi on material.Card {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) => Semantics(
        container: semanticContainer,
        child: Padding(
          padding: margin ?? const EdgeInsets.all(4),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            clipBehavior: clipBehavior ?? Clip.none,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color:
                    color ??
                    cupertino.CupertinoColors.secondarySystemGroupedBackground
                        .resolveFrom(context),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

extension JobsMaterialScrollbarUi on material.Scrollbar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return cupertino.CupertinoScrollbar(
      key: key,
      controller: controller,
      thumbVisibility: thumbVisibility,
      thickness: thickness ?? cupertino.CupertinoScrollbar.defaultThickness,
      radius: radius ?? cupertino.CupertinoScrollbar.defaultRadius,
      notificationPredicate: notificationPredicate,
      scrollbarOrientation: scrollbarOrientation,
      child: child,
    );
  }
}

extension JobsCupertinoScrollbarUi on cupertino.CupertinoScrollbar {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return material.Scrollbar(
      key: key,
      controller: controller,
      thumbVisibility: thumbVisibility,
      thickness: thickness == cupertino.CupertinoScrollbar.defaultThickness
          ? null
          : thickness,
      radius: radius == cupertino.CupertinoScrollbar.defaultRadius
          ? null
          : radius,
      notificationPredicate: notificationPredicate,
      scrollbarOrientation: scrollbarOrientation,
      child: child,
    );
  }
}
