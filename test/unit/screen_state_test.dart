import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/shared/screen_state/screen_state.dart';

void main() {
  ScreenState<String> map(
    GenericCubitState<String?> s, {
    bool success = false,
  }) => ScreenState.fromCubit<String>(
    s,
    isEmpty: (v) => v.isEmpty,
    success: success,
  );

  test('initial and loading → skeleton; loading keeps previous data', () {
    expect(
      map(const GenericInitialState<String?>(null)),
      isA<ScreenLoading<String>>(),
    );
    final loading = map(
      const GenericLoadingState<String?>(data: 'old', changed: true),
    );
    expect((loading as ScreenLoading<String>).previous, 'old');
  });

  test('updated → data, empty or success', () {
    expect(
      map(const GenericUpdatedState<String?>('x', true)),
      isA<ScreenData<String>>(),
    );
    expect(
      map(const GenericUpdatedState<String?>('', true)),
      isA<ScreenEmpty<String>>(),
    );
    expect(
      map(const GenericUpdatedState<String?>(null, true)),
      isA<ScreenEmpty<String>>(),
    );
    expect(
      map(const GenericUpdatedState<String?>('x', true), success: true),
      isA<ScreenSuccess<String>>(),
    );
  });

  test('errors map by kind: 403 → denied, offline → offline, else code', () {
    GenericErrorState<String?> err(Failure f) => GenericErrorState<String?>(
      data: 'cached',
      responseError: f,
      changed: true,
    );
    expect(map(err(const Failure.forbidden())), isA<ScreenDenied<String>>());
    final offline = map(err(const Failure.offline()));
    expect((offline as ScreenOffline<String>).cached, 'cached');
    final e = map(err(const Failure('PROVIDER_UNAVAILABLE')));
    expect((e as ScreenError<String>).code, 'PROVIDER_UNAVAILABLE');
  });

  group('GenericCubit.load (guide async shape)', () {
    test('success emits loading then updated', () async {
      final c = GenericCubit<int?>(null);
      final states = <GenericCubitState<int?>>[];
      final sub = c.stream.listen(states.add);
      expect(await c.load(() async => 7), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType.toString()), [
        'GenericLoadingState<int?>',
        'GenericUpdatedState<int?>',
      ]);
      expect(c.state.data, 7);
      await sub.cancel();
      await c.close();
    });

    test('Failure → error state with that failure', () async {
      final c = GenericCubit<int?>(null);
      expect(
        await c.load(() async => throw const Failure('X', code: 422)),
        isFalse,
      );
      expect(c.state, isA<GenericErrorState<int?>>());
      expect(c.state.responseError?.errorMessage, 'X');
      await c.close();
    });

    test('unexpected error → SERVER_ERROR (never leaks raw text)', () async {
      final c = GenericCubit<int?>(null);
      await c.load(() async => throw StateError('boom'));
      expect(c.state.responseError?.errorMessage, 'SERVER_ERROR');
      await c.close();
    });

    test('does nothing after close()', () async {
      final c = GenericCubit<int?>(null);
      await c.close();
      expect(await c.load(() async => 1), isTrue);
      expect(c.state.data, isNull);
    });
  });
}
