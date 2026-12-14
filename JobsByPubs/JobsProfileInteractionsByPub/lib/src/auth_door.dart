import 'package:material_ui/material_ui.dart';
import 'feedback.dart';

// 作用：提供登录、注册与找回密码表单，并把输入交给调用方验证。

enum JobsAuthMode { login, register, recovery }

enum JobsAuthField { account, password, confirmation }

typedef JobsAuthRequest = ({
  JobsAuthMode mode,
  String account,
  String password,
  bool remember,
});

typedef JobsAuthError = ({
  JobsAuthField field,
  String message,
});
typedef JobsAuthSuggestion = ({
  String name,
  String? password,
});

class JobsAuthDoor extends StatefulWidget {
  const JobsAuthDoor({
    super.key,
    required this.translate,
    required this.submit,
    this.sliding = false,
    this.suggestions = const [],
    this.challenge,
    this.challengeValid = true,
  });

  final String Function(String) translate;
  final Future<JobsAuthError?> Function(JobsAuthRequest) submit;
  final bool sliding;
  final List<JobsAuthSuggestion> suggestions;
  final WidgetBuilder? challenge;
  final bool challengeValid;

  @override
  State<JobsAuthDoor> createState() => _JobsAuthDoorState();
}

class _JobsAuthDoorState extends State<JobsAuthDoor> {
  final _account = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _accountFocus = FocusNode();
  final _feedback = JobsInteractionFeedback();
  JobsAuthMode _mode = JobsAuthMode.login;
  JobsAuthError? _error;
  bool _selectedSuggestion = false;
  bool _remember = false;
  bool _busy = false;

  String t(String key) => widget.translate(key);

  bool get _needsConfirmation => _mode != JobsAuthMode.login;

  bool get _mismatch =>
      _needsConfirmation &&
      _confirm.text.isNotEmpty &&
      _confirm.text != _password.text;

  bool get _canSubmit {
    final size = _password.text.runes.length;
    return !_busy &&
        _account.text.trim().isNotEmpty &&
        size >= 4 &&
        size <= 128 &&
        (!_needsConfirmation ||
            (_confirm.text == _password.text && widget.challengeValid));
  }

  void _changed() => setState(() => _error = null);

  void _switchMode(JobsAuthMode mode) {
    if (_busy || _mode == mode) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _feedback.play();
    setState(() {
      _mode = mode;
      _error = null;
      _password.clear();
      _confirm.clear();
    });
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _busy = true);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final error = await widget.submit((
        mode: _mode,
        account: _account.text.trim(),
        password: _password.text,
        remember: _remember,
      ));
      if (!mounted) return;
      setState(() {
        _error = error;
        if (error == null) {
          _password.clear();
          _confirm.clear();
          _mode = JobsAuthMode.login;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = (
            field: JobsAuthField.password,
            message: t('操作未完成'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    _confirm.dispose();
    _accountFocus.dispose();
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _account.text.trim().toLowerCase();
    final matches =
        query.isNotEmpty && !_selectedSuggestion && _mode == JobsAuthMode.login
        ? widget.suggestions
              .where((item) => item.name.toLowerCase().contains(query))
              .take(5)
        : const <JobsAuthSuggestion>[];
    final title = switch (_mode) {
      JobsAuthMode.login => '登录',
      JobsAuthMode.register => '注册',
      JobsAuthMode.recovery => '重置密码',
    };
    final railTitle = _mode == JobsAuthMode.login ? '新用户注册' : '返回登录';
    final railIcon = _mode == JobsAuthMode.login
        ? Icons.person_add_outlined
        : Icons.arrow_back_rounded;
    final nextMode = _mode == JobsAuthMode.login
        ? JobsAuthMode.register
        : JobsAuthMode.login;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(
            milliseconds: 230,
          );
    final rail = TextButton(
      onPressed: _busy ? null : () => _switchMode(nextMode),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 17,
            child: Icon(
              railIcon,
              size: 18,
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            t(railTitle),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: duration,
        alignment: Alignment.topCenter,
        child: Row(
          children: [
            if (!widget.sliding && _mode != JobsAuthMode.login)
              SizedBox(
                width: 64,
                child: rail,
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: ListenableBuilder(
                  listenable: _accountFocus,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t(title),
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      _DoorField(
                        controller: _account,
                        focus: _accountFocus,
                        label: t('账号'),
                        error: _error?.field == JobsAuthField.account
                            ? _error?.message
                            : null,
                        onChanged: () {
                          _selectedSuggestion = false;
                          _changed();
                        },
                      ),
                      if (_accountFocus.hasFocus)
                        for (final item in matches)
                          InkWell(
                            onTap: () {
                              _account.text = item.name;
                              _password.text = item.password ?? '';
                              setState(() {
                                _selectedSuggestion = true;
                                _remember = item.password != null;
                                _error = null;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: _highlight(
                                item.name,
                                query,
                                theme.colorScheme.primary,
                              ),
                            ),
                          ),
                      _DoorField(
                        key: ValueKey(_mode),
                        controller: _password,
                        label: t('密码'),
                        secret: true,
                        error: _error?.field == JobsAuthField.password
                            ? _error?.message
                            : null,
                        onChanged: _changed,
                      ),
                      if (_needsConfirmation)
                        _DoorField(
                          controller: _confirm,
                          label: t('确认密码'),
                          secret: true,
                          error: _mismatch
                              ? t('两次输入内容不一致')
                              : _error?.field == JobsAuthField.confirmation
                              ? _error?.message
                              : null,
                          onChanged: _changed,
                        ),
                      if (_needsConfirmation && widget.challenge != null)
                        widget.challenge!(context),
                      if (_mode == JobsAuthMode.login)
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TextButton.icon(
                              icon: Icon(
                                _remember
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                size: 18,
                              ),
                              label: Text(t('记住密码')),
                              onPressed: _busy
                                  ? null
                                  : () =>
                                        setState(() => _remember = !_remember),
                            ),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _switchMode(JobsAuthMode.recovery),
                              child: Text(t('找回密码')),
                            ),
                          ],
                        ),
                      FilledButton(
                        onPressed: _canSubmit ? _submit : null,
                        child: Text(t(title)),
                      ),
                      Text(
                        t('Jobs 荣誉出品'),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      if (widget.sliding) rail,
                    ],
                  ),
                ),
              ),
            ),
            if (!widget.sliding && _mode == JobsAuthMode.login)
              SizedBox(
                width: 64,
                child: rail,
              ),
          ],
        ),
      ),
    );
  }

  Widget _highlight(
    String name,
    String query,
    Color accent,
  ) {
    final start = name.toLowerCase().indexOf(query);
    final end = start + query.length;
    if (start < 0 || end > name.length) return Text(name);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: name.substring(0, start),
          ),
          TextSpan(
            text: name.substring(start, end),
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: name.substring(end),
          ),
        ],
      ),
    );
  }
}

class _DoorField extends StatefulWidget {
  const _DoorField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.error,
    this.focus,
    this.secret = false,
  });

  final TextEditingController controller;
  final FocusNode? focus;
  final String label;
  final String? error;
  final bool secret;
  final VoidCallback onChanged;

  @override
  State<_DoorField> createState() => _DoorFieldState();
}

class _DoorFieldState extends State<_DoorField>
    with SingleTickerProviderStateMixin {
  final _ownedFocus = FocusNode();
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 270,
    ),
  );
  final _offset = TweenSequence<double>([
    for (final (from, to) in [
      (0.0, -5.0),
      (-5.0, 4.0),
      (4.0, -3.0),
      (-3.0, 0.0),
    ])
      TweenSequenceItem(
        tween: Tween(
          begin: from,
          end: to,
        ),
        weight: 1,
      ),
  ]);
  bool _visible = false;

  @override
  void didUpdateWidget(covariant _DoorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != null &&
        widget.error != oldWidget.error &&
        !MediaQuery.disableAnimationsOf(context)) {
      _shake.forward(
        from: 0,
      );
    }
  }

  @override
  void dispose() {
    _ownedFocus.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focus = widget.focus ?? _ownedFocus;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(
        top: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.error case final message?)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(
                  color: colors.error,
                ),
              ),
            ),
          ListenableBuilder(
            listenable: Listenable.merge([focus, widget.controller, _shake]),
            builder: (context, _) {
              final border = OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(
                  color: widget.error != null ? colors.error : colors.outline,
                ),
              );
              return Transform.translate(
                offset: Offset(
                  _offset.evaluate(_shake),
                  0,
                ),
                child: TextField(
                  controller: widget.controller,
                  focusNode: focus,
                  autocorrect: false,
                  obscureText: widget.secret && !_visible,
                  onChanged: (_) => widget.onChanged(),
                  decoration: InputDecoration(
                    labelText: widget.label,
                    enabledBorder: border,
                    focusedBorder: widget.error == null ? null : border,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (focus.hasFocus && widget.controller.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(
                              Icons.cancel_outlined,
                              size: 17,
                            ),
                            onPressed: () {
                              widget.controller.clear();
                              widget.onChanged();
                            },
                          ),
                        if (widget.secret)
                          IconButton(
                            icon: Icon(
                              _visible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 18,
                            ),
                            onPressed: () =>
                                setState(() => _visible = !_visible),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
