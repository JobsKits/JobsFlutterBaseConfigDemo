import 'package:equatable/equatable.dart';

// 作用：定义「事件驱动状态管理」页面可展示的状态及其数据。
// counter_state.dart

class CounterState extends Equatable {
  final int counter;
  const CounterState({required this.counter});
  @override
  List<Object> get props => [counter];
}
