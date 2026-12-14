import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../../../demo_hub/interop_strings.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：Flutter 主动发送文本，由原生代码转换为大写并返回 UTF-8 字节数。
// 独立运行：flutter run -t "lib/pages/demos/Section@3rd集成@区分设备条件编译/Demo@Flutter调用原生代码/Flutter调用原生代码.dart"

void main() => runApp(
  const JobsDemoApp(
    home: FlutterCallsNativeDemo(),
  ),
);

const flutterCallsNativeTitle = 'Flutter 调用原生代码';
const flutterCallsNativeDescription = 'Flutter 主动发送文本，由原生代码转换为大写并返回 UTF-8 字节数。';
const flutterCallsNativeChannel = MethodChannel(
  'com.jobs.demo/flutter_calls_native',
);

enum NativeCallLanguage {
  swift('Swift'),
  kotlin('Kotlin'),
  java('Java'),
  arkts('ArkTS');

  const NativeCallLanguage(this.label);

  final String label;

  static List<NativeCallLanguage> get available {
    if (kIsWeb) return const [];
    final platform = defaultTargetPlatform;
    if (platform == TargetPlatform.iOS) return const [swift];
    if (platform == TargetPlatform.android) return const [kotlin, java];
    // 鸿蒙 Flutter SDK 在 TargetPlatform 中提供 ohos，主线 SDK 仍可编译。
    if (platform.name == 'ohos') return const [arkts];
    return const [];
  }
}

class _NativeCallResult {
  const _NativeCallResult(
    this.language,
    this.system,
    this.uppercase,
    this.bytes,
  );

  final String language;
  final String system;
  final String uppercase;
  final int bytes;

  factory _NativeCallResult.fromReply(
    Object? reply,
    NativeCallLanguage expected,
  ) {
    if (reply is! Map<Object?, Object?>) {
      throw const FormatException('Invalid native response');
    }
    final language = reply['language'];
    final system = reply['system'];
    final uppercase = reply['uppercase'];
    final bytes = reply['utf8Bytes'];
    if (language != expected.label ||
        system is! String ||
        uppercase is! String ||
        bytes is! int ||
        bytes < 0) {
      throw const FormatException('Invalid native response');
    }
    return _NativeCallResult(
      expected.label,
      system,
      uppercase,
      bytes,
    );
  }
}

class FlutterCallsNativeDemo extends StatefulWidget {
  const FlutterCallsNativeDemo({super.key});

  @override
  State<FlutterCallsNativeDemo> createState() => _FlutterCallsNativeDemoState();
}

class _FlutterCallsNativeDemoState extends State<FlutterCallsNativeDemo> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final _input = TextEditingController(
    text: 'hello from Flutter',
  );
  bool _busy = false;
  _NativeCallResult? _result;
  String? _errorKey;
  String? _errorDetail;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit(NativeCallLanguage target) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _result = null;
      _errorKey = null;
      _errorDetail = null;
    });
    try {
      final response = await flutterCallsNativeChannel.invokeMethod<Object?>(
        'processText',
        {
          'implementation': target.name,
          'text': _input.text,
        },
      );
      final result = _NativeCallResult.fromReply(response, target);
      if (mounted) setState(() => _result = result);
    } on MissingPluginException {
      if (mounted) setState(() => _errorKey = '当前宿主未接入原生调用通道');
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _errorKey = '原生调用失败';
          _errorDetail = error.code;
        });
      }
    } on FormatException {
      if (mounted) setState(() => _errorKey = '原生返回的数据格式不正确');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final available = NativeCallLanguage.available;
    final result = _result;
    final errorKey = _errorKey;
    final title = interopTr(context, flutterCallsNativeTitle);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(title),
        description: flutterCallsNativeDescription,
      ),
      body: ListView(
        padding: EdgeInsets.all(scale.radius(20)),
        children: [
          Text(
            interopTr(
              context,
              flutterCallsNativeDescription,
            ),
          ),
          SizedBox(
            height: scale.height(16),
          ),
          TextField(
            controller: _input,
            maxLength: 256,
            readOnly: _busy,
            decoration: InputDecoration(
              labelText: tr(context, '内容'),
            ),
          ),
          if (available.isEmpty)
            Text(interopTr(context, '当前平台没有此原生调用示例'))
          else
            Wrap(
              spacing: scale.width(8),
              runSpacing: scale.height(8),
              children: [
                for (final target in available)
                  FilledButton(
                    key: ValueKey('flutter-calls-native-${target.name}'),
                    onPressed: _busy ? null : () => _submit(target),
                    child: Text('Flutter → ${target.label}'),
                  ),
              ],
            ),
          if (_busy) ...[
            SizedBox(
              height: scale.height(16),
            ),
            const LinearProgressIndicator(),
          ],
          if (errorKey != null) ...[
            SizedBox(
              height: scale.height(16),
            ),
            Text(
              [interopTr(context, errorKey), ?_errorDetail].join(' · '),
              style: AppTextStyles.colored(
                color: colors.error,
              ),
            ),
          ],
          if (result != null) ...[
            SizedBox(
              height: scale.height(20),
            ),
            Card(
              child: Padding(
                padding: EdgeInsets.all(scale.radius(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${result.language} · ${result.system}'),
                    SizedBox(
                      height: scale.height(8),
                    ),
                    SelectableText(result.uppercase),
                    SizedBox(
                      height: scale.height(8),
                    ),
                    Text(
                      '${interopTr(context, 'UTF-8 字节数')} · ${result.bytes}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
