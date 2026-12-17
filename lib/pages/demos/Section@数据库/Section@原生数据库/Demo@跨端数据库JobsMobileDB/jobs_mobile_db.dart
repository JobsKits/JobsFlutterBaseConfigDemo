// dart format off
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_mobile_db/jobs_mobile_db.dart';
import 'package:material_ui/material_ui.dart';
import 'strings.dart';
// dart format on

// 作用：从首页或独立入口操作两个隔离样例库，所有统计均来自数据库回读。
void main() => runApp(
  const JobsDemoApp(
    title: 'JobsMobileDB',
    home: JobsMobileDBDemo(),
  ),
);

Future<Map<String, dynamic>> runDatabase(Map<String, Object> request) {
  final database = JobsMobileDB(
    account: SampleAccount.values.byName(
      (request['account'] as String).toLowerCase(),
    ),
  );
  return database.run(
    SampleAction.values.byName(request['action'] as String),
    page: request['page'] as int,
  );
}

typedef DatabaseAction = Future<Map<String, dynamic>> Function(
  Map<String, Object>,
);

class JobsMobileDBDemo extends StatefulWidget {
  const JobsMobileDBDemo({
    super.key,
    this.run = runDatabase,
  });

  final DatabaseAction run;

  @override
  State<JobsMobileDBDemo> createState() => _DatabasePage();
}

class _DatabasePage extends State<JobsMobileDBDemo> {
  var _account = 'A';
  var _busy = false;
  var _action = 'status';
  String? _failure;
  String? _timing;
  Map<String, dynamic> _snapshot = const {};

  @override
  void initState() {
    super.initState();
    JobsDemoStrings.registerTranslations(databaseStrings);
    _execute('status');
  }

  String _label(String key) => tr(context, 'jmdb.$key');

  Future<void> _execute(
    String action, {
    int page = 0,
    String? account,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
      _timing = null;
      _action = action;
      if (account != null) {
        _account = account;
        _snapshot = const {};
      }
    });
    try {
      final result = await widget.run({
        'account': _account,
        'action': action,
        'page': page,
      });
      if (!mounted) return;
      if (result['ok'] != true || result['verified'] != true) {
        _failure = result['error']?.toString() ?? 'verification';
        return;
      }
      if (action != 'bench') _snapshot = result;
      _timing = '${(result['elapsedMs'] as num).toStringAsFixed(2)} ms';
    } catch (error) {
      if (mounted) _failure = error.toString();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${_label('account')} $_account'),
        content: Text(_label('confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(tr(dialog, '取消')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(_label('reset')),
          ),
        ],
      ),
    );
    if (mounted && accepted == true) await _execute('reset');
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final rows = _snapshot['rows'] as List? ?? const [];
    final count = _snapshot['count'] as int? ?? 0;
    final page = _snapshot['page'] as int? ?? 0;
    final pending = _snapshot['pending'] == 1;
    final ready = !_busy && _snapshot.isNotEmpty;
    final gap = scale.height(12);
    final failure = _failure;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsMobileDB'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: scale.width(16),
            vertical: gap,
          ),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(_label('demo'), style: theme.textTheme.titleMedium),
                SegmentedButton<String>(
                  segments: [
                    for (final account in ['A', 'B'])
                      ButtonSegment(
                        value: account,
                        label: Text('${_label('account')} $account'),
                      ),
                  ],
                  selected: {_account},
                  onSelectionChanged: _busy
                      ? null
                      : (selection) =>
                            _execute('status', account: selection.single),
                ),
              ],
            ),
            SizedBox(height: gap),
            if (_snapshot.isNotEmpty) ...[
              Text(
                "JobsMobileDB ${_snapshot['version']} · SQLite ${_snapshot['engine']}",
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: gap),
                child: Wrap(
                  spacing: scale.width(16),
                  children: [
                    for (final field in ['count', 'pending', 'sent'])
                      Text(
                        '${_label(field)} ${_snapshot[field]}',
                        style: theme.textTheme.titleMedium,
                      ),
                  ],
                ),
              ),
            ],
            Wrap(
              spacing: scale.width(8),
              runSpacing: scale.height(4),
              children: [
                for (final key in [
                  'seed',
                  'send',
                  'reopen',
                  'ack',
                  'rollback',
                  'bench',
                  'reset',
                ])
                  FilledButton.tonal(
                    key: ValueKey('jmdb.$key'),
                    onPressed:
                        !ready ||
                            (key == 'send' && count != 1000) ||
                            (key == 'ack' && !pending && _snapshot['sent'] != 1)
                        ? null
                        : key == 'reset'
                        ? _reset
                        : () => _execute(key),
                    child: Text(_label(key)),
                  ),
              ],
            ),
            SizedBox(height: gap),
            if (_busy)
              const LinearProgressIndicator()
            else if (failure != null) ...[
              SelectableText(
                failure,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              TextButton(
                onPressed: () => _execute('status'),
                child: Text(_label('retry')),
              ),
            ] else if (_timing != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  '${_label(_action == 'status' ? 'page' : _action)} · ${_label('verified')} · $_timing',
                ),
              ),
            if (count > 0)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: ready && page > 0
                        ? () => _execute('page', page: page - 1)
                        : null,
                    child: Text(_label('prev')),
                  ),
                  Text('${page + 1} / ${(count + 49) ~/ 50}'),
                  TextButton(
                    onPressed: ready && (page + 1) * 50 < count
                        ? () => _execute('page', page: page + 1)
                        : null,
                    child: Text(_label('next')),
                  ),
                ],
              ),
            for (final row in rows)
              ListTile(
                title: Text(row['body'] as String),
                subtitle: Text(_label(row['state'] as String)),
              ),
          ],
        ),
      ),
    );
  }
}
