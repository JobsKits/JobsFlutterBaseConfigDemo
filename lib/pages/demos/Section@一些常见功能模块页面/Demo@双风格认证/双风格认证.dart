import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_profile_interactions/jobs_profile_interactions.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';

// 作用：在两种认证卡片间切换，体验登录、注册和找回密码的本地流程。
// 独立运行：flutter run -t "lib/pages/demos/Section@一些常见功能模块页面/Demo@双风格认证/双风格认证.dart"

void main() => runApp(
  const JobsDemoApp(
    home: AuthStylesDemo(),
    title: '双风格认证',
  ),
);

const demoDescription = '在两种认证卡片间切换，体验登录、注册和找回密码的本地流程。';

class AuthStylesDemo extends StatefulWidget {
  const AuthStylesDemo({super.key});

  @override
  State<AuthStylesDemo> createState() => _AuthStylesState();
}

class _AuthStylesState extends State<AuthStylesDemo> {
  final _demoAccounts = <String, String>{};
  final _history = <String, String?>{};
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _sliding = false;
  String? _current;

  Future<JobsAuthError?> _submit(JobsAuthRequest request) async {
    final known = _demoAccounts.containsKey(request.account);
    String t(String label) => uiTr(context, label);
    switch (request.mode) {
      case JobsAuthMode.register:
        if (known) {
          return (
            field: JobsAuthField.account,
            message: t('用户名已经被注册'),
          );
        }
        _demoAccounts[request.account] = request.password;
        uiNotice(context, '注册成功');
      case JobsAuthMode.recovery:
        if (!known) {
          return (
            field: JobsAuthField.account,
            message: t('不存在此用户名'),
          );
        }
        _demoAccounts[request.account] = request.password;
        if (_history.containsKey(request.account)) {
          _history[request.account] = null;
        }
        uiNotice(context, '密码已重置');
      case JobsAuthMode.login:
        if (!known) {
          return (
            field: JobsAuthField.account,
            message: t('不存在此用户名'),
          );
        }
        if (_demoAccounts[request.account] != request.password) {
          return (
            field: JobsAuthField.password,
            message: t('密码错误'),
          );
        }
        setState(() {
          _history[request.account] = request.remember
              ? request.password
              : null;
          _current = request.account;
        });
    }
    return null;
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Widget _demoChallenge(BuildContext context) => Column(
    children: [
      TextField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          labelText: uiTr(context, '手机号'),
        ),
        onChanged: (_) => setState(() {}),
      ),
      TextField(
        controller: _code,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: uiTr(context, '验证码'),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const Text('123456'),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '双风格认证')),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
        child: Column(
          children: [
            Wrap(
              spacing: JobsDemoScale.of(context).radius(8),
              children: [
                ChoiceChip(
                  label: Text(uiTr(context, '变形面板')),
                  selected: !_sliding,
                  onSelected: (_) => setState(() => _sliding = false),
                ),
                ChoiceChip(
                  label: Text(uiTr(context, '滑动卡片')),
                  selected: _sliding,
                  onSelected: (_) => setState(() => _sliding = true),
                ),
              ],
            ),
            SizedBox(
              height: JobsDemoScale.of(context).height(20),
            ),
            if (_current case final account?) ...[
              Text(account),
              TextButton(
                onPressed: () => setState(() => _current = null),
                child: Text(uiTr(context, '重新锁定')),
              ),
            ] else
              JobsAuthDoor(
                translate: (key) => uiTr(context, key),
                submit: _submit,
                sliding: _sliding,
                challenge: _demoChallenge,
                challengeValid:
                    _phone.text.trim().isNotEmpty && _code.text == '123456',
                suggestions: [
                  for (final entry in _history.entries)
                    (
                      name: entry.key,
                      password: entry.value,
                    ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
