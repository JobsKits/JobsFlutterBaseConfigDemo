import 'package:bloc/bloc.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/CounterEvent.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/CounterState.dart';

// 作用：接收计数事件并发出更新后的计数状态。
// counter_bloc.dart

class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc()
    : super(
        const CounterState(
          counter: 0,
        ),
      ) {
    on<IncrementCounter>((event, emit) {
      emit(
        CounterState(
          counter: state.counter + 1,
        ),
      );
    });
  }
}
