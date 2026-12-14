import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo_config.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo_service.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供友盟授权、初始化、统计和异常演示的操作界面。

class UmengDemoPage extends StatefulWidget {
  const UmengDemoPage({
    super.key,
    required this.service,
  });

  final UmengDemoService service;

  @override
  State<UmengDemoPage> createState() => _UmengDemoPageState();
}

class _UmengDemoPageState extends State<UmengDemoPage> {
  bool _consent = false;
  bool _isPerformingAction = false;

  @override
  void initState() {
    super.initState();
    _consent = widget.service.isInitialized;
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _isPerformingAction = true;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LegacyText('操作未完成：$error'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPerformingAction = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final service = widget.service;
        final colors = Theme.of(context).colorScheme;
        final busy = service.isInitializing || _isPerformingAction;
        final canReport = service.isSupported && service.isInitialized && !busy;
        final buttonStyle = FilledButton.styleFrom(
          disabledForegroundColor: colors.onSurface,
          disabledBackgroundColor: colors.surfaceContainerHighest,
          padding: EdgeInsets.symmetric(
            horizontal: demoScale.width(20),
            vertical: demoScale.height(14),
          ),
        );
        final outlineStyle = OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          disabledForegroundColor: colors.onSurface,
          padding: EdgeInsets.symmetric(
            horizontal: demoScale.width(20),
            vertical: demoScale.height(14),
          ),
        );

        return Scaffold(
          appBar: JobsDemoAppBar(
            toolbarHeight: MediaQuery.textScalerOf(context)
                .scale(kToolbarHeight),
            title: const LegacyText('友盟统计与崩溃演示'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(demoScale.radius(16)),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: demoScale.width(840),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildStatus(context),
                      SizedBox(
                        height: demoScale.height(16),
                      ),
                      _DemoSection(
                        title: '一、隐私同意与初始化',
                        children: [
                          const _Description(
                            '本演示通过 Flutter 插件接入友盟移动统计与 U-APM。'
                            '同意后才初始化 SDK、采集并处理演示统计及异常数据。',
                          ),
                          SizedBox(
                            height: demoScale.height(8),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const LegacyText('我已了解并同意本次演示的数据采集'),
                            value: _consent,
                            onChanged: busy || service.isInitialized
                                ? null
                                : (value) {
                                    setState(() {
                                      _consent = value ?? false;
                                    });
                                  },
                          ),
                          SizedBox(
                            height: demoScale.height(8),
                          ),
                          Wrap(
                            spacing: demoScale.width(12),
                            runSpacing: demoScale.height(12),
                            children: [
                              FilledButton(
                                style: buttonStyle,
                                onPressed:
                                    _consent &&
                                        service.isSupported &&
                                        !service.isInitialized &&
                                        !busy
                                    ? () => _runAction(
                                        () => service.initialize(
                                          consent: _consent,
                                        ),
                                      )
                                    : null,
                                child: LegacyText(
                                  service.isInitializing
                                      ? '正在初始化…'
                                      : service.isInitialized
                                      ? '初始化已调用'
                                      : '同意并初始化 / 重试',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          const _Description(
                            '初始化失败后，可保留同意勾选并点击重试。'
                            '本页仅供 SDK 接入验证，正式应用应接入自己的隐私政策与同意流程。',
                          ),
                        ],
                      ),
                      SizedBox(
                        height: demoScale.height(16),
                      ),
                      _DemoSection(
                        title: '二、移动统计',
                        children: [
                          const _Description(
                            '自定义事件：demo_button_click。'
                            '演示账号：test_user_001；可分别验证事件、登录和退出。',
                          ),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          LegacyText('当前账号：${service.userId ?? '未登录'}'),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          Wrap(
                            spacing: demoScale.width(12),
                            runSpacing: demoScale.height(12),
                            children: [
                              FilledButton(
                                style: buttonStyle,
                                onPressed: canReport
                                    ? () => _runAction(service.trackEvent)
                                    : null,
                                child: const LegacyText('发送自定义事件'),
                              ),
                              OutlinedButton(
                                style: outlineStyle,
                                onPressed: canReport
                                    ? () => _runAction(
                                        () => service.signIn('test_user_001'),
                                      )
                                    : null,
                                child: const LegacyText('登录演示账号'),
                              ),
                              OutlinedButton(
                                style: outlineStyle,
                                onPressed: canReport && service.userId != null
                                    ? () => _runAction(service.signOut)
                                    : null,
                                child: const LegacyText('退出演示账号'),
                              ),
                              OutlinedButton(
                                style: outlineStyle,
                                onPressed: () {
                                  // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      settings: const RouteSettings(
                                        name: '/umeng/detail',
                                      ),
                                      builder: (_) => const _UmengDetailPage(),
                                    ),
                                  );
                                },
                                child: const LegacyText('打开统计子页'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(
                        height: demoScale.height(16),
                      ),
                      _DemoSection(
                        title: '三、U-APM 异常测试',
                        children: [
                          const _Description(
                            'U-APM 提供类似 Bugly 的异常监控能力。'
                            '下方分别验证主动捕获、Flutter 框架和异步异常。'
                            '这些按钮用于制造测试异常，不故意终止应用进程。',
                          ),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          Wrap(
                            spacing: demoScale.width(12),
                            runSpacing: demoScale.height(12),
                            children: [
                              FilledButton(
                                style: buttonStyle,
                                onPressed: canReport
                                    ? () => _runAction(
                                        service.reportCaughtException,
                                      )
                                    : null,
                                child: const LegacyText('捕获异常上报'),
                              ),
                              OutlinedButton(
                                style: outlineStyle,
                                onPressed: canReport
                                    ? service.triggerFrameworkError
                                    : null,
                                child: const LegacyText('Flutter 框架异常'),
                              ),
                              OutlinedButton(
                                style: outlineStyle,
                                onPressed: canReport
                                    ? service.triggerAsyncError
                                    : null,
                                child: const LegacyText('异步异常'),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          const _Description(
                            '调试器可能在测试异常处暂停，继续运行后检查日志。'
                            '控制台中的测试异常输出属于预期现象。',
                          ),
                        ],
                      ),
                      SizedBox(
                        height: demoScale.height(16),
                      ),
                      _DemoSection(
                        title: '四、平台配置',
                        children: [
                          _AppKey(
                            label: 'Android AppKey',
                            value: UmengDemoConfig.androidAppKey,
                          ),
                          _AppKey(
                            label: 'iOS AppKey',
                            value: UmengDemoConfig.iosAppKey,
                          ),
                          _AppKey(
                            label: '鸿蒙 AppKey',
                            value: UmengDemoConfig.harmonyAppKey,
                          ),
                          LegacyText('渠道：${UmengDemoConfig.channel}'),
                          SizedBox(
                            height: demoScale.height(12),
                          ),
                          const _Description(
                            '鸿蒙 AppKey 已配置；当前鸿蒙宿主与插件尚未适配，'
                            '不能据此认定鸿蒙已完成接入。Web 和桌面端仅展示此页，不执行原生 SDK 上报。',
                          ),
                        ],
                      ),
                      SizedBox(
                        height: demoScale.height(16),
                      ),
                      _buildLogs(context, outlineStyle),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatus(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final service = widget.service;
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(demoScale.radius(20)),
      decoration: DemoDecorations.rounded(
        color: colors.primaryContainer,
        radius: demoScale.radius(16),
      ),
      child: DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          color: colors.onPrimaryContainer,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LegacyText(
              '${service.platformLabel} · ${service.status}',
              style: AppTextStyles.text(
                fontWeight: FontWeight.w700,
                fontSize: demoScale.font(18),
              ),
            ),
            SizedBox(
              height: demoScale.height(12),
            ),
            LegacyText(
              service.isSupported
                  ? '日志中的调用完成表示交给 SDK 本地队列，不等于服务端已收到。'
                        '离线重试按各 SDK 策略处理，Dart 异常不保证跨进程保留，'
                        '最终以友盟后台数据为准。'
                  : '当前平台不支持此原生 SDK，不会显示上报成功。'
                        '请在已配置的 Android 或 iOS 真机上验证。',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogs(BuildContext context, ButtonStyle outlineStyle) {
    final demoScale = JobsDemoScale.of(context);
    final service = widget.service;
    final colors = Theme.of(context).colorScheme;
    return _DemoSection(
      title: '五、调用日志',
      children: [
        Wrap(
          spacing: demoScale.width(12),
          runSpacing: demoScale.height(12),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LegacyText('共 ${service.logs.length} 条'),
            OutlinedButton(
              style: outlineStyle,
              onPressed: () {
                setState(() {});
              },
              child: const LegacyText('重新加载'),
            ),
            OutlinedButton(
              style: outlineStyle,
              onPressed: service.logs.isEmpty ? null : service.clearLogs,
              child: const LegacyText('清空日志'),
            ),
          ],
        ),
        SizedBox(
          height: demoScale.height(12),
        ),
        const _Description('重新加载仅刷新本机日志，不查询服务端，也不重复发送事件。'),
        SizedBox(
          height: demoScale.height(16),
        ),
        if (service.logs.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(demoScale.radius(24)),
            decoration: DemoDecorations.rounded(
              color: colors.surfaceContainerHighest,
              radius: demoScale.radius(12),
            ),
            child: Column(
              children: [
                LegacyText(
                  '暂无调用记录',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(
                  height: demoScale.height(8),
                ),
                const LegacyText('同意并初始化后，操作上方演示按钮即可查看本机调用记录。'),
                SizedBox(
                  height: demoScale.height(12),
                ),
                OutlinedButton(
                  style: outlineStyle,
                  onPressed: () {
                    setState(() {});
                  },
                  child: const LegacyText('重新加载日志'),
                ),
              ],
            ),
          )
        else
          for (final log in service.logs)
            Padding(
              padding: EdgeInsets.only(
                bottom: demoScale.height(10),
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(demoScale.radius(12)),
                decoration: DemoDecorations.outline(
                  color: log.isError ? colors.errorContainer : colors.surface,
                  radius: demoScale.radius(10),
                  stroke: colors.outlineVariant,
                ),
                child: SelectableText(
                  '${_formatTime(log.time)}  ${log.message}',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: log.isError
                        ? colors.onErrorContainer
                        : colors.onSurface,
                  ),
                ),
              ),
            ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(time.hour)}:${twoDigits(time.minute)}:'
        '${twoDigits(time.second)}';
  }
}

class _DemoSection extends StatelessWidget {
  const _DemoSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: colors.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(demoScale.radius(16)),
      ),
      child: Padding(
        padding: EdgeInsets.all(demoScale.radius(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LegacyText(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(
              height: demoScale.height(12),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final secondary = Color.lerp(
      colors.onSurface,
      colors.surface,
      0.18,
    )!;
    return LegacyText(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: secondary,
        height: 1.6,
      ),
    );
  }
}

class _AppKey extends StatelessWidget {
  const _AppKey({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: demoScale.height(12),
      ),
      child: SelectableText('$label\n$value'),
    );
  }
}

class _UmengDetailPage extends StatelessWidget {
  const _UmengDetailPage();

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: const LegacyText('页面统计子页'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(demoScale.radius(20)),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: demoScale.width(840),
              ),
              child: _DemoSection(
                title: '页面访问统计演示',
                children: [
                  const _Description(
                    '当前路由：/umeng/detail。进入与离开由宿主路由观察器记录，'
                    '用于验证页面访问及停留统计。请先在上一页同意并初始化 SDK。'
                    '返回后可查看调用日志，统计结果以友盟后台为准。',
                  ),
                  SizedBox(
                    height: demoScale.height(20),
                  ),
                  OutlinedButton(
                    // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
                    onPressed: () => Navigator.of(context).pop(),
                    child: const LegacyText('返回演示主页'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
