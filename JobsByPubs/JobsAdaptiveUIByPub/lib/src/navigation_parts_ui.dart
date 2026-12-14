import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配分页标签、导航项目、选中指示器和可折叠标题。

extension MaterialTabUi on material.Tab {
  PreferredSizeWidget get ui {
    if (!useCupertinoUi || runtimeType != material.Tab) {
      return this;
    }

    return _CupertinoTabLabel(this);
  }
}

class _CupertinoTabLabel extends StatelessWidget
    implements PreferredSizeWidget {
  _CupertinoTabLabel(this.source)
    : super(
        key: source.key,
      );

  final material.Tab source;

  @override
  Size get preferredSize => Size.fromHeight(source.height ?? 36);

  @override
  Widget build(BuildContext context) {
    final labelText = source.text;
    final label =
        source.child ??
        (labelText == null
            ? null
            : Text(
                labelText,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ));
    final icon = source.icon;
    final textStyle = cupertino.CupertinoTheme.of(context)
        .textTheme
        .tabLabelTextStyle;
    return SizedBox(
      height: preferredSize.height,
      child: Center(
        widthFactor: 1,
        child: DefaultTextStyle.merge(
          style: textStyle.copyWith(
            color: DefaultTextStyle.of(context).style.color,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Padding(
                  padding:
                      source.iconMargin ??
                      (label == null
                          ? EdgeInsets.zero
                          : const EdgeInsetsDirectional.only(
                              end: 5,
                            )),
                  child: IconTheme.merge(
                    data: const IconThemeData(
                      size: 15,
                    ),
                    child: icon,
                  ),
                ),
              if (label != null)
                Flexible(
                  child: label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

extension MaterialTabBarViewUi on material.TabBarView {
  /// Keeps the tab's shared controller, scroll notifications and page snapping.
  material.TabBarView get ui {
    if (!useCupertinoUi ||
        runtimeType != material.TabBarView ||
        physics != null) {
      return this;
    }

    return material.TabBarView(
      key: key,
      controller: controller,
      physics: const BouncingScrollPhysics(),
      dragStartBehavior: dragStartBehavior,
      viewportFraction: viewportFraction,
      clipBehavior: clipBehavior,
      children: children,
    );
  }
}

extension MaterialTabPageSelectorUi on material.TabPageSelector {
  /// Uses iOS page-dot colors while keeping the SDK tab animation and semantics.
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.TabPageSelector) {
      return this;
    }

    return Builder(
      builder: (context) => _withMaterialNavLocalizations(
        context,
        material.TabPageSelector(
          key: key,
          controller: controller,
          indicatorSize: indicatorSize,
          color:
              _resolve(color, context) ??
              cupertino.CupertinoColors.tertiaryLabel.resolveFrom(context),
          selectedColor:
              _resolve(selectedColor, context) ??
              cupertino.CupertinoColors.label.resolveFrom(context),
          borderStyle: borderStyle ?? BorderStyle.none,
        ),
      ),
    );
  }
}

extension MaterialTabPageSelectorIndicatorUi
    on material.TabPageSelectorIndicator {
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.TabPageSelectorIndicator) {
      return this;
    }

    return Builder(
      builder: (context) {
        final fill = cupertino.CupertinoDynamicColor.resolve(
          backgroundColor,
          context,
        );
        final border = cupertino.CupertinoDynamicColor.resolve(
          borderColor,
          context,
        );
        return Container(
          key: key,
          width: size,
          height: size,
          margin: const EdgeInsets.symmetric(
            horizontal: 3,
          ),
          decoration: BoxDecoration(
            color: fill.a == 0
                ? cupertino.CupertinoColors.tertiaryLabel.resolveFrom(context)
                : fill,
            border: Border.all(
              color: border,
              style: borderStyle,
            ),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}

extension MaterialNavigationDestinationUi on material.NavigationDestination {
  /// Keeps the typed destination slot for both the Material and adaptive bars.
  material.NavigationDestination get ui {
    if (!useCupertinoUi || runtimeType != material.NavigationDestination) {
      return this;
    }

    return _CupertinoNavigationDestination(this);
  }
}

class _CupertinoNavigationDestination extends material.NavigationDestination {
  _CupertinoNavigationDestination(material.NavigationDestination source)
    : super(
        key: source.key,
        icon: source.icon,
        selectedIcon: source.selectedIcon,
        label: source.label,
        tooltip: source.tooltip,
        enabled: source.enabled,
      );

  @override
  Widget build(BuildContext context) {
    final theme = material.NavigationBarTheme.of(context);
    final style = cupertino.CupertinoTheme.of(context)
        .textTheme
        .tabLabelTextStyle;
    return _withMaterialNavLocalizations(
      context,
      Builder(
        builder: (context) => material.NavigationBarTheme(
          data: theme.copyWith(
            indicatorColor: const Color(0x00000000),
            overlayColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.pressed)
                  ? cupertino.CupertinoColors.systemFill.resolveFrom(context)
                  : null,
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                size: 25,
                color: _destinationColor(context, states),
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => style.copyWith(
                color: _destinationColor(context, states),
              ),
            ),
          ),
          child: Builder(
            builder: (context) => super.build(context),
          ),
        ),
      ),
    );
  }
}

extension MaterialNavigationDrawerDestinationUi
    on material.NavigationDrawerDestination {
  /// Keeps the typed destination slot and the drawer's selection callback.
  material.NavigationDrawerDestination get ui {
    if (!useCupertinoUi ||
        runtimeType != material.NavigationDrawerDestination) {
      return this;
    }

    return _CupertinoDrawerDestination(this);
  }
}

class _CupertinoDrawerDestination extends material.NavigationDrawerDestination {
  _CupertinoDrawerDestination(material.NavigationDrawerDestination source)
    : super(
        key: source.key,
        backgroundColor: source.backgroundColor,
        icon: source.icon,
        selectedIcon: source.selectedIcon,
        label: source.label,
        enabled: source.enabled,
      );

  @override
  Widget build(BuildContext context) {
    final theme = material.NavigationDrawerTheme.of(context);
    final style = cupertino.CupertinoTheme.of(context).textTheme.textStyle;
    return _withMaterialNavLocalizations(
      context,
      Builder(
        builder: (context) => material.NavigationDrawerTheme(
          data: theme.copyWith(
            indicatorColor: cupertino.CupertinoColors.systemFill.resolveFrom(
              context,
            ),
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                size: 21,
                color: _destinationColor(context, states),
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => style.copyWith(
                color: _destinationColor(context, states),
              ),
            ),
          ),
          child: Builder(
            builder: (context) => super.build(context),
          ),
        ),
      ),
    );
  }
}

Color _destinationColor(BuildContext context, Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) {
    return cupertino.CupertinoColors.tertiaryLabel.resolveFrom(context);
  }
  if (states.contains(WidgetState.selected)) {
    return cupertino.CupertinoDynamicColor.resolve(
      cupertino.CupertinoTheme.of(context).primaryColor,
      context,
    );
  }

  return cupertino.CupertinoColors.secondaryLabel.resolveFrom(context);
}

extension MaterialNavigationIndicatorUi on material.NavigationIndicator {
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.NavigationIndicator) {
      return this;
    }

    return Builder(
      builder: (context) => FadeTransition(
        key: key,
        opacity: animation,
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color:
                  _resolve(color, context) ??
                  cupertino.CupertinoColors.tertiarySystemFill.resolveFrom(
                    context,
                  ),
              shape:
                  shape ??
                  RoundedRectangleBorder(
                    borderRadius: borderRadius,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

extension MaterialFlexibleSpaceBarUi on material.FlexibleSpaceBar {
  /// Styles the large title while retaining the parent sliver's layout engine.
  Widget get ui {
    if (!useCupertinoUi || runtimeType != material.FlexibleSpaceBar) {
      return this;
    }

    return Builder(
      builder: (context) {
        final theme = material.Theme.of(context);
        final titleStyle = cupertino.CupertinoTheme.of(context)
            .textTheme
            .navTitleTextStyle
            .copyWith(
              color: cupertino.CupertinoColors.label.resolveFrom(context),
            );
        return material.Theme(
          data: theme.copyWith(
            platform: TargetPlatform.iOS,
            textTheme: theme.textTheme.copyWith(
              titleLarge: titleStyle,
            ),
            primaryTextTheme: theme.primaryTextTheme.copyWith(
              titleLarge: titleStyle,
            ),
          ),
          child: material.FlexibleSpaceBar(
            key: key,
            title: title,
            background: background,
            centerTitle: centerTitle ?? false,
            titlePadding:
                titlePadding ??
                const EdgeInsetsDirectional.only(
                  start: 16,
                  bottom: 12,
                ),
            collapseMode: collapseMode,
            stretchModes: stretchModes,
            expandedTitleScale: expandedTitleScale,
          ),
        );
      },
    );
  }
}

Color? _resolve(Color? color, BuildContext context) =>
    cupertino.CupertinoDynamicColor.maybeResolve(color, context);

Widget _withMaterialNavLocalizations(BuildContext context, Widget child) {
  if (Localizations.of<material.MaterialLocalizations>(
        context,
        material.MaterialLocalizations,
      ) !=
      null) {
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
