// dart format off
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'package:ffi/ffi.dart';
import 'package:path_provider/path_provider.dart';
// dart format on

// 作用：目录由宿主确定。阻塞式数据库工作和缓冲区释放都留在后台 isolate。
typedef _Run = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _Release = Void Function(Pointer<Utf8>);

Future<Map<String, dynamic>> runDatabase(Map<String, Object> request) async {
  if (!Platform.isAndroid && !Platform.isIOS) {
    throw UnsupportedError(Platform.operatingSystem);
  }
  final dir = await getApplicationSupportDirectory();
  final json = jsonEncode({
    ...request,
    'dir': dir.path,
  });
  return Isolate.run(() {
    final library = Platform.isIOS
        ? DynamicLibrary.process()
        : DynamicLibrary.open('libjmdb_demo.so');
    return callDatabase(library, json);
  });
}

Map<String, dynamic> callDatabase(DynamicLibrary library, String json) {
  final run = library.lookupFunction<_Run, _Run>('jmdb_demo_run');
  final release = library
      .lookupFunction<_Release, void Function(Pointer<Utf8>)>(
        'jmdb_demo_release',
      );
  final input = json.toNativeUtf8();
  try {
    final result = run(input);
    if (result == nullptr) {
      throw StateError('allocation');
    }
    try {
      return jsonDecode(result.toDartString()) as Map<String, dynamic>;
    } finally {
      release(result);
    }
  } finally {
    malloc.free(input);
  }
}
