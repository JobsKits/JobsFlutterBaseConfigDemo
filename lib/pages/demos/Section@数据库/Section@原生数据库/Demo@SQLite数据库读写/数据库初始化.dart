import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

// 作用：打开示例 SQLite 数据库、创建所需表并释放连接。

const sqliteDemoTable = 'items';

/// 打开既有演示数据库。调用方负责关闭自己的连接。
Future<Database> openSqliteDemoDatabase() async {
  // 通过 sqflite 的平台插件读写，主入口与独立 Demo 共用同一个工厂。
  final factory = databaseFactorySqflitePlugin;
  final directory = await factory.getDatabasesPath();
  return factory.openDatabase(
    join(directory, 'demo.db'), // 沿用平台数据库目录及原文件名，保留已有数据。
    options: OpenDatabaseOptions(
      version: 1, // 沿用原表结构版本。
      singleInstance: false, // 启动准备与页面各自持有一个连接。
      onCreate: (database, version) async {
        // 首次创建数据库时建立演示表，已有数据库沿用它的数据。
        await database.execute(
          'CREATE TABLE $sqliteDemoTable(id INTEGER PRIMARY KEY, name TEXT)',
        );
      },
    ),
  );
}

/// 启动时只准备数据库结构，连接在初始化结束后立即关闭。
Future<void> initializeSqliteDemoDatabase() async {
  final database = await openSqliteDemoDatabase();
  await database.close();
}
