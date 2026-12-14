import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'JobsRouteObserver.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@返回拦截与确认/PopConfirmWrapper.dart';
import 'package:jobs_flutter_base_config/commons/core/app_config.dart';

// 作用：定义路由感知页面基类，并在离开页面时退出路由观察。

abstract class RouteAwareStatefulPage extends StatefulWidget {
  final String title;
  final VoidCallback? onTap;
  final Widget? buttonChild;

  const RouteAwareStatefulPage({
    super.key,
    required this.title,
    this.onTap,
    this.buttonChild,
  });
}

abstract class RouteAwareState<T extends RouteAwareStatefulPage>
    extends State<T>
    with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ModalRoute.of(context) 取得当前页面所属的路由，因此在上下文已接入导航树后订阅它。
    routeObserver.subscribe(
      this,
      ModalRoute.of(context)! as PageRoute,
    );
  }

  @override
  void dispose() {
    // 页面离开组件树前注销，避免后续路由变化继续调用已经释放的 State。
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() => debugPrint('📥 ${widget.title} pushed');
  @override
  void didPop() => debugPrint('📤 ${widget.title} popped');
  // 相邻的上层路由被弹出时，当前页重新可见，适合在这里刷新上一页可能修改过的数据。
  @override
  void didPopNext() => debugPrint('🔙 Return to ${widget.title}');
  @override
  void didPushNext() => debugPrint('➡️ Navigate away from ${widget.title}');

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return PopConfirmWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '当前页面：${widget.title}'.tr,
                style: normalTextStyle(
                  fontSize: demoScale.font(24),
                ),
              ),
              SizedBox(
                height: demoScale.height(20),
              ),
              ElevatedButton(
                onPressed: widget.onTap,
                child: widget.buttonChild ?? Text('点我'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
