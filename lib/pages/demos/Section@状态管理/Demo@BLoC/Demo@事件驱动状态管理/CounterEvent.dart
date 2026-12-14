// ignore: depend_on_referenced_packages
import 'package:equatable/equatable.dart';

// 作用：定义「事件驱动状态管理」中交给状态控制器处理的事件。

abstract class CounterEvent extends Equatable {
  const CounterEvent();
  @override
  List<Object> get props => [];
}

class IncrementCounter extends CounterEvent {}
