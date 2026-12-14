import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:sqflite/sqflite.dart';
import '数据库初始化.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用 SQLite 新增、读取或删除示例数据，观察数据库结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@数据库/Section@原生数据库/Demo@SQLite数据库读写/FMDB_Demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  title: 'SQLite数据库读写',
);

const demoDescription = '用 SQLite 新增、读取或删除示例数据，观察数据库结果。';

// dependencies:
//   flutter:
//     sdk: flutter
//   sqflite:
//   path:

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    SqliteDemo(),
    title: 'SQLite Demo',
  ),
);

class SqliteDemo extends StatefulWidget {
  const SqliteDemo({super.key});

  @override
  State<SqliteDemo> createState() => _SqliteDemoState();
}

class _SqliteDemoState extends State<SqliteDemo> {
  Database? _database;
  List<Map<String, dynamic>> _records = [];
  Future<void>? _operation;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _initDatabase() async {
    final database = await openSqliteDemoDatabase();
    if (!mounted) {
      await database.close();
      return;
    }
    _database = database;
    await _refreshRecords(database);
  }

  Future<void> _refreshRecords(Database database) async {
    final records = await database.query(sqliteDemoTable);
    if (mounted) _records = records;
  }

  void _reload() {
    final database = _database;
    _run(database == null ? _initDatabase : () => _refreshRecords(database));
  }

  void _mutate(Future<Object?> Function(Database database) change) {
    final database = _database;
    if (database == null) return;
    _run(() async {
      await change(database);
      if (mounted) await _refreshRecords(database);
    });
  }

  void _run(Future<void> Function() action) {
    if (_operation != null) return;
    setState(() {
      _failure = null;
      _operation = _perform(action);
    });
  }

  Future<void> _perform(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (error) {
      if (mounted) _failure = error;
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _closeAfterOperation(Database database) async {
    try {
      // 让正在执行的读写完成，再关闭页面自己的连接。
      await _operation;
      await database.close();
    } on Exception catch (error) {
      debugPrint('关闭 SQLite 演示连接失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final busy = _operation != null;
    final editable = _database != null && !busy;
    return Padding(
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: editable
                ? () => _mutate(
                    (database) => database.insert(
                      sqliteDemoTable,
                      {
                        'name': 'New Item',
                      },
                    ),
                  )
                : null,
            child: const LegacyText('Add Item'),
          ),
          if (busy) const LinearProgressIndicator(),
          if (_failure case final failure? when _records.isNotEmpty) ...[
            Text(
              '${tr(context, '失败')} · $failure',
              style: AppTextStyles.colored(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            TextButton(
              onPressed: busy ? null : _reload,
              child: Text(tr(context, '重新加载')),
            ),
          ],
          Expanded(
            child: _records.isEmpty
                ? busy
                      ? const SizedBox.shrink()
                      : JobsEmptyState(
                          title: _failure == null ? '暂无数据' : '失败',
                          message: _failure?.toString(),
                          onReload: _reload,
                        )
                : ListView.builder(
                    itemCount: _records.length,
                    itemBuilder: (context, index) {
                      final record = _records[index];
                      return ListTile(
                        title: LegacyText(record['name']?.toString() ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: editable
                                  ? () => _mutate(
                                      (database) => database.update(
                                        sqliteDemoTable,
                                        {
                                          'name': 'Updated Item',
                                        },
                                        where: 'id = ?',
                                        whereArgs: [record['id']],
                                      ),
                                    )
                                  : null,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: editable
                                  ? () => _mutate(
                                      (database) => database.delete(
                                        sqliteDemoTable,
                                        where: 'id = ?',
                                        whereArgs: [record['id']],
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (_database case final database?) {
      unawaited(_closeAfterOperation(database));
    }
    super.dispose();
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  action: legacyOriginalMain,
  title: 'FMDB_Demo',
);
