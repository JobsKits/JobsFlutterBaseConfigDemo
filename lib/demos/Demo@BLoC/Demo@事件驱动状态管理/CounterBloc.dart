// counter_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:jobs_flutter_base_config/demos/Demo@BLoC/Demo@事件驱动状态管理/CounterEvent.dart';
import 'package:jobs_flutter_base_config/demos/Demo@BLoC/Demo@事件驱动状态管理/CounterState.dart';

class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc() : super(const CounterState(counter: 0)) {
    on<IncrementCounter>((event, emit) {
      emit(CounterState(counter: state.counter + 1));
    });
  }
}
