import 'src/bridge_native.dart'
    if (dart.library.js_interop) 'src/bridge_web.dart'
    as bridge;

// 作用：限定样例账号、操作和页码。文件路径由各端桥接决定，调用方不能覆盖。
enum SampleAccount { a, b }

enum SampleAction {
  status,
  seed,
  send,
  reopen,
  ack,
  rollback,
  page,
  bench,
  reset,
}

final class JobsMobileDB {
  const JobsMobileDB({
    this.account = SampleAccount.a,
  });

  final SampleAccount account;

  Future<Map<String, dynamic>> run(
    SampleAction action, {
    int page = 0,
  }) async {
    RangeError.checkValueInInterval(page, 0, 199, 'page');
    final snapshot = await bridge.runDatabase({
      'account': account.name.toUpperCase(),
      'action': action.name,
      'page': page,
    });
    if (snapshot['ok'] != true || snapshot['verified'] != true) {
      throw StateError(snapshot['error']?.toString() ?? 'verification');
    }
    return snapshot;
  }
}
