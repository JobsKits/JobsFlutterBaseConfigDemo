import 'package:flutter/widgets.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：独立运行示例，展示如何用公共运行器启动页面。

void main() {
  runApp(
    const JobsMaterialRunner(
      Center(
        child: Text('Hello JobsRunners'),
      ),
      title: 'jobs_runners demo',
    ),
  );
}
