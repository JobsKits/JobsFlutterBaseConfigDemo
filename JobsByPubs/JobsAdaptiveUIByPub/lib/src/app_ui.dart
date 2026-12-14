import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
// Compatibility for descendants that still use the SDK Material library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk_material;
// GetX uses the original Flutter SDK Cupertino library.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as sdk_cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as sdk_l10n;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

part 'get_app_ui.dart';
part 'sdk_app_ui.dart';

// 作用：为 UI 包的 App 壳和页面路由提供跨平台适配，并共用主题映射。

extension MaterialAppUi on material.MaterialApp {
  /// Selects the application shell. Adapt page widgets at their own UI boundary.
  Widget get ui => useCupertinoUi ? _CupertinoShell(this) : this;
}

extension CupertinoAppUi on cupertino.CupertinoApp {
  /// Selects the application shell. Adapt page widgets at their own UI boundary.
  Widget get ui => useMaterialUi ? _MaterialShell(this) : this;
}

class _CupertinoShell extends StatelessWidget {
  _CupertinoShell(this.source)
    : super(
        key: source.key,
      );

  final material.MaterialApp source;

  @override
  Widget build(BuildContext context) {
    final brightness = switch (source.themeMode ?? material.ThemeMode.system) {
      material.ThemeMode.light => Brightness.light,
      material.ThemeMode.dark => Brightness.dark,
      material.ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final highContrast = MediaQuery.highContrastOf(context);
    final theme =
        (brightness == Brightness.dark && highContrast
            ? source.highContrastDarkTheme
            : null) ??
        (brightness == Brightness.dark ? source.darkTheme : null) ??
        (highContrast ? source.highContrastTheme : null) ??
        source.theme;
    final compatibilityTheme =
        theme ??
        material.ThemeData(
          brightness: brightness,
        );
    final cupertinoTheme = theme == null
        ? cupertino.CupertinoThemeData(
            brightness: brightness,
          )
        : material.MaterialBasedCupertinoThemeData(
            materialTheme: theme,
          );
    final delegates = _localizationDelegates(source.localizationsDelegates);

    Widget buildContent(BuildContext context, Widget? child) {
      // Existing Material descendants can keep their Theme and ScaffoldMessenger.
      // The converted CupertinoApp remains the only owner of the Navigator.
      return material.Theme(
        data: compatibilityTheme,
        child: material.ScaffoldMessenger(
          key: source.scaffoldMessengerKey,
          child: _legacyMaterialContent(
            compatibilityTheme,
            source.builder,
            child,
          ),
        ),
      );
    }

    if (source.routerConfig != null || source.routerDelegate != null) {
      return cupertino.CupertinoApp.router(
        routerConfig: source.routerConfig,
        routeInformationProvider: source.routeInformationProvider,
        routeInformationParser: source.routeInformationParser,
        routerDelegate: source.routerDelegate,
        backButtonDispatcher: source.backButtonDispatcher,
        onNavigationNotification: source.onNavigationNotification,
        builder: buildContent,
        title: source.title,
        onGenerateTitle: source.onGenerateTitle,
        color: source.color,
        theme: cupertinoTheme,
        locale: source.locale,
        localizationsDelegates: delegates,
        localeListResolutionCallback: source.localeListResolutionCallback,
        localeResolutionCallback: source.localeResolutionCallback,
        supportedLocales: source.supportedLocales,
        showPerformanceOverlay: source.showPerformanceOverlay,
        checkerboardRasterCacheImages: source.checkerboardRasterCacheImages,
        checkerboardOffscreenLayers: source.checkerboardOffscreenLayers,
        showSemanticsDebugger: source.showSemanticsDebugger,
        debugShowCheckedModeBanner: source.debugShowCheckedModeBanner,
        shortcuts: source.shortcuts,
        actions: source.actions,
        restorationScopeId: source.restorationScopeId,
        scrollBehavior: source.scrollBehavior,
      );
    }

    return cupertino.CupertinoApp(
      navigatorKey: source.navigatorKey,
      navigatorObservers: source.navigatorObservers!,
      home: source.home,
      routes: source.routes!,
      initialRoute: source.initialRoute,
      onGenerateRoute: source.onGenerateRoute,
      onGenerateInitialRoutes: source.onGenerateInitialRoutes,
      onUnknownRoute: source.onUnknownRoute,
      onNavigationNotification: source.onNavigationNotification,
      builder: buildContent,
      title: source.title,
      onGenerateTitle: source.onGenerateTitle,
      color: source.color,
      theme: cupertinoTheme,
      locale: source.locale,
      localizationsDelegates: delegates,
      localeListResolutionCallback: source.localeListResolutionCallback,
      localeResolutionCallback: source.localeResolutionCallback,
      supportedLocales: source.supportedLocales,
      showPerformanceOverlay: source.showPerformanceOverlay,
      checkerboardRasterCacheImages: source.checkerboardRasterCacheImages,
      checkerboardOffscreenLayers: source.checkerboardOffscreenLayers,
      showSemanticsDebugger: source.showSemanticsDebugger,
      debugShowCheckedModeBanner: source.debugShowCheckedModeBanner,
      shortcuts: source.shortcuts,
      actions: source.actions,
      restorationScopeId: source.restorationScopeId,
      scrollBehavior: source.scrollBehavior,
    );
  }
}

class _MaterialShell extends StatelessWidget {
  _MaterialShell(this.source)
    : super(
        key: source.key,
      );

  final cupertino.CupertinoApp source;

  @override
  Widget build(BuildContext context) {
    final sourceTheme = source.theme?.noDefault();
    final brightness =
        sourceTheme?.brightness ?? MediaQuery.platformBrightnessOf(context);
    // Carry explicit shared colors across. Unspecified colors use Material defaults.
    final primary = cupertino.CupertinoDynamicColor.maybeResolve(
      sourceTheme?.primaryColor,
      context,
    );
    final theme = material.ThemeData(
      brightness: brightness,
      colorScheme: primary == null
          ? null
          : material.ColorScheme.fromSeed(
              brightness: brightness,
              seedColor: primary,
              primary: primary,
              onPrimary: cupertino.CupertinoDynamicColor.maybeResolve(
                sourceTheme?.primaryContrastingColor,
                context,
              ),
            ),
      scaffoldBackgroundColor: cupertino.CupertinoDynamicColor.maybeResolve(
        sourceTheme?.scaffoldBackgroundColor,
        context,
      ),
      cupertinoOverrideTheme: sourceTheme,
    );
    final delegates = _localizationDelegates(source.localizationsDelegates);

    Widget buildContent(BuildContext context, Widget? child) {
      return _legacyMaterialContent(theme, source.builder, child);
    }

    if (source.routerConfig != null || source.routerDelegate != null) {
      return material.MaterialApp.router(
        routerConfig: source.routerConfig,
        routeInformationProvider: source.routeInformationProvider,
        routeInformationParser: source.routeInformationParser,
        routerDelegate: source.routerDelegate,
        backButtonDispatcher: source.backButtonDispatcher,
        onNavigationNotification: source.onNavigationNotification,
        builder: buildContent,
        title: source.title,
        onGenerateTitle: source.onGenerateTitle,
        color: source.color,
        theme: theme,
        locale: source.locale,
        localizationsDelegates: delegates,
        localeListResolutionCallback: source.localeListResolutionCallback,
        localeResolutionCallback: source.localeResolutionCallback,
        supportedLocales: source.supportedLocales,
        showPerformanceOverlay: source.showPerformanceOverlay,
        checkerboardRasterCacheImages: source.checkerboardRasterCacheImages,
        checkerboardOffscreenLayers: source.checkerboardOffscreenLayers,
        showSemanticsDebugger: source.showSemanticsDebugger,
        debugShowCheckedModeBanner: source.debugShowCheckedModeBanner,
        shortcuts: source.shortcuts,
        actions: source.actions,
        restorationScopeId: source.restorationScopeId,
        scrollBehavior: source.scrollBehavior,
      );
    }

    return material.MaterialApp(
      navigatorKey: source.navigatorKey,
      navigatorObservers: source.navigatorObservers!,
      home: source.home,
      routes: source.routes!,
      initialRoute: source.initialRoute,
      onGenerateRoute: source.onGenerateRoute,
      onGenerateInitialRoutes: source.onGenerateInitialRoutes,
      onUnknownRoute: source.onUnknownRoute,
      onNavigationNotification: source.onNavigationNotification,
      builder: buildContent,
      title: source.title,
      onGenerateTitle: source.onGenerateTitle,
      color: source.color,
      theme: theme,
      locale: source.locale,
      localizationsDelegates: delegates,
      localeListResolutionCallback: source.localeListResolutionCallback,
      localeResolutionCallback: source.localeResolutionCallback,
      supportedLocales: source.supportedLocales,
      showPerformanceOverlay: source.showPerformanceOverlay,
      checkerboardRasterCacheImages: source.checkerboardRasterCacheImages,
      checkerboardOffscreenLayers: source.checkerboardOffscreenLayers,
      showSemanticsDebugger: source.showSemanticsDebugger,
      debugShowCheckedModeBanner: source.debugShowCheckedModeBanner,
      shortcuts: source.shortcuts,
      actions: source.actions,
      restorationScopeId: source.restorationScopeId,
      scrollBehavior: source.scrollBehavior,
    );
  }
}

List<LocalizationsDelegate<dynamic>> _localizationDelegates(
  Iterable<LocalizationsDelegate<dynamic>>? source,
) => [
  ...?source,
  material.GlobalMaterialLocalizations.delegate,
  cupertino.GlobalCupertinoLocalizations.delegate,
  // ignore: deprecated_member_use
  sdk_l10n.GlobalMaterialLocalizations.delegate,
  // ignore: deprecated_member_use
  sdk_l10n.GlobalCupertinoLocalizations.delegate,
  sdk_l10n.GlobalWidgetsLocalizations.delegate,
];

Widget _legacyMaterialContent(
  material.ThemeData theme,
  TransitionBuilder? builder,
  Widget? child,
) {
  final colors = theme.colorScheme;
  return sdk_material.Theme(
    data: sdk_material.ThemeData(
      platform: theme.platform,
      useMaterial3: theme.useMaterial3,
      colorScheme: sdk_material.ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: theme.brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        surface: colors.surface,
        onSurface: colors.onSurface,
      ),
      scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
    ),
    child: sdk_material.ScaffoldMessenger(
      child: Builder(
        builder: (context) =>
            builder?.call(context, child) ?? child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

extension MaterialPageRouteUi<T> on material.MaterialPageRoute<T> {
  /// Converts an uninstalled SDK route while retaining its result type.
  PageRoute<T> get ui {
    if (!useCupertinoUi ||
        navigator != null ||
        runtimeType != material.MaterialPageRoute<T>) {
      return this;
    }
    return cupertino.CupertinoPageRoute<T>(
      builder: builder,
      settings: settings,
      // An unset source requestFocus also reads false before installation.
      requestFocus: requestFocus ? true : null,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      includeRouteSemantics: includeRouteSemantics,
      barrierDismissible: barrierDismissible,
    );
  }
}

extension CupertinoPageRouteUi<T> on cupertino.CupertinoPageRoute<T> {
  /// Converts an uninstalled SDK route while retaining its result type.
  PageRoute<T> get ui {
    if (!useMaterialUi ||
        navigator != null ||
        runtimeType != cupertino.CupertinoPageRoute<T>) {
      return this;
    }
    return material.MaterialPageRoute<T>(
      builder: builder,
      settings: settings,
      requestFocus: requestFocus ? true : null,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      includeRouteSemantics: includeRouteSemantics,
      barrierDismissible: barrierDismissible,
      traversalEdgeBehavior: traversalEdgeBehavior,
      directionalTraversalEdgeBehavior: directionalTraversalEdgeBehavior,
    );
  }
}

extension MaterialPageUi<T> on material.MaterialPage<T> {
  /// Selects the transition used by a page in a declarative Navigator.
  Page<T> get ui {
    if (!useCupertinoUi || runtimeType != material.MaterialPage<T>) {
      return this;
    }
    return cupertino.CupertinoPage<T>(
      child: child,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      includeRouteSemantics: includeRouteSemantics,
      key: key,
      canPop: canPop,
      onPopInvoked: onPopInvoked,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
    );
  }
}

extension CupertinoPageUi<T> on cupertino.CupertinoPage<T> {
  /// Selects the transition used by a page in a declarative Navigator.
  Page<T> get ui {
    if (!useMaterialUi || runtimeType != cupertino.CupertinoPage<T>) {
      return this;
    }
    return material.MaterialPage<T>(
      child: child,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      includeRouteSemantics: includeRouteSemantics,
      key: key,
      canPop: canPop,
      onPopInvoked: onPopInvoked,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
    );
  }
}
