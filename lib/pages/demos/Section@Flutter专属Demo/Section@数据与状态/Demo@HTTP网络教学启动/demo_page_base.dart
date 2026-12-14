import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/method_demo_item.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_helpers.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_http.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供网络操作页的共同结构与请求状态展示。

abstract class MethodDemoPageBase extends StatefulWidget {
  const MethodDemoPageBase({
    super.key,
    required this.client,
    required this.item,
  });

  final DemoHttpClient client;
  final MethodDemoItem item;
}

abstract class MethodDemoPageState<T extends MethodDemoPageBase>
    extends State<T> {
  bool loading = false;
  String statusText = '点击按钮发起请求';
  String requestPreview = '还没有请求内容';
  Object? renderData;
  Object? rawResponse;
  String? errorText;
  Object? errorBody;
  int? statusCode;
  Map<String, String>? responseHeaders;

  Future<DemoHttpResponse> performRequest({required bool triggerError});

  String buildRequestPreview({required bool triggerError});

  Widget buildSuccessResult(BuildContext context);

  Object? buildRawResponse(Object? body, DemoHttpResponse response) {
    return normalizeBody(body);
  }

  Object? buildRenderData(Object? body, DemoHttpResponse response) {
    return normalizeBody(body);
  }

  String successText() {
    return '${widget.item.method.label} 请求成功';
  }

  String failureText(int? code) {
    return '${widget.item.method.label} 请求失败（$code）';
  }

  String exceptionText(Object error) {
    return '${widget.item.method.label} 请求异常：$error';
  }

  Future<void> sendRequest({required bool triggerError}) async {
    setState(() {
      loading = true;
      errorText = null;
      errorBody = null;
      renderData = null;
      rawResponse = null;
      statusCode = null;
      responseHeaders = null;
      statusText = '${widget.item.method.label} 请求中...';
      requestPreview = buildRequestPreview(
        triggerError: triggerError,
      );
    });

    try {
      final response = await performRequest(
        triggerError: triggerError,
      );
      if (!mounted) {
        return;
      }
      final body = response.jsonBody ?? response.bodyText;

      if (response.isError) {
        setState(() {
          statusCode = response.statusCode;
          responseHeaders = response.headers;
          errorText = failureText(response.statusCode);
          errorBody = body;
          rawResponse = body;
          statusText = errorText!;
        });
        return;
      }

      setState(() {
        statusCode = response.statusCode;
        responseHeaders = response.headers;
        renderData = buildRenderData(body, response);
        rawResponse = buildRawResponse(body, response);
        statusText = successText();
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        errorText = exceptionText(error);
        statusText = errorText!;
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Widget buildIntroCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.dr),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LegacyText(
              widget.item.description,
              style: AppTextStyles.text(
                fontSize: 24.dsp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 16.dh,
            ),
            LegacyText('接口：${widget.item.path}'),
            SizedBox(
              height: 8.dh,
            ),
            LegacyText('状态：$statusText'),
            SizedBox(
              height: 16.dh,
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: loading
                        ? null
                        : () => sendRequest(
                            triggerError: false,
                          ),
                    child: LegacyText(loading ? '请求中...' : '发起请求'),
                  ),
                ),
                SizedBox(
                  width: 12.dw,
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading
                        ? null
                        : () => sendRequest(
                            triggerError: true,
                          ),
                    child: const LegacyText('触发错误'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildRenderSection() {
    if (errorText != null) {
      return DemoErrorView(
        errorText: errorText!,
        errorBody: errorBody,
      );
    }

    if (renderData == null) {
      return const LegacyText('还没有结果');
    }

    return buildSuccessResult(context);
  }

  Widget buildRawSection() {
    if (errorText != null) {
      return DemoTextBox(
        prettyJson(
          errorBody ??
              {
                'message': errorText,
              },
        ),
      );
    }

    if (rawResponse == null) {
      return const LegacyText('还没有响应');
    }

    return DemoTextBox(prettyJson(rawResponse));
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: LegacyText('${widget.item.method.label} Demo'),
      ),
      body: ListView(
        padding: EdgeInsets.all(demoScale.radius(16)),
        children: [
          buildIntroCard(),
          SizedBox(
            height: demoScale.height(16),
          ),
          DemoBlock(
            title: '请求预览',
            child: DemoTextBox(requestPreview),
          ),
          SizedBox(
            height: demoScale.height(16),
          ),
          DemoBlock(
            title: '渲染结果',
            child: buildRenderSection(),
          ),
          SizedBox(
            height: demoScale.height(16),
          ),
          DemoBlock(
            title: '原始响应',
            child: buildRawSection(),
          ),
        ],
      ),
    );
  }
}
