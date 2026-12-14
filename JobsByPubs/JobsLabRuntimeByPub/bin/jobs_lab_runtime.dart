import 'dart:convert';
import 'dart:io';

// 作用：从命令行读取和查看实验目录。

Future<void> main()async{final file=File.fromUri(Platform.script.resolve('../assets/catalog.json'));final data=jsonDecode(await file.readAsString()) as Map<String,dynamic>;stdout.writeln(const JsonEncoder.withIndent('  ').convert(data));}
