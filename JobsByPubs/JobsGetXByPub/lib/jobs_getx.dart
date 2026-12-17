// dart format off
import 'dart:async';
import 'package:get/get.dart';
// dart format on

// 作用：为 GetX 增加异步懒加载，初始化成功后仍由 GetX 管理真实实例。

extension JobsGetXAsync on GetInterface {
  /// 只登记工厂。同一类型和标签已有注册时沿用第一次声明。
  /// [fenix] 保留工厂，实例被 Get.delete 删除后需再次 await findAsync。
  void lazyPutAsync<T extends Object>(
    Future<T> Function() builder, {
    String? tag,
    bool permanent = false,
    bool fenix = false,
  }) {
    if (isAsyncRegistered<T>(tag: tag)) return;
    // 工厂也放在 GetX 容器里，Get.reset 时一起清空。不要提前占用 T。
    put<_AsyncFactory<T>>(
      _AsyncFactory(
        builder,
        permanent: permanent,
        fenix: fenix,
      ),
      tag: tag,
      permanent: permanent || fenix,
    );
  }

  /// 包括尚未运行的工厂、正在初始化的任务和已注册的实例。
  bool isAsyncRegistered<T extends Object>({String? tag}) =>
      isRegistered<T>(tag: tag) || isRegistered<_AsyncFactory<T>>(tag: tag);

  /// 并发调用共享同一个 Future。成功后可直接 `Get.find<T>()`。
  Future<T> findAsync<T extends Object>({String? tag}) {
    if (isRegistered<T>(tag: tag)) {
      return Future.sync(() => find<T>(tag: tag));
    }
    final factory = _factory<T>(tag);
    if (factory == null) {
      return Future.error(StateError('未注册 $T（tag=$tag）'));
    }
    return factory.resolve(tag);
  }

  /// 连同工厂一起注销。已发出的 I/O 仍可完成，但旧结果不能重新注册。
  Future<bool> deleteAsync<T extends Object>({
    String? tag,
    bool force = false,
  }) async {
    final factory = _factory<T>(tag);
    if (!force && factory?.permanent == true) return false;
    final hasInstance = isRegistered<T>(tag: tag);
    // 同步删除两个键，避免在 await 间隙误删同名的新注册。
    if (hasInstance && !GetInstance().delete<T>(tag: tag, force: force)) {
      return false;
    }
    if (factory != null && identical(factory, _factory<T>(tag))) {
      GetInstance().delete<_AsyncFactory<T>>(tag: tag, force: true);
    }
    return hasInstance || factory != null;
  }

  _AsyncFactory<T>? _factory<T extends Object>(String? tag) =>
      isRegistered<_AsyncFactory<T>>(tag: tag)
      ? find<_AsyncFactory<T>>(tag: tag)
      : null;
}

class _AsyncFactory<T extends Object> {
  _AsyncFactory(
    this.builder, {
    required this.permanent,
    required this.fenix,
  });

  final Future<T> Function() builder;
  final bool permanent;
  final bool fenix;
  Future<T>? _pending;

  Future<T> resolve(String? tag) {
    final pending = _pending;
    if (pending != null) return pending;
    // 先发布 Future，再调用工厂。工厂同步触发的其他调用也能复用本次任务。
    final task = Completer<T>();
    _pending = task.future;
    task.complete(_create(tag).whenComplete(() => _pending = null));
    return task.future;
  }

  Future<T> _create(String? tag) async {
    final value = await builder();
    // await 期间可能已退出、重置或重新注册同一个 tag。
    if (!identical(this, Get._factory<T>(tag))) {
      // 同一个对象可能已被新宿主接管，不能关闭已经启动的控制器。
      if (value is GetLifeCycleBase && !value.initialized) value.onDelete();
      throw StateError('$T（tag=$tag）的异步注册已失效');
    }

    final T instance;
    if (Get.isRegistered<T>(tag: tag)) {
      instance = Get.find<T>(tag: tag);
      if (!identical(instance, value) && value is GetLifeCycleBase) {
        value.onDelete();
      }
    } else {
      try {
        instance = Get.put<T>(value, tag: tag, permanent: permanent);
      } catch (_) {
        // Get.put 先登记再调用 onInit。回调抛错时移除未启动成功的实例。
        GetInstance().delete<T>(tag: tag, force: true);
        rethrow;
      }
    }
    if (!fenix && identical(this, Get._factory<T>(tag))) {
      GetInstance().delete<_AsyncFactory<T>>(tag: tag, force: true);
    }
    return instance;
  }
}
