// dart format off
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_getx/jobs_getx.dart';
// dart format on

// 作用：验证异步工厂按需创建，完成后由 GetX 管理真实实例的生命周期。

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Get.reset());

  test('只登记工厂，并发首次取用共享初始化，完成后可同步查找', () async {
    final pending = Completer<_Controller>();
    var calls = 0;
    Get.lazyPutAsync<_Controller>(() {
      calls++;
      return pending.future;
    });
    Get.lazyPutAsync<_Controller>(() async => _Controller());

    expect(calls, 0);
    expect(Get.isAsyncRegistered<_Controller>(), isTrue);
    final first = Get.findAsync<_Controller>();
    final second = Get.findAsync<_Controller>();
    expect(Get.isRegistered<_Controller>(), isFalse);

    final controller = _Controller();
    pending.complete(controller);
    expect(await first, same(controller));
    expect(await second, same(controller));
    expect(Get.find<_Controller>(), same(controller));
    expect(await Get.findAsync<_Controller>(), same(controller));
    expect(calls, 1);
    expect(controller.starts, 1);

    await Get.delete<_Controller>();
    expect(controller.closes, 1);
    expect(Get.isRegistered<_Controller>(), isFalse);
    expect(Get.isAsyncRegistered<_Controller>(), isFalse);
  });

  test('初始化失败后保留工厂，下一次取用能重试', () async {
    final error = StateError('未就绪');
    var calls = 0;
    Get.lazyPutAsync<int>(() async {
      if (++calls == 1) throw error;
      return 42;
    });
    await expectLater(Get.findAsync<int>(), throwsA(same(error)));
    expect(Get.isRegistered<int>(), isFalse);
    expect(await Get.findAsync<int>(), 42);
    expect(calls, 2);
  });

  test('工厂同步通知另一个调用者时也只执行一次', () async {
    late Future<int> nested;
    var calls = 0;
    Get.lazyPutAsync<int>(() async {
      if (++calls == 1) nested = Get.findAsync<int>();
      return calls;
    });
    final first = Get.findAsync<int>();
    expect(nested, same(first));
    expect(await first, 1);
    expect(calls, 1);
  });

  test('控制器 onInit 失败不留下半初始化对象', () async {
    var attempts = 0;
    Get.lazyPutAsync<_Controller>(
      () async => ++attempts == 1 ? _FailedController() : _Controller(),
    );
    await expectLater(Get.findAsync<_Controller>(), throwsStateError);
    expect(Get.isRegistered<_Controller>(), isFalse);
    expect((await Get.findAsync<_Controller>()).starts, 1);
    expect(attempts, 2);
  });

  test('按标签隔离同类型的同步实例和异步工厂', () async {
    Get.put<String>('同步');
    for (final tag in ['A', 'B']) {
      Get.lazyPutAsync<String>(
        () async => tag,
        tag: tag,
      );
    }
    expect(await Get.findAsync<String>(), '同步');
    expect(await Get.findAsync<String>(tag: 'A'), 'A');
    expect(await Get.findAsync<String>(tag: 'B'), 'B');
    await Get.deleteAsync<String>(tag: 'A');
    expect(Get.isRegistered<String>(tag: 'A'), isFalse);
    expect(Get.find<String>(tag: 'B'), 'B');
    expect(Get.find<String>(), '同步');
  });

  test('fenix 在原生删除后按需重建，reset 清空工厂', () async {
    Get.lazyPutAsync<_Controller>(
      () async => _Controller(),
      fenix: true,
    );
    final first = await Get.findAsync<_Controller>();
    await Get.delete<_Controller>();
    expect(first.closes, 1);
    expect(Get.isAsyncRegistered<_Controller>(), isTrue);
    final second = await Get.findAsync<_Controller>();
    expect(second, isNot(same(first)));
    expect(second.starts, 1);
    expect(Get.find<_Controller>(), same(second));

    Get.reset();
    expect(Get.isAsyncRegistered<_Controller>(), isFalse);
    expect(Get.isRegistered<_Controller>(), isFalse);
  });

  test('permanent 防止误删，强制注销后释放实例', () async {
    Get.lazyPutAsync<_Controller>(
      () async => _Controller(),
      permanent: true,
    );
    final controller = await Get.findAsync<_Controller>();
    expect(await Get.deleteAsync<_Controller>(), isFalse);
    expect(Get.find<_Controller>(), same(controller));
    expect(await Get.deleteAsync<_Controller>(force: true), isTrue);
    expect(controller.closes, 1);
    expect(Get.isAsyncRegistered<_Controller>(), isFalse);
  });

  test('注销尚未完成的工厂，迟到的控制器只释放不启动', () async {
    final pending = Completer<_Controller>();
    Get.lazyPutAsync<_Controller>(
      () => pending.future,
      permanent: true,
    );
    final cancelled = expectLater(
      Get.findAsync<_Controller>(),
      throwsStateError,
    );
    expect(await Get.deleteAsync<_Controller>(), isFalse);
    expect(await Get.deleteAsync<_Controller>(force: true), isTrue);
    final value = _Controller();
    pending.complete(value);
    await cancelled;
    expect(value.starts, 0);
    expect(value.closes, 1);
    expect(Get.isAsyncRegistered<_Controller>(), isFalse);
    await expectLater(Get.findAsync<_Controller>(), throwsStateError);
  });

  test('旧工厂返回了新宿主已经接管的实例时保留其监听', () async {
    final pending = Completer<_Controller>();
    Get.lazyPutAsync<_Controller>(() => pending.future);
    final cancelled = expectLater(
      Get.findAsync<_Controller>(),
      throwsStateError,
    );
    await Get.deleteAsync<_Controller>();
    final current = Get.put(_Controller());
    pending.complete(current);
    await cancelled;
    expect(Get.find<_Controller>(), same(current));
    expect(current.isClosed, isFalse);
    await Get.delete<_Controller>();
    expect(current.closes, 1);
  });

  for (final reset in [false, true]) {
    test('${reset ? 'reset' : 'deleteAsync'} 后旧初始化结果不能覆盖新注册', () async {
      final started = Completer<void>();
      final pending = Completer<String>();
      Get.lazyPutAsync<String>(() {
        started.complete();
        return pending.future;
      });
      final cancelled = expectLater(Get.findAsync<String>(), throwsStateError);
      // 确认旧工厂已经开始执行，再模拟用户退出后重新进入。
      await started.future;
      if (reset) {
        Get.reset();
      } else {
        await Get.deleteAsync<String>();
      }
      expect(Get.isAsyncRegistered<String>(), isFalse);
      Get.lazyPutAsync<String>(() async => '新实例');
      pending.complete('旧实例');
      await cancelled;
      expect(Get.isRegistered<String>(), isFalse);
      expect(await Get.findAsync<String>(), '新实例');
    });
  }
}

class _Controller extends GetxController {
  int starts = 0;
  int closes = 0;

  @override
  void onInit() {
    super.onInit();
    starts++;
  }

  @override
  void onClose() {
    closes++;
    super.onClose();
  }
}

class _FailedController extends _Controller {
  @override
  void onInit() {
    super.onInit();
    throw StateError('启动失败');
  }
}
