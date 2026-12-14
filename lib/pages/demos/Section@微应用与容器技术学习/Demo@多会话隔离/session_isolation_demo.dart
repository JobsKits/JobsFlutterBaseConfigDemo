import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_lab_runtime/jobs_lab_runtime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../demo_hub/micro_document.dart';
import '../../../demo_hub/micro_web_view.dart';

// 作用：在不同账号中分别写入计数、保存或读取本地文本。Web 草稿按账号隔离，退出演示后释放。
// 独立运行：flutter run -t "lib/pages/demos/Section@微应用与容器技术学习/Demo@多会话隔离/session_isolation_demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: SessionIsolationDemo(),
  ),
);

const sessionIsolationDescription =
    '在不同账号中分别写入计数、保存或读取本地文本。Web 草稿按账号隔离，退出演示后释放。';

const sessionIsolationTitle = '应用多开：宿主内独立账号会话';

class SessionIsolationDemo extends StatefulWidget {
  const SessionIsolationDemo({super.key});

  @override
  State<SessionIsolationDemo> createState() => _SessionIsolationDemoState();
}

class _SessionIsolationDemoState extends State<SessionIsolationDemo> {
  final _input = TextEditingController();
  final _drafts = <String, String>{};
  final _webDrafts = <String, Map<String, String>>{};
  final _webGenerations = <String, int>{};
  final _opened = <String>{'A'};
  static const _accounts = ['A', 'B', 'C'];
  String _session = 'A';
  bool _busy = true;
  String _status = '';
  int _generation = 0;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _key(String session) => 'jobs_demo_session.$session.note';
  String _countKey(String session) => 'jobs_demo_session.$session.count';

  Future<void> _load() async {
    final session = _session;
    final generation = ++_generation;
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted || generation != _generation) return;
      final content =
          _drafts[session] ?? preferences.getString(_key(session)) ?? '';
      setState(() {
        _input.text = content;
        _count = preferences.getInt(_countKey(session)) ?? 0;
        _busy = false;
        _status = '读取';
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() {
          _busy = false;
          _status = '失败';
        });
      }
    }
  }

  Future<void> _save() async {
    final session = _session;
    final content = _input.text;
    final generation = ++_generation;
    setState(() => _busy = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _key(session),
        content,
      );
      if (!mounted || generation != _generation) return;
      if (saved) _drafts.remove(session);
      setState(() {
        _busy = false;
        _status = saved ? '已保存' : '保存失败';
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() {
          _busy = false;
          _status = '保存失败';
        });
      }
    }
  }

  void _switch(String session) {
    if (session == _session) return;
    _drafts[_session] = _input.text;
    setState(() {
      _session = session;
      _opened.add(session);
    });
    _load();
  }

  Future<void> _changeCount(int delta) async {
    final key = _countKey(_session);
    final next = _count + delta;
    setState(() => _busy = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setInt(key, next);
      if (!mounted) return;
      setState(() {
        if (saved) _count = next;
        _status = saved ? '已保存' : '保存失败';
      });
    } on Object {
      if (mounted) setState(() => _status = '保存失败');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetAccount() async {
    // showDialog 创建独立的对话框路由。builder 收到对话框上下文，关闭后可返回选择结果。
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tr(dialog, '退出当前账号并清空其数据')),
        actions: [
          TextButton(
            // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(tr(dialog, '取消')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(tr(dialog, '确定')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final session = _session;
    setState(() => _busy = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      final removed = await preferences.remove(_key(session));
      if (!removed || !await preferences.remove(_countKey(session))) {
        throw StateError('Account reset failed');
      }
      if (!mounted) return;
      setState(() {
        _drafts.remove(session);
        _webDrafts.remove(session);
        _webGenerations[session] = (_webGenerations[session] ?? 0) + 1;
      });
      await _load();
    } on Object {
      if (mounted)
        setState(() {
          _busy = false;
          _status = '失败';
        });
    }
  }

  Future<Map<String, Object?>> _webRequest(
    String account,
    int generation,
    Object? message,
  ) {
    if (!mounted || (_webGenerations[account] ?? 0) != generation) {
      return Future.value({
        'ok': false,
      });
    }
    final drafts = _webDrafts.putIfAbsent(
      account,
      () => {},
    );
    return JobsLabBridge(
      appId: 'account-$account',
      allowedMethods: const {'echo', 'storage.get', 'storage.set'},
      capabilities: {
        'echo': (args) => args['value'],
        'storage.get': (args) => drafts[args['key']],
        'storage.set': (args) {
          final key = args['key'];
          final value = args['value'];
          if (key is! String || value is! String) return false;
          drafts[key] = value;
          return true;
        },
      },
    ).dispatch(message);
  }

  @override
  void dispose() {
    _generation++;
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: sessionIsolationDescription,
      title: Text(tr(context, sessionIsolationTitle)),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
      children: [
        Text(
          tr(context, '独立存储'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        Wrap(
          spacing: JobsDemoScale.of(context).width(12),
          runSpacing: JobsDemoScale.of(context).height(8),
          children: _accounts
              .map(
                (session) => ChoiceChip(
                  label: Text('${tr(context, '会话')} $session'),
                  selected: session == _session,
                  onSelected: _busy ? null : (_) => _switch(session),
                ),
              )
              .toList(),
        ),
        Wrap(
          spacing: JobsDemoScale.of(context).width(12),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${tr(context, '原生计数')}：$_count',
              key: const ValueKey('session-count'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _changeCount(1),
              child: const Text('+1'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _changeCount(-1),
              child: const Text('−1'),
            ),
          ],
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(20),
        ),
        SelectableText(_key(_session)),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        TextField(
          key: const ValueKey('session-content'),
          enabled: !_busy,
          controller: _input,
          minLines: 3,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: tr(context, '内容'),
          ),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        if (_busy) const LinearProgressIndicator(),
        Wrap(
          spacing: JobsDemoScale.of(context).width(12),
          runSpacing: JobsDemoScale.of(context).height(8),
          children: [
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(tr(context, '保存')),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () {
                      _drafts.remove(_session);
                      _load();
                    },
              child: Text(tr(context, '读取')),
            ),
            TextButton(
              onPressed: _busy ? null : _resetAccount,
              child: Text(tr(context, '退出当前账号并清空其数据')),
            ),
          ],
        ),
        if (_status.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              top: JobsDemoScale.of(context).height(16),
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(tr(context, _status)),
            ),
          ),
        SizedBox(
          height: JobsDemoScale.of(context).height(12),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(280),
          child: IndexedStack(
            index: _accounts.indexOf(_session),
            sizing: StackFit.expand,
            children: [
              for (final account in _accounts)
                if (_opened.contains(account))
                  Builder(
                    builder: (context) {
                      final generation = _webGenerations[account] ?? 0;
                      return MicroWebView(
                        key: ValueKey('session-$account-$generation'),
                        html: microDocument(
                          context,
                          'account-$account',
                        ),
                        onRequest: (message) =>
                            _webRequest(account, generation, message),
                      );
                    },
                  )
                else
                  const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    ),
  );
}
