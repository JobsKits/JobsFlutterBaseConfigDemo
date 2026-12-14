import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/material.dart' as legacy show Colors, Theme, ThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// 作用：设置 GetX 应用的公共配置和页面入口。

/// 通用组件测试器（GetX 版本）
/// 支持 child 和 builder 两种方式
class JobsGetRunner extends StatelessWidget {
  final Widget? Function(BuildContext context)? builder;
  final Bindings? bindings;
  final List<NavigatorObserver>? navigatorObservers;
  final Widget? child;
  final String? title;

  const JobsGetRunner._internal({
    this.builder,
    this.bindings,
    this.navigatorObservers,
    this.child,
    this.title,
    super.key,
  });

  const JobsGetRunner(
    Widget? child, {
    Widget? Function(BuildContext context)? builder,
    Bindings? bindings,
    List<NavigatorObserver>? navigatorObservers,
    String? title,
    Key? key,
  }) : this._internal(
          child: child,
          builder: builder,
          navigatorObservers: navigatorObservers,
          bindings: bindings,
          title: title,
          key: key,
        );

  factory JobsGetRunner.builder({
    required Widget Function(BuildContext context) builder,
    Bindings? bindings,
    List<NavigatorObserver>? navigatorObservers,
    Widget? child,
    String? title,
    Key? key,
  }) =>
      JobsGetRunner._internal(
        builder: builder,
        navigatorObservers: navigatorObservers,
        bindings: bindings,
        title: title,
        key: key,
        child: child,
      );

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
        designSize: const Size(1125, 2436),
        minTextAdapt: true,
        splitScreenMode: true,
        rebuildFactor: RebuildFactors.change,
        builder: (context, _) => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: title ?? 'GetX Demo'.tr,
          theme: legacy.ThemeData(
            primarySwatch: legacy.Colors.blue,
          ),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Theme(
            data: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: legacy.Theme.of(context).brightness,
              ),
            ),
            child: ScaffoldMessenger(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          initialBinding: bindings,
          navigatorObservers: navigatorObservers ?? const [],
          home: Builder(
            builder: (ctx) => Scaffold(
              appBar: AppBar(
                title: Text(
                  title ?? (child?.runtimeType.toString() ?? 'Builder'.tr),
                ),
              ),
              body: SafeArea(
                child: Builder(
                  builder: (safeContext) =>
                      builder?.call(safeContext) ??
                      child ??
                      Center(
                        child: Text('请传入 child 或 builder'.tr),
                      ),
                ),
              ),
            ),
          ),
        ),
      );
}
