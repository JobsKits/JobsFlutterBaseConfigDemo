// 独立运行：flutter run -t "lib/demos/Demo@原生数据库/原生数据库.dart"
// iOS 使用 Runner 的 Core Data。鸿蒙使用 ArkTS 宿主的 relationalStore。

import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

enum NativeDatabaseEngine {
  coreData('Core Data 用户数据库', 'iOS · Swift · Core Data'),
  harmonyRdb('鸿蒙关系型数据库', 'HarmonyOS · ArkTS · relationalStore');

  const NativeDatabaseEngine(this.title, this.technology);
  final String title;
  final String technology;
}

void main() => runApp(
  const JobsDemoApp(
    title: 'Core Data',
    home: NativeDatabaseDemo(engine: NativeDatabaseEngine.coreData),
  ),
);

class NativeDatabaseDemo extends StatefulWidget {
  const NativeDatabaseDemo({super.key, required this.engine});

  static const channel = MethodChannel('com.jobs.demo/native_database');
  final NativeDatabaseEngine engine;

  @override
  State<NativeDatabaseDemo> createState() => _NativeDatabaseDemoState();
}

typedef _Record = ({String id, String name, int age});

class _NativeDatabaseDemoState extends State<NativeDatabaseDemo> {
  List<_Record> _rows = const [];
  Object? _failure;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run([String? action, Map<String, Object>? arguments]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      if (action != null) {
        await NativeDatabaseDemo.channel.invokeMethod<void>(action, arguments);
      }
      final result = await NativeDatabaseDemo.channel
          .invokeListMethod<Map<Object?, Object?>>('list');
      _rows = [
        for (final record in result ?? const [])
          (
            id: record['id'] as String,
            name: record['name'] as String,
            age: record['age'] as int,
          ),
      ];
    } on Object catch (error) {
      _failure = error;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([_Record? record]) async {
    final result = await showDialog<({String name, int age})>(
      context: context,
      builder: (_) => _RecordEditor(record: record),
    );
    if (result == null || !mounted) return;
    await _run(record == null ? 'add' : 'update', {
      if (record != null) 'id': record.id,
      'name': result.name,
      'age': result.age,
    });
  }

  Future<void> _remove([_Record? record]) async {
    final title = record == null ? '清空数据库' : '删除用户';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(tr(dialog, title)),
        content: record == null ? null : Text(record.name),
        actions: [
          TextButton(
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
    if (record == null) {
      await _run('clear');
    } else {
      await _run('delete', {'id': record.id});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scale = JobsDemoScale.of(context);
    final inset = EdgeInsets.symmetric(horizontal: scale.width(20));
    final failure = _failure;
    final available = !_busy && failure == null;
    return Scaffold(
      appBar: JobsDemoAppBar(title: Text(tr(context, widget.engine.title))),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: inset.add(EdgeInsets.only(top: scale.height(12))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr(context, '点按记录编辑，保存后重新打开仍可读取。'),
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  SizedBox(height: scale.height(8)),
                  SelectableText(
                    widget.engine.technology,
                    style: TextStyle(color: colors.onSurface),
                  ),
                  if (failure != null)
                    SelectableText(
                      failure.toString(),
                      style: TextStyle(color: colors.error),
                    ),
                ],
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            Expanded(
              child: _rows.isEmpty
                  ? JobsEmptyState(
                      title: failure == null ? '暂无数据' : '数据库操作失败',
                      onReload: _run,
                    )
                  : RefreshIndicator(
                      onRefresh: _run,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _rows.length,
                        itemBuilder: (context, index) {
                          final record = _rows[index];
                          return ListTile(
                            title: Text(record.name),
                            subtitle: Text('${record.age}'),
                            onTap: available ? () => _edit(record) : null,
                            trailing: IconButton(
                              tooltip: tr(context, '删除用户'),
                              onPressed: available
                                  ? () => _remove(record)
                                  : null,
                              icon: const Icon(Icons.delete_outline),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            Padding(
              padding: inset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: available ? _edit : null,
                    child: Text(tr(context, '添加用户')),
                  ),
                  OutlinedButton(
                    onPressed: _busy ? null : _run,
                    child: Text(tr(context, '重新加载')),
                  ),
                  OutlinedButton(
                    onPressed: available && _rows.isNotEmpty ? _remove : null,
                    child: Text(tr(context, '清空数据库')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordEditor extends StatefulWidget {
  const _RecordEditor({this.record});
  final _Record? record;

  @override
  State<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<_RecordEditor> {
  late final _name = TextEditingController(text: widget.record?.name);
  late final _age = TextEditingController(text: '${widget.record?.age ?? 18}');

  ({String name, int age})? get _input {
    final age = int.tryParse(_age.text.trim());
    final name = _name.text.trim();
    if (name.isEmpty || age == null || age < 0 || age > 150) return null;
    return (name: name, age: age);
  }

  void _submit() {
    final input = _input;
    if (input != null) Navigator.pop(context, input);
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr(context, widget.record == null ? '添加用户' : '编辑用户')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: tr(context, '姓名')),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _age,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: tr(context, '年龄')),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, '取消')),
        ),
        TextButton(
          onPressed: _input != null ? _submit : null,
          child: Text(tr(context, '保存')),
        ),
      ],
    );
  }
}
