import 'package:flutter/widgets.dart';

// 作用：定义可在演示源码和说明页共用的内容。

/// 为复用公共骨架的 Demo 提供源码里的说明。
class JobsDemoDescription extends InheritedWidget {
  const JobsDemoDescription({
    super.key,
    required this.text,
    required super.child,
  });

  final String text;

  static String? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JobsDemoDescription>()?.text;

  @override
  bool updateShouldNotify(JobsDemoDescription oldWidget) =>
      text != oldWidget.text;
}
