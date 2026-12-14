part of 'navigation_ui.dart';

// 作用：适配底部导航栏、顶部标签和各标签页的独立导航。

extension BottomNavigationBarUi on material.BottomNavigationBar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    return cupertino.CupertinoTabBar(
      key: key,
      items: [
        for (final (index, item) in items.indexed)
          if ((index == currentIndex
                  ? showSelectedLabels
                  : showUnselectedLabels) ==
              false)
            BottomNavigationBarItem(
              key: item.key,
              icon: Semantics(
                label: item.semanticsLabel ?? item.label,
                child: item.icon,
              ),
              activeIcon: Semantics(
                label: item.semanticsLabel ?? item.label,
                child: item.activeIcon,
              ),
              backgroundColor: item.backgroundColor,
              tooltip: item.tooltip,
            )
          else
            item,
      ],
      onTap: onTap,
      currentIndex: currentIndex,
      backgroundColor: backgroundColor,
      activeColor: selectedItemColor,
      inactiveColor:
          unselectedItemColor ?? cupertino.CupertinoColors.inactiveGray,
      iconSize: iconSize,
    );
  }
}

extension NavigationBarUi on material.NavigationBar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    final navigationDestinations = destinations
        .whereType<material.NavigationDestination>()
        .toList();
    if (navigationDestinations.length != destinations.length) {
      // A custom destination can rely on NavigationBar's private inherited state.
      return Builder(
        builder: (context) => _withMaterialLocalizations(
          context,
          this,
        ),
      );
    }

    final select = onDestinationSelected;
    return cupertino.CupertinoTabBar(
      key: key,
      items: [
        for (final (index, destination) in navigationDestinations.indexed)
          _cupertinoDestination(
            destination,
            showLabel: _showsLabel(index),
          ),
      ],
      onTap: select == null
          ? null
          : (int index) {
              if (navigationDestinations[index].enabled) {
                select(index);
              }
            },
      currentIndex: selectedIndex,
      backgroundColor: backgroundColor,
      height: height ?? 50,
    );
  }

  bool _showsLabel(int index) {
    return switch (labelBehavior) {
      material.NavigationDestinationLabelBehavior.alwaysHide => false,
      material.NavigationDestinationLabelBehavior.onlyShowSelected =>
        index == selectedIndex,
      _ => true,
    };
  }
}

BottomNavigationBarItem _cupertinoDestination(
  material.NavigationDestination destination, {
  required bool showLabel,
}) {
  Widget icon(Widget child) {
    final styled = destination.enabled
        ? child
        : Opacity(
            opacity: 0.38,
            child: child,
          );
    return Semantics(
      label: showLabel ? null : destination.label,
      enabled: destination.enabled,
      child: styled,
    );
  }

  return BottomNavigationBarItem(
    key: destination.key,
    icon: icon(destination.icon),
    activeIcon: icon(destination.selectedIcon ?? destination.icon),
    label: showLabel ? destination.label : null,
    tooltip: destination.tooltip,
  );
}

Widget? _cupertinoBottomBar(Widget? bar) {
  return switch (bar) {
    material.NavigationBar() => bar.ui,
    material.BottomNavigationBar() => bar.ui,
    _ => bar,
  };
}

extension CupertinoTabBarUi on cupertino.CupertinoTabBar {
  cupertino.CupertinoTabBar get ui {
    if (!useMaterialUi || this is _MaterialTabBar) {
      return this;
    }

    return _MaterialTabBar(
      key: key,
      items: items,
      onTap: onTap,
      currentIndex: currentIndex,
      backgroundColor: backgroundColor,
      activeColor: activeColor,
      inactiveColor: inactiveColor,
      iconSize: iconSize,
      height: height,
      border: border,
    );
  }
}

extension CupertinoTabScaffoldUi on cupertino.CupertinoTabScaffold {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }

    return cupertino.CupertinoTabScaffold(
      key: key,
      tabBar: tabBar.ui,
      tabBuilder: tabBuilder,
      controller: controller,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      restorationId: restorationId,
    );
  }
}

class _MaterialTabBar extends cupertino.CupertinoTabBar {
  const _MaterialTabBar({
    super.key,
    required super.items,
    super.onTap,
    super.currentIndex,
    super.backgroundColor,
    super.activeColor,
    required super.inactiveColor,
    required super.iconSize,
    required super.height,
    super.border,
  });

  @override
  bool opaque(BuildContext context) => true;

  @override
  Widget build(BuildContext context) {
    final select = onTap;
    final background = cupertino.CupertinoDynamicColor.maybeResolve(
      backgroundColor,
      context,
    );
    if (items.length == 1) {
      final item = items.single;
      final label = item.label;
      return material.Material(
        color: background,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: height,
            child: material.InkWell(
              onTap: select == null ? null : () => select(0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  item.activeIcon,
                  if (label != null)
                    Text(
                      label,
                      semanticsLabel: item.semanticsLabel,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final nav = material.NavigationBar(
      height: height,
      backgroundColor: background,
      selectedIndex: currentIndex,
      onDestinationSelected: select,
      destinations: [
        for (final item in items)
          material.NavigationDestination(
            icon: item.icon,
            selectedIcon: item.activeIcon,
            label: item.label ?? '',
            tooltip: item.tooltip,
          ),
      ],
    );
    return _withMaterialLocalizations(context, nav);
  }

  @override
  cupertino.CupertinoTabBar copyWith({
    Key? key,
    List<BottomNavigationBarItem>? items,
    Color? backgroundColor,
    Color? activeColor,
    Color? inactiveColor,
    double? iconSize,
    double? height,
    Border? border,
    int? currentIndex,
    ValueChanged<int>? onTap,
  }) {
    return _MaterialTabBar(
      key: key ?? this.key,
      items: items ?? this.items,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      activeColor: activeColor ?? this.activeColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      iconSize: iconSize ?? this.iconSize,
      height: height ?? this.height,
      border: border ?? this.border,
      currentIndex: currentIndex ?? this.currentIndex,
      onTap: onTap ?? this.onTap,
    );
  }
}

extension TabBarUi on material.TabBar {
  PreferredSizeWidget get ui => useCupertinoUi ? _CupertinoTabs(this) : this;
}

class _CupertinoTabs extends StatelessWidget implements PreferredSizeWidget {
  const _CupertinoTabs(this.source);

  final material.TabBar source;

  @override
  Size get preferredSize => source.preferredSize;

  @override
  Widget build(BuildContext context) {
    final controller =
        source.controller ?? material.DefaultTabController.maybeOf(context);
    if (controller == null ||
        source.tabs.length != controller.length ||
        source.tabs.length < 2) {
      return _withMaterialLocalizations(context, source);
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => SizedBox(
        height: preferredSize.height,
        child: cupertino.CupertinoSlidingSegmentedControl<int>(
          groupValue: controller.index,
          children: source.tabs.asMap(),
          onValueChanged: (index) {
            if (index != null) {
              controller.animateTo(index);
              source.onTap?.call(index);
            }
          },
        ),
      ),
    );
  }
}

extension CupertinoTabViewUi on cupertino.CupertinoTabView {
  Widget get ui => useMaterialUi ? _MaterialTabView(this) : this;
}

class _MaterialTabView extends StatefulWidget {
  _MaterialTabView(this.source)
    : super(
        key: source.key,
      );

  final cupertino.CupertinoTabView source;

  @override
  State<_MaterialTabView> createState() => _MaterialTabViewState();
}

class _MaterialTabViewState extends State<_MaterialTabView> {
  final _internalKey = GlobalKey<NavigatorState>();
  final _heroController = material.MaterialApp.createMaterialHeroController();

  GlobalKey<NavigatorState> get _navigatorKey =>
      widget.source.navigatorKey ?? _internalKey;

  Route<dynamic>? _route(RouteSettings settings) {
    final source = widget.source;
    final namedBuilder = source.routes?[settings.name];
    final routeBuilder = settings.name == Navigator.defaultRouteName
        ? source.builder ?? namedBuilder
        : namedBuilder;
    if (routeBuilder != null) {
      return material.MaterialPageRoute<dynamic>(
        builder: routeBuilder,
        settings: settings,
      );
    }

    return _materialRoute(source.onGenerateRoute?.call(settings));
  }

  Route<dynamic>? _materialRoute(Route<dynamic>? route) {
    return route is cupertino.CupertinoPageRoute<dynamic> ? route.ui : route;
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final unknown = source.onUnknownRoute;
    return NavigatorPopHandler<Object?>(
      enabled: TickerMode.valuesOf(context).enabled,
      onPopWithResult: (result) => _navigatorKey.currentState?.maybePop(result),
      child: HeroControllerScope(
        controller: _heroController,
        child: Navigator(
          key: _navigatorKey,
          onGenerateRoute: _route,
          onUnknownRoute: unknown == null
              ? null
              : (settings) => _materialRoute(unknown(settings)),
          observers: source.navigatorObservers,
          restorationScopeId: source.restorationScopeId,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }
}
