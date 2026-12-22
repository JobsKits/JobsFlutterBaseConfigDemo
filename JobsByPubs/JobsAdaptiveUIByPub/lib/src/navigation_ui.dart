import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'app_ui.dart' show CupertinoPageRouteUi;
import 'control_ui.dart';
import 'platform.dart';

part 'navigation_tabs_ui.dart';

// 作用：适配页面容器、导航栏、抽屉和侧边导航。

/// Retains the size interfaces required by both page scaffold constructors.
extension AppBarUi on material.AppBar {
  cupertino.ObstructingPreferredSizeWidget get ui {
    final PreferredSizeWidget bar = useCupertinoUi
        ? _cupertinoTopBar(this)
        : this;
    return _PlatformTopBar(
      bar,
      materialSource: this,
    );
  }
}

extension CupertinoNavigationBarUi on cupertino.CupertinoNavigationBar {
  cupertino.ObstructingPreferredSizeWidget get ui {
    return useMaterialUi ? _PlatformTopBar(_materialTopBar(this)) : this;
  }
}

cupertino.CupertinoNavigationBar _cupertinoTopBar(
  material.AppBar source, {
  Widget? defaultLeading,
  Widget? defaultTrailing,
}) {
  return cupertino.CupertinoNavigationBar(
    key: source.key,
    leading: _platformToolbarControl(source.leading) ?? defaultLeading,
    automaticallyImplyLeading: source.automaticallyImplyLeading,
    automaticallyImplyMiddle: false,
    middle: source.title,
    trailing: _trailing(source.actions) ?? defaultTrailing,
    backgroundColor: source.backgroundColor,
    brightness: source.systemOverlayStyle?.statusBarBrightness,
    bottom: _platformNavigationBottom(source.bottom),
  );
}

material.AppBar _materialTopBar(cupertino.CupertinoNavigationBar source) {
  return material.AppBar(
    key: source.key,
    leading: _platformToolbarControl(source.leading),
    automaticallyImplyLeading: source.automaticallyImplyLeading,
    title: source.middle ?? source.largeTitle,
    actions: _actions(source.trailing),
    backgroundColor: source.backgroundColor,
    systemOverlayStyle: _overlayForBrightness(source.brightness),
    bottom: _platformNavigationBottom(source.bottom),
  );
}

Widget? _trailing(List<Widget>? actions) {
  if (actions == null || actions.isEmpty) {
    return null;
  }

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [for (final action in actions) _platformToolbarControl(action)!],
  );
}

List<Widget>? _actions(Widget? trailing) {
  return trailing == null ? null : [_platformToolbarControl(trailing)!];
}

Widget? _platformToolbarControl(Widget? control) {
  return switch (control) {
    material.IconButton() => control.ui,
    material.FloatingActionButton() => control.ui,
    material.ButtonStyleButton() => control.ui,
    cupertino.CupertinoButton() => control.ui,
    _ => control,
  };
}

PreferredSizeWidget? _platformNavigationBottom(PreferredSizeWidget? bottom) {
  return bottom is material.TabBar ? bottom.ui : bottom;
}

SystemUiOverlayStyle? _overlayForBrightness(Brightness? brightness) {
  return switch (brightness) {
    Brightness.light => SystemUiOverlayStyle.dark,
    Brightness.dark => SystemUiOverlayStyle.light,
    null => null,
  };
}

class _PlatformTopBar extends StatelessWidget
    implements cupertino.ObstructingPreferredSizeWidget {
  const _PlatformTopBar(
    this.bar, {
    this.materialSource,
  });

  final PreferredSizeWidget bar;
  final material.AppBar? materialSource;

  @override
  Size get preferredSize => bar.preferredSize;

  @override
  bool shouldFullyObstruct(BuildContext context) {
    final child = bar;
    if (child is cupertino.ObstructingPreferredSizeWidget) {
      return child.shouldFullyObstruct(context);
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return bar is material.AppBar
        ? _withMaterialLocalizations(context, bar)
        : bar;
  }
}

extension MaterialSliverAppBarUi on material.SliverAppBar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    return cupertino.CupertinoSliverNavigationBar(
      key: key,
      largeTitle: title ?? const SizedBox.shrink(),
      automaticallyImplyTitle: false,
      leading: _platformToolbarControl(leading),
      automaticallyImplyLeading: automaticallyImplyLeading,
      trailing: _trailing(actions),
      backgroundColor: backgroundColor,
      brightness: systemOverlayStyle?.statusBarBrightness,
      stretch: stretch,
      bottom: _platformNavigationBottom(bottom),
    );
  }
}

extension CupertinoSliverNavigationBarUi
    on cupertino.CupertinoSliverNavigationBar {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }

    final search = searchField;
    final header = material.SliverAppBar.large(
      key: key,
      title: largeTitle ?? middle,
      leading: _platformToolbarControl(leading),
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: _actions(trailing),
      backgroundColor: backgroundColor,
      systemOverlayStyle: _overlayForBrightness(brightness),
      stretch: stretch,
      bottom: search == null
          ? _platformNavigationBottom(bottom)
          : PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: search,
              ),
            ),
    );
    return Builder(
      builder: (context) => _withMaterialLocalizations(context, header),
    );
  }
}

extension ScaffoldUi on material.Scaffold {
  Widget get ui => useCupertinoUi ? _CupertinoScaffold(this) : this;
}

extension CupertinoPageScaffoldUi on cupertino.CupertinoPageScaffold {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }

    final bar = navigationBar;
    final appBar = switch (bar) {
      cupertino.CupertinoNavigationBar() => bar.ui,
      _ => bar,
    };
    final scaffold = material.Scaffold(
      key: key,
      appBar: appBar,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: child,
    );
    return Builder(
      builder: (context) => _withMaterialLocalizations(context, scaffold),
    );
  }
}

class _CupertinoScaffold extends StatefulWidget {
  _CupertinoScaffold(this.source)
    : super(
        key: source.key is GlobalKey ? null : source.key,
      );

  final material.Scaffold source;

  @override
  State<_CupertinoScaffold> createState() => _CupertinoScaffoldState();
}

class _CupertinoScaffoldState extends State<_CupertinoScaffold> {
  final _internalKey = GlobalKey<material.ScaffoldState>();

  GlobalKey get _scaffoldKey {
    final sourceKey = widget.source.key;
    return sourceKey is GlobalKey ? sourceKey : _internalKey;
  }

  material.ScaffoldState? get _scaffoldState {
    final state = _scaffoldKey.currentState;
    return state is material.ScaffoldState ? state : null;
  }

  PreferredSizeWidget? _navigationBar() {
    final source = widget.source;
    final configuredBar = source.appBar;
    final bar = configuredBar is _PlatformTopBar
        ? configuredBar.materialSource ?? configuredBar.bar
        : configuredBar;
    if (bar is! material.AppBar) {
      return bar;
    }

    final leading = source.drawer != null && bar.automaticallyImplyLeading
        ? _drawerToggle(() => _scaffoldState?.openDrawer())
        : null;
    final trailing = source.endDrawer != null && bar.automaticallyImplyActions
        ? _drawerToggle(() => _scaffoldState?.openEndDrawer())
        : null;
    return _cupertinoTopBar(
      bar,
      defaultLeading: leading,
      defaultTrailing: trailing,
    );
  }

  Widget _drawerToggle(VoidCallback onPressed) {
    return Builder(
      builder: (context) => _withMaterialLocalizations(
        context,
        Builder(
          builder: (context) => Semantics(
            label: material.MaterialLocalizations.of(context)
                .openAppDrawerTooltip,
            child: cupertino.CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: onPressed,
              child: const Icon(cupertino.CupertinoIcons.line_horizontal_3),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => withJobsUiPlatform(
    TargetPlatform.iOS,
    () => _buildPage(context),
  );

  // Scaffold 的导航、抽屉与工具按钮到这一帧才会调用 .ui。
  Widget _buildPage(BuildContext context) {
    final source = widget.source;
    final bar = _navigationBar();
    final navigationBar = switch (bar) {
      cupertino.ObstructingPreferredSizeWidget() => bar,
      null => null,
      _ => _PlatformTopBar(bar),
    };

    // Preserve ScaffoldState for existing drawer, sheet, and messenger callers.
    final layout = material.Scaffold(
      key: _scaffoldKey,
      appBar: source.extendBodyBehindAppBar ? navigationBar : null,
      backgroundColor: const Color(0x00000000),
      body: source.body,
      floatingActionButton: _platformToolbarControl(
        source.floatingActionButton,
      ),
      floatingActionButtonLocation: source.floatingActionButtonLocation,
      floatingActionButtonAnimator: source.floatingActionButtonAnimator,
      persistentFooterButtons: source.persistentFooterButtons
          ?.map((button) => _platformToolbarControl(button)!)
          .toList(),
      persistentFooterAlignment: source.persistentFooterAlignment,
      persistentFooterDecoration: source.persistentFooterDecoration,
      drawer: _cupertinoDrawer(source.drawer),
      onDrawerChanged: source.onDrawerChanged,
      endDrawer: _cupertinoDrawer(source.endDrawer),
      onEndDrawerChanged: source.onEndDrawerChanged,
      bottomNavigationBar: _cupertinoBottomBar(source.bottomNavigationBar),
      bottomSheet: source.bottomSheet,
      resizeToAvoidBottomInset: source.resizeToAvoidBottomInset,
      primary: source.primary,
      drawerDragStartBehavior: source.drawerDragStartBehavior,
      extendBody: source.extendBody,
      extendBodyBehindAppBar: source.extendBodyBehindAppBar,
      drawerBarrierDismissible: source.drawerBarrierDismissible,
      drawerScrimColor: source.drawerScrimColor,
      bottomSheetScrimBuilder: source.bottomSheetScrimBuilder,
      drawerEdgeDragWidth: source.drawerEdgeDragWidth,
      drawerEnableOpenDragGesture: source.drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: source.endDrawerEnableOpenDragGesture,
      restorationId: source.restorationId,
    );

    return cupertino.CupertinoPageScaffold(
      navigationBar: source.extendBodyBehindAppBar ? null : navigationBar,
      backgroundColor: source.backgroundColor,
      resizeToAvoidBottomInset: false,
      child: _withMaterialLocalizations(context, layout),
    );
  }
}

Widget? _cupertinoDrawer(Widget? drawer) {
  return switch (drawer) {
    material.Drawer() => drawer.ui,
    material.NavigationDrawer() => drawer.ui,
    _ => drawer,
  };
}

extension DrawerUi on material.Drawer {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    return Builder(
      builder: (context) => _withMaterialLocalizations(
        context,
        material.Drawer(
          key: key,
          shape: shape,
          width: width,
          clipBehavior: clipBehavior,
          semanticLabel: semanticLabel,
          backgroundColor:
              backgroundColor ??
              cupertino.CupertinoColors.systemGroupedBackground.resolveFrom(
                context,
              ),
          surfaceTintColor: const Color(0x00000000),
          child: _cupertinoDrawer(child),
        ),
      ),
    );
  }
}

extension NavigationDrawerUi on material.NavigationDrawer {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }

    final rows = <Widget>[];
    var destinationIndex = 0;
    for (final item in children) {
      if (item is! material.NavigationDrawerDestination) {
        rows.add(item);
        continue;
      }

      final index = destinationIndex;
      destinationIndex++;
      final selected = index == selectedIndex;
      final select = onDestinationSelected;
      rows.add(
        Semantics(
          selected: selected,
          child: cupertino.CupertinoListTile(
            key: item.key,
            leading: selected ? item.selectedIcon ?? item.icon : item.icon,
            title: item.label,
            trailing: selected
                ? const Icon(cupertino.CupertinoIcons.check_mark)
                : null,
            onTap: item.enabled && select != null ? () => select(index) : null,
          ),
        ),
      );
    }

    return Builder(
      builder: (context) => _withMaterialLocalizations(
        context,
        material.Drawer(
          key: key,
          backgroundColor:
              backgroundColor ??
              cupertino.CupertinoColors.systemGroupedBackground.resolveFrom(
                context,
              ),
          surfaceTintColor: const Color(0x00000000),
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: rows.isEmpty
                  ? const []
                  : [
                      cupertino.CupertinoListSection.insetGrouped(
                        children: rows,
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _withMaterialLocalizations(BuildContext context, Widget child) {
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

extension NavigationRailUi on material.NavigationRail {
  Widget get ui => useCupertinoUi ? _CupertinoSidebar(this) : this;
}

class _CupertinoSidebar extends StatelessWidget {
  _CupertinoSidebar(this.source)
    : super(
        key: source.key,
      );

  final material.NavigationRail source;

  @override
  Widget build(BuildContext context) {
    final leading = _platformToolbarControl(source.leading);
    final trailing = _platformToolbarControl(source.trailing);
    final destinations = <Widget>[
      if (leading != null && !source.leadingAtTop) leading,
      for (var index = 0; index < source.destinations.length; index++)
        _destination(context, index),
      if (trailing != null && !source.trailingAtBottom) trailing,
    ];
    final destinationGroup = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: source.mainAxisAlignment ?? MainAxisAlignment.start,
      children: destinations,
    );

    return ColoredBox(
      color:
          source.backgroundColor ??
          cupertino.CupertinoColors.secondarySystemGroupedBackground
              .resolveFrom(context),
      child: SizedBox(
        width: source.extended
            ? source.minExtendedWidth ?? 240
            : source.minWidth ?? 76,
        child: SafeArea(
          right: false,
          child: Column(
            children: [
              if (leading != null && source.leadingAtTop) leading,
              Expanded(
                child: Align(
                  alignment: Alignment(
                    0,
                    source.groupAlignment ?? -1,
                  ),
                  child: source.scrollable
                      ? SingleChildScrollView(
                          child: destinationGroup,
                        )
                      : destinationGroup,
                ),
              ),
              if (trailing != null && source.trailingAtBottom) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _destination(BuildContext context, int index) {
    final destination = source.destinations[index];
    final selected = source.selectedIndex == index;
    final choose = source.onDestinationSelected;
    final icon = selected ? destination.selectedIcon : destination.icon;
    final themedIcon = IconTheme.merge(
      data:
          (selected ? source.selectedIconTheme : source.unselectedIconTheme) ??
          const IconThemeData(),
      child: icon,
    );
    final label = DefaultTextStyle.merge(
      style: selected
          ? source.selectedLabelTextStyle
          : source.unselectedLabelTextStyle,
      child: destination.label,
    );
    final showLabel = switch (source.labelType) {
      material.NavigationRailLabelType.all => true,
      material.NavigationRailLabelType.selected => selected,
      _ => false,
    };

    return Semantics(
      button: true,
      enabled: choose != null && !destination.disabled,
      selected: selected,
      child: cupertino.CupertinoButton(
        onPressed: choose == null || destination.disabled
            ? null
            : () => choose(index),
        color: selected && source.useIndicator != false
            ? source.indicatorColor ??
                  cupertino.CupertinoColors.systemFill.resolveFrom(context)
            : null,
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
        child: source.extended
            ? Row(
                children: [
                  themedIcon,
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: label,
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [themedIcon, if (showLabel) label],
              ),
      ),
    );
  }
}
