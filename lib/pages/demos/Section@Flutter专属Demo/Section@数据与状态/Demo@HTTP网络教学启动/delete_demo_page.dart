import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_helpers.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_page_base.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_http.dart';

// 作用：展示DELETE 请求的参数、执行过程和结果。

class DeleteDemoPage extends MethodDemoPageBase {
  const DeleteDemoPage({
    super.key,
    required super.client,
    required super.item,
  });

  @override
  State<DeleteDemoPage> createState() => _DeleteDemoPageState();
}

class _DeleteDemoPageState extends MethodDemoPageState<DeleteDemoPage> {
  @override
  Future<DemoHttpResponse> performRequest({required bool triggerError}) {
    return widget.client.deleteJson(
      triggerError
          ? '/api/errors/delete'
          : '/api/delete/order/ORD-20260324-0001',
    );
  }

  @override
  String buildRequestPreview({required bool triggerError}) {
    return triggerError
        ? 'DELETE /api/errors/delete'
        : 'DELETE /api/delete/order/ORD-20260324-0001';
  }

  @override
  Widget buildSuccessResult(BuildContext context) {
    final root = asMap(renderData);
    final data = asMap(root['data']);
    return LegacyText('已删除订单：${data['deletedOrderId'] ?? '--'}');
  }
}
