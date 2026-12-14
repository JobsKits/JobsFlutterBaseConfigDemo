part of 'app_ui.dart';

// 作用：为 Flutter SDK 的 MaterialApp 和 CupertinoApp 提供双向适配。

// extension 给现有 Widget 增加 .ui 读法。读取 .ui 时选择应用壳，
// 返回一个可用于 runApp 的 Widget，页面内部的控件可独立适配。
extension FlutterMaterialAppUi on sdk_material.MaterialApp {
  /// Selects the application shell. Adapt page widgets at their own UI boundary.
  Widget get ui => useCupertinoUi ? _FlutterCupertinoShell(this) : this;
}

extension FlutterCupertinoAppUi on sdk_cupertino.CupertinoApp {
  /// Selects the application shell. Adapt page widgets at their own UI boundary.
  Widget get ui => useMaterialUi ? _FlutterMaterialShell(this) : this;
}

class _FlutterCupertinoShell extends StatelessWidget {
  _FlutterCupertinoShell(
    this.source, {
    this.actions,
  }) : super(
         key: source.key,
       );

  final sdk_material.MaterialApp source;
  final Map<Type, Action<Intent>>? actions;

  @override
  Widget build(BuildContext context) {
    // ThemeMode.system 读取系统亮暗。通过 MediaQuery 订阅这个值，
    // 系统切换亮暗时，Flutter 会安排这里重新构建。
    final brightness = switch (source.themeMode ??
        sdk_material.ThemeMode.system) {
      sdk_material.ThemeMode.light => Brightness.light,
      sdk_material.ThemeMode.dark => Brightness.dark,
      sdk_material.ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final highContrast = MediaQuery.highContrastOf(context);
    final theme =
        (brightness == Brightness.dark && highContrast
            ? source.highContrastDarkTheme
            : null) ??
        (brightness == Brightness.dark ? source.darkTheme : null) ??
        (highContrast ? source.highContrastTheme : null) ??
        source.theme;
    final effectiveTheme =
        (theme ??
                sdk_material.ThemeData(
                  brightness: brightness,
                ))
            .copyWith(
              platform: TargetPlatform.iOS,
            );
    final cupertinoTheme = sdk_material.MaterialBasedCupertinoThemeData(
      materialTheme: effectiveTheme,
    );
    final delegates = _localizationDelegates(source.localizationsDelegates);

    Widget buildContent(BuildContext context, Widget? child) {
      // Existing SDK Material descendants retain their theme and messenger.
      final content = sdk_material.ScaffoldMessenger(
        key: source.scaffoldMessengerKey,
        child: DefaultSelectionStyle(
          selectionColor:
              effectiveTheme.textSelectionTheme.selectionColor ??
              effectiveTheme.colorScheme.primary.withValues(
                alpha: 0.4,
              ),
          cursorColor:
              effectiveTheme.textSelectionTheme.cursorColor ??
              effectiveTheme.colorScheme.primary,
          child: Builder(
            builder: (context) =>
                source.builder?.call(context, child) ??
                child ??
                const SizedBox.shrink(),
          ),
        ),
      );
      if (source.themeAnimationStyle == AnimationStyle.noAnimation) {
        return sdk_material.Theme(
          data: effectiveTheme,
          child: content,
        );
      }
      return sdk_material.AnimatedTheme(
        data: effectiveTheme,
        duration:
            source.themeAnimationStyle?.duration ??
            source.themeAnimationDuration,
        curve: source.themeAnimationStyle?.curve ?? source.themeAnimationCurve,
        child: content,
      );
    }

    // router 构造方式从 RouterConfig 或 RouterDelegate 读取导航状态。
    // 切换应用壳时继续使用调用方原来的配置和代理。
    if (source.routerConfig != null || source.routerDelegate != null) {
      return sdk_cupertino.CupertinoApp.router(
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
        actions: actions ?? source.actions,
        restorationScopeId: source.restorationScopeId,
        scrollBehavior: source.scrollBehavior,
      );
    }

    return sdk_cupertino.CupertinoApp(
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
      actions: actions ?? source.actions,
      restorationScopeId: source.restorationScopeId,
      scrollBehavior: source.scrollBehavior,
    );
  }
}

class _FlutterMaterialShell extends StatelessWidget {
  _FlutterMaterialShell(
    this.source, {
    this.scaffoldMessengerKey,
    this.theme,
    this.darkTheme,
    this.themeMode,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.actions,
  }) : super(
         key: source.key,
       );

  final sdk_cupertino.CupertinoApp source;
  final GlobalKey<sdk_material.ScaffoldMessengerState>? scaffoldMessengerKey;
  final sdk_material.ThemeData? theme;
  final sdk_material.ThemeData? darkTheme;
  final sdk_material.ThemeMode? themeMode;
  final sdk_material.ThemeData? highContrastTheme;
  final sdk_material.ThemeData? highContrastDarkTheme;
  final Map<Type, Action<Intent>>? actions;

  @override
  Widget build(BuildContext context) {
    final cupertinoTheme =
        source.theme ?? const sdk_cupertino.CupertinoThemeData();
    final brightness = switch (themeMode) {
      sdk_material.ThemeMode.light => Brightness.light,
      sdk_material.ThemeMode.dark => Brightness.dark,
      sdk_material.ThemeMode.system => MediaQuery.platformBrightnessOf(context),
      null => cupertinoTheme.brightness,
    };
    // Builder 提供位于 CupertinoTheme 下方的 context。构建 MaterialApp
    // 时，才能从这个 context 读取刚设置的主题与动态颜色。
    return sdk_cupertino.CupertinoTheme(
      data: cupertinoTheme.copyWith(
        brightness: brightness,
      ),
      child: Builder(
        builder: _buildMaterialApp,
      ),
    );
  }

  Widget _buildMaterialApp(BuildContext context) {
    final sourceTheme = source.theme?.noDefault();
    final brightness = sdk_cupertino.CupertinoTheme.brightnessOf(context);
    Color? resolve(Color? color) =>
        sdk_cupertino.CupertinoDynamicColor.maybeResolve(color, context);
    final primary = resolve(sourceTheme?.primaryColor);
    final materialTheme =
        (theme ??
                sdk_material.ThemeData(
                  brightness: brightness,
                  colorScheme: primary == null
                      ? null
                      : sdk_material.ColorScheme.fromSeed(
                          brightness: brightness,
                          seedColor: primary,
                          primary: primary,
                          onPrimary: resolve(
                            sourceTheme?.primaryContrastingColor,
                          ),
                        ),
                  scaffoldBackgroundColor: resolve(
                    sourceTheme?.scaffoldBackgroundColor,
                  ),
                  cupertinoOverrideTheme: sourceTheme?.copyWith(
                    brightness: brightness,
                  ),
                ))
            .copyWith(
              platform: TargetPlatform.android,
            );
    final delegates = _localizationDelegates(source.localizationsDelegates);

    if (source.routerConfig != null || source.routerDelegate != null) {
      return sdk_material.MaterialApp.router(
        routerConfig: source.routerConfig,
        scaffoldMessengerKey: scaffoldMessengerKey,
        routeInformationProvider: source.routeInformationProvider,
        routeInformationParser: source.routeInformationParser,
        routerDelegate: source.routerDelegate,
        backButtonDispatcher: source.backButtonDispatcher,
        onNavigationNotification: source.onNavigationNotification,
        builder: source.builder,
        title: source.title,
        onGenerateTitle: source.onGenerateTitle,
        color: source.color,
        theme: materialTheme,
        darkTheme: darkTheme?.copyWith(
          platform: TargetPlatform.android,
        ),
        themeMode: themeMode ?? sdk_material.ThemeMode.system,
        highContrastTheme: highContrastTheme?.copyWith(
          platform: TargetPlatform.android,
        ),
        highContrastDarkTheme: highContrastDarkTheme?.copyWith(
          platform: TargetPlatform.android,
        ),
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
        actions: actions ?? source.actions,
        restorationScopeId: source.restorationScopeId,
        scrollBehavior: source.scrollBehavior,
      );
    }

    return sdk_material.MaterialApp(
      navigatorKey: source.navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      navigatorObservers: source.navigatorObservers!,
      home: source.home,
      routes: source.routes!,
      initialRoute: source.initialRoute,
      onGenerateRoute: source.onGenerateRoute,
      onGenerateInitialRoutes: source.onGenerateInitialRoutes,
      onUnknownRoute: source.onUnknownRoute,
      onNavigationNotification: source.onNavigationNotification,
      builder: source.builder,
      title: source.title,
      onGenerateTitle: source.onGenerateTitle,
      color: source.color,
      theme: materialTheme,
      darkTheme: darkTheme?.copyWith(
        platform: TargetPlatform.android,
      ),
      themeMode: themeMode ?? sdk_material.ThemeMode.system,
      highContrastTheme: highContrastTheme?.copyWith(
        platform: TargetPlatform.android,
      ),
      highContrastDarkTheme: highContrastDarkTheme?.copyWith(
        platform: TargetPlatform.android,
      ),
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
      actions: actions ?? source.actions,
      restorationScopeId: source.restorationScopeId,
      scrollBehavior: source.scrollBehavior,
    );
  }
}
