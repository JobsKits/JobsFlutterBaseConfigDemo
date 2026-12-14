import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart'
    show Bloc, BlocBuilder, BlocProvider, Cubit;
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:get/get.dart' as getx;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用同一个本地计数任务对照 setState、ValueNotifier、StreamBuilder、GetX、Provider、Riverpod、BLoC 和 Cubit。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@状态管理/state_management_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    home: StateManagementPage(),
    title: stateManagementTitle,
  ),
);

const stateManagementTitle = '状态管理';
const stateManagementDescription =
    '用同一个本地计数任务对照 setState、ValueNotifier、StreamBuilder、GetX、'
    'Provider、Riverpod、BLoC 和 Cubit。分别加一或归零，观察状态写入、订阅与界面更新；离开示例后，各组状态随页面释放。';

class StateManagementPage extends StatelessWidget {
  const StateManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    registerStateManagementStrings();
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(tr(context, stateManagementTitle)),
        description: stateManagementDescription,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(scale.width(16)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SetStateExample(),
              _ValueNotifierExample(),
              _StreamExample(),
              _GetXExample(),
              _ProviderExample(),
              _RiverpodExample(),
              _BlocExample(),
              _CubitExample(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetStateExample extends StatefulWidget {
  const _SetStateExample();

  @override
  State<_SetStateExample> createState() => _SetStateExampleState();
}

class _SetStateExampleState extends State<_SetStateExample> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => _CounterPanel(
    name: 'setState',
    flow: 'State.setState → build',
    count: _count,
    onIncrement: () => setState(() => _count++),
    onReset: () => setState(() => _count = 0),
  );
}

class _ValueNotifierExample extends StatefulWidget {
  const _ValueNotifierExample();

  @override
  State<_ValueNotifierExample> createState() => _ValueNotifierExampleState();
}

class _ValueNotifierExampleState extends State<_ValueNotifierExample> {
  final _count = ValueNotifier<int>(0);

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: _count,
    builder:
        (
          _,
          count,
          _,
        ) => _CounterPanel(
          name: 'ValueNotifier',
          flow: 'ValueNotifier.value → ValueListenableBuilder',
          count: count,
          onIncrement: () => _count.value++,
          onReset: () => _count.value = 0,
        ),
  );
}

class _StreamExample extends StatefulWidget {
  const _StreamExample();

  @override
  State<_StreamExample> createState() => _StreamExampleState();
}

class _StreamExampleState extends State<_StreamExample> {
  final _controller = StreamController<int>();
  int _count = 0;

  void _update(int count) {
    // 连续点击时以最新提交值计算，避免读取尚未送达界面的快照。
    _count = count;
    _controller.add(count);
  }

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: _controller.stream,
    initialData: _count,
    builder: (_, snapshot) => _CounterPanel(
      name: 'StreamBuilder',
      flow: 'StreamController.add → StreamBuilder',
      count: snapshot.requireData,
      onIncrement: () => _update(_count + 1),
      onReset: () => _update(0),
    ),
  );
}

class _GetXExample extends StatefulWidget {
  const _GetXExample();

  @override
  State<_GetXExample> createState() => _GetXExampleState();
}

class _GetXExampleState extends State<_GetXExample> {
  // 响应变量归当前页面所有，直接用 Obx 观察即可。
  final _count = getx.RxInt(0);

  @override
  void dispose() {
    _count.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => getx.Obx(
    () => _CounterPanel(
      name: 'GetX',
      flow: 'RxInt.value → Obx',
      count: _count.value,
      onIncrement: () => _count.value++,
      onReset: () => _count.value = 0,
    ),
  );
}

class _ProviderCounter extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }

  void reset() {
    _count = 0;
    notifyListeners();
  }
}

class _ProviderExample extends StatelessWidget {
  const _ProviderExample();

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => _ProviderCounter(),
    child: Consumer<_ProviderCounter>(
      builder:
          (
            _,
            model,
            _,
          ) => _CounterPanel(
            name: 'Provider',
            flow: 'ChangeNotifier.notifyListeners → Consumer',
            count: model.count,
            onIncrement: model.increment,
            onReset: model.reset,
          ),
    ),
  );
}

class _RiverpodCounter extends riverpod.Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;

  void reset() => state = 0;
}

final _riverpodCounter = riverpod.NotifierProvider<_RiverpodCounter, int>(
  _RiverpodCounter.new,
);

class _RiverpodExample extends StatelessWidget {
  const _RiverpodExample();

  @override
  Widget build(BuildContext context) => riverpod.ProviderScope(
    // 让每次打开的页面持有自己的计数，即使外层也有 ProviderScope。
    overrides: [_riverpodCounter.overrideWith(_RiverpodCounter.new)],
    child: riverpod.Consumer(
      builder:
          (
            _,
            ref,
            _,
          ) => _CounterPanel(
            name: 'Riverpod',
            flow: 'Notifier.state → ref.watch',
            count: ref.watch(_riverpodCounter),
            onIncrement: () => ref.read(_riverpodCounter.notifier).increment(),
            onReset: () => ref.read(_riverpodCounter.notifier).reset(),
          ),
    ),
  );
}

enum _CounterEvent { increment, reset }

class _CounterBloc extends Bloc<_CounterEvent, int> {
  _CounterBloc() : super(0) {
    on<_CounterEvent>((event, emit) {
      switch (event) {
        case _CounterEvent.increment:
          emit(state + 1);
        case _CounterEvent.reset:
          emit(0);
      }
    });
  }
}

class _BlocExample extends StatelessWidget {
  const _BlocExample();

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _CounterBloc(),
    // BlocBuilder 将当前 BLoC 状态交给 builder，状态变化时更新这个区域。
    child: BlocBuilder<_CounterBloc, int>(
      builder: (context, count) {
        final bloc = context.read<_CounterBloc>();
        return _CounterPanel(
          name: 'BLoC',
          flow: 'Bloc.add → on<Event> → emit → BlocBuilder',
          count: count,
          onIncrement: () => bloc.add(_CounterEvent.increment),
          onReset: () => bloc.add(_CounterEvent.reset),
        );
      },
    ),
  );
}

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void increment() => emit(state + 1);

  void reset() => emit(0);
}

class _CubitExample extends StatelessWidget {
  const _CubitExample();

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _CounterCubit(),
    child: BlocBuilder<_CounterCubit, int>(
      builder: (context, count) {
        final cubit = context.read<_CounterCubit>();
        return _CounterPanel(
          name: 'Cubit',
          flow: 'Cubit.increment → emit → BlocBuilder',
          count: count,
          onIncrement: cubit.increment,
          onReset: cubit.reset,
        );
      },
    ),
  );
}

class _CounterPanel extends StatelessWidget {
  const _CounterPanel({
    required this.name,
    required this.flow,
    required this.count,
    required this.onIncrement,
    required this.onReset,
  });

  final String name;
  final String flow;
  final int count;
  final VoidCallback onIncrement;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final buttonSize = Size(
      scale.width(64),
      scale.height(44),
    );
    return Card(
      key: ValueKey('state-counter-$name'),
      color: colors.surfaceContainerLow,
      margin: EdgeInsets.only(
        bottom: scale.height(12),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(scale.radius(12)),
      ),
      child: Padding(
        padding: EdgeInsets.all(scale.width(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: AppTextStyles.text(
                fontSize: scale.font(18),
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            SizedBox(
              height: scale.height(4),
            ),
            Text(
              flow,
              style: AppTextStyles.text(
                fontSize: scale.font(13),
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(
              height: scale.height(10),
            ),
            Wrap(
              spacing: scale.width(12),
              runSpacing: scale.height(6),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$count',
                  key: const ValueKey('count'),
                  style: AppTextStyles.text(
                    fontSize: scale.font(28),
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                FilledButton(
                  key: const ValueKey('increment'),
                  onPressed: onIncrement,
                  style: FilledButton.styleFrom(
                    minimumSize: buttonSize,
                    textStyle: AppTextStyles.sized(
                      fontSize: scale.font(14),
                    ),
                  ),
                  child: Text(tr(context, '计数加一')),
                ),
                OutlinedButton(
                  key: const ValueKey('reset'),
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    minimumSize: buttonSize,
                    textStyle: AppTextStyles.sized(
                      fontSize: scale.font(14),
                    ),
                  ),
                  child: Text(tr(context, '计数归零')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void registerStateManagementStrings() =>
    JobsDemoStrings.registerTranslations(_stateManagementTranslations);

const _stateManagementTranslations = <String, List<String>>{
  stateManagementTitle: [
    stateManagementTitle,
    '狀態管理',
    'གནས་སྟངས་དོ་དམ།',
    'State management',
    '状態管理',
    'Gestion de l’état',
    'Gestión del estado',
    'Zustandsverwaltung',
    'Управление состоянием',
    '상태 관리',
  ],
  stateManagementDescription: [
    stateManagementDescription,
    '用同一個本機計數任務比較 setState、ValueNotifier、StreamBuilder、GetX、Provider、'
        'Riverpod、BLoC 和 Cubit。分別加一或歸零，觀察狀態寫入、訂閱和介面更新。離開範例後，各組狀態隨頁面釋放。',
    'ས་གནས་ཀྱི་གྲངས་བགྲང་ལས་ཀ་གཅིག་གིས་ setState, ValueNotifier, StreamBuilder, GetX, '
        'Provider, Riverpod, BLoC དང་ Cubit བསྡུར་ཆོག ། གྲངས་ཀ་གཅིག་སྣོན་པའམ་ཀླད་ཀོར་དུ་བཞག་ནས་གནས་སྟངས་འགྱུར་བ་ལ་ལྟོས།',
    'Compare setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, '
        'BLoC, and Cubit using the same local counter. Increment or reset each counter to see '
        'how updates reach the UI. The page releases its counters when you leave.',
    '同じローカルカウンターで setState、ValueNotifier、StreamBuilder、GetX、Provider、'
        'Riverpod、BLoC、Cubit を比較します。各カウンターを増加またはリセットして、状態の変更が画面に反映される流れを確認できます。ページを離れると状態は破棄されます。',
    'Comparez setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, BLoC et Cubit '
        'avec le même compteur local. Incrémentez ou réinitialisez chaque compteur pour voir '
        'comment les changements atteignent l’interface. Quitter la page libère les états.',
    'Compara setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, BLoC y Cubit '
        'con el mismo contador local. Incrementa o reinicia cada contador para ver cómo '
        'llegan los cambios a la interfaz. Al salir de la página se libera el estado.',
    'Vergleiche setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, BLoC und Cubit '
        'mit demselben lokalen Zähler. Erhöhe jeden Zähler oder setze ihn zurück, um die '
        'Aktualisierung der Oberfläche zu sehen. Beim Verlassen der Seite wird der Zustand verworfen.',
    'Сравните setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, BLoC и Cubit '
        'на одном локальном счётчике. Увеличивайте или сбрасывайте счётчики, чтобы увидеть '
        'обновления интерфейса. При выходе со страницы их состояние освобождается.',
    '같은 로컬 카운터로 setState, ValueNotifier, StreamBuilder, GetX, Provider, Riverpod, BLoC, '
        'Cubit을 비교합니다. 각 카운터를 늘리거나 초기화해 화면 갱신을 확인하세요. 페이지를 나가면 상태가 해제됩니다.',
  ],
  '计数加一': [
    '加一',
    '加一',
    'གཅིག་སྣོན།',
    'Add one',
    '＋1',
    'Ajouter 1',
    'Sumar 1',
    'Eins addieren',
    'Добавить 1',
    '1 추가',
  ],
  '计数归零': [
    '归零',
    '歸零',
    'ཀླད་ཀོར་དུ་བཞག',
    'Reset',
    'リセット',
    'Réinitialiser',
    'Restablecer',
    'Zurücksetzen',
    'Сбросить',
    '초기화',
  ],
};
