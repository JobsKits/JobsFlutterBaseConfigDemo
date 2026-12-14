import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'control_ui.dart';
import 'platform.dart';

// 作用：适配轮播、可拖动排序列表和网格项。

extension MaterialCarouselViewUi on material.CarouselView {
  /// Gives the carousel Cupertino surfaces and press feedback on iOS.
  /// Geometry, controller, lazy building and snapping stay with the SDK.
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.CarouselView) {
      return this;
    }

    final childrenBuilder = itemBuilder;
    final length = childrenBuilder == null ? children.length : itemCount;
    final select = onTap;

    Widget? buildItem(BuildContext context, int index) {
      final child = childrenBuilder == null
          ? children[index]
          : childrenBuilder(context, index);
      if (child == null) {
        return null;
      }

      final theme = material.CarouselViewTheme.of(context);
      final fill = cupertino.CupertinoDynamicColor.resolve(
        backgroundColor ??
            theme.backgroundColor ??
            cupertino.CupertinoColors.secondarySystemGroupedBackground,
        context,
      );
      final itemShape =
          shape ??
          theme.shape ??
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          );
      final lift = elevation ?? theme.elevation ?? 0;
      final clipped = ClipPath.shape(
        shape: itemShape,
        clipBehavior:
            itemClipBehavior ?? theme.itemClipBehavior ?? Clip.antiAlias,
        child: ColoredBox(
          color: fill,
          child: material.Material(
            type: material.MaterialType.transparency,
            textStyle: cupertino.CupertinoTheme.of(context).textTheme.textStyle,
            child: child,
          ),
        ),
      );
      final face = DecoratedBox(
        decoration: ShapeDecoration(
          shape: itemShape,
          shadows: [
            if (lift > 0)
              BoxShadow(
                color: const Color(0x22000000),
                offset: Offset(
                  0,
                  lift / 2,
                ),
                blurRadius: lift * 2,
              ),
          ],
        ),
        child: clipped,
      );

      return Padding(
        padding: padding ?? theme.padding ?? const EdgeInsets.all(4),
        child: select == null
            ? face
            : cupertino.CupertinoButton(
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                pressedOpacity: enableSplash ? 0.6 : 1,
                onPressed: () => select(index),
                child: face,
              ),
      );
    }

    final fixedExtent = itemExtent;
    if (fixedExtent != null) {
      return material.CarouselView.builder(
        key: key,
        itemExtent: fixedExtent,
        itemBuilder: buildItem,
        itemCount: length,
        itemSnapping: itemSnapping,
        shrinkExtent: shrinkExtent,
        controller: controller,
        scrollDirection: scrollDirection,
        reverse: reverse,
        infinite: infinite,
        onIndexChanged: onIndexChanged,
      );
    }

    return material.CarouselView.weightedBuilder(
      key: key,
      flexWeights: flexWeights!,
      itemBuilder: buildItem,
      itemCount: length,
      itemSnapping: itemSnapping,
      shrinkExtent: shrinkExtent,
      controller: controller,
      scrollDirection: scrollDirection,
      reverse: reverse,
      consumeMaxWeight: consumeMaxWeight,
      infinite: infinite,
      onIndexChanged: onIndexChanged,
    );
  }
}

extension MaterialReorderableListViewUi on material.ReorderableListView {
  /// Uses iOS long-press drag handles and Cupertino styling for the drag proxy.
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.ReorderableListView) {
      return this;
    }

    return Builder(
      builder: (context) => _withReorderMaterialLocalizations(
        context,
        material.ReorderableListView.builder(
          key: key,
          itemBuilder: buildDefaultDragHandles
              ? (context, index) => _delayedReorderItem(context, index)
              : itemBuilder,
          itemCount: itemCount,
          // ignore: deprecated_member_use
          onReorder: onReorder,
          onReorderItem: onReorderItem,
          onReorderStart: onReorderStart,
          onReorderEnd: onReorderEnd,
          itemExtent: itemExtent,
          itemExtentBuilder: itemExtentBuilder,
          prototypeItem: prototypeItem,
          proxyDecorator: proxyDecorator ?? _cupertinoDragProxy,
          buildDefaultDragHandles: false,
          padding: padding,
          header: header,
          footer: footer,
          scrollDirection: scrollDirection,
          reverse: reverse,
          scrollController: scrollController,
          primary: primary,
          physics: physics,
          shrinkWrap: shrinkWrap,
          anchor: anchor,
          // ignore: deprecated_member_use
          cacheExtent: cacheExtent,
          scrollCacheExtent: scrollCacheExtent,
          dragStartBehavior: dragStartBehavior,
          keyboardDismissBehavior: keyboardDismissBehavior,
          restorationId: restorationId,
          clipBehavior: clipBehavior,
          autoScrollerVelocityScalar: autoScrollerVelocityScalar,
          dragBoundaryProvider: dragBoundaryProvider,
          mouseCursor: mouseCursor,
        ),
      ),
    );
  }

  Widget _delayedReorderItem(BuildContext context, int index) {
    final item = itemBuilder(context, index);
    final itemKey = item.key;
    if (itemKey == null) {
      return item;
    }

    return ReorderableDelayedDragStartListener(
      key: _DelayedItemKey(itemKey),
      index: index,
      child: item,
    );
  }
}

class _DelayedItemKey extends ValueKey<Key> {
  const _DelayedItemKey(super.value);
}

Widget _cupertinoDragProxy(
  Widget child,
  int index,
  Animation<double> lift,
) {
  return AnimatedBuilder(
    animation: lift,
    builder: (context, child) {
      final value = Curves.easeInOut.transform(lift.value);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: cupertino.CupertinoColors.secondarySystemGroupedBackground
              .resolveFrom(context),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(
                0,
                0,
                0,
                0.18 * value,
              ),
              blurRadius: 16 * value,
              offset: Offset(
                0,
                4 * value,
              ),
            ),
          ],
        ),
        child: child,
      );
    },
    child: material.Material(
      type: material.MaterialType.transparency,
      child: child,
    ),
  );
}

Widget _withReorderMaterialLocalizations(BuildContext context, Widget child) {
  final localizations = Localizations.of<material.MaterialLocalizations>(
    context,
    material.MaterialLocalizations,
  );
  if (localizations != null) {
    return child;
  }

  return Localizations.override(
    context: context,
    delegates: const [
      material.GlobalMaterialLocalizations.delegate,
      material.DefaultMaterialLocalizations.delegate,
    ],
    child: child,
  );
}

extension MaterialGridTileUi on material.GridTile {
  /// Keeps the tile layout and adapts explicit header and footer overlays.
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.GridTile) {
      return this;
    }

    final top = header;
    final bottom = footer;
    if (top is! material.GridTileBar && bottom is! material.GridTileBar) {
      return this;
    }

    return material.GridTile(
      key: key,
      header: top is material.GridTileBar ? top.ui : top,
      footer: bottom is material.GridTileBar ? bottom.ui : bottom,
      child: child,
    );
  }
}

extension MaterialGridTileBarUi on material.GridTileBar {
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.GridTileBar) {
      return this;
    }

    return _CupertinoGridTileBar(this);
  }
}

class _CupertinoGridTileBar extends StatelessWidget {
  _CupertinoGridTileBar(this.source)
    : super(
        key: source.key,
      );

  final material.GridTileBar source;

  @override
  Widget build(BuildContext context) {
    final theme = cupertino.CupertinoTheme.of(context);
    final background =
        cupertino.CupertinoDynamicColor.maybeResolve(
          source.backgroundColor,
          context,
        ) ??
        theme.scaffoldBackgroundColor.withValues(
          alpha: 0.9,
        );
    final foreground =
        background.a == 0 || background.computeLuminance() < 0.179
        ? cupertino.CupertinoColors.white
        : cupertino.CupertinoColors.black;
    final heading = source.title;
    final detail = source.subtitle;
    final leading = _cupertinoTileAction(source.leading);
    final trailing = _cupertinoTileAction(source.trailing);
    final children = [
      ?leading,
      if (heading != null || detail != null)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _caption(
                  heading ?? detail!,
                  theme.textTheme.navTitleTextStyle.copyWith(
                    color: foreground,
                  ),
                ),
                if (heading != null && detail != null)
                  _caption(
                    detail,
                    theme.textTheme.tabLabelTextStyle.copyWith(
                      color: foreground.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ?trailing,
    ];

    return ColoredBox(
      color: background,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: heading != null && detail != null ? 58 : 44,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            10,
            4,
            10,
            4,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              color: foreground,
            ),
            child: Row(
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  Widget _caption(Widget child, TextStyle style) {
    return DefaultTextStyle(
      style: style,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: child,
    );
  }

  Widget? _cupertinoTileAction(Widget? child) {
    return switch (child) {
      material.IconButton() => child.ui,
      material.ButtonStyleButton() => child.ui,
      _ => child,
    };
  }
}
