import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/connection/connection_cubit.dart';
import 'package:usayd_flutter/core/connection/connection_status.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_recorder_unavailable.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/domain/chat_recorder.dart';

import '../../helpers/test_harness.dart';

final _field = find.byType(TextField);

FixtureChatDataSource get _source =>
    sl<ChatRemoteDataSource>() as FixtureChatDataSource;

Finder _node(String start) => find.byWidgetPredicate(
  (w) => w is Semantics && (w.properties.label ?? '').startsWith(start),
);

String _label(WidgetTester tester, String start) =>
    tester.widget<Semantics>(_node(start).first).properties.label!;

Future<void> _open(
  WidgetTester tester,
  String id, {
  ChatRecorder? recorder,
}) async {
  await TestHarness.pumpApp(tester);
  if (recorder != null) {
    await sl.unregister<ChatRecorder>();
    sl.registerSingleton<ChatRecorder>(recorder);
  }
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/$id'));
  await tester.pumpAndSettle();
}

/// The opacity the arrival animation gives the bubble showing [text].
double _opacity(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('typing signals, then Send puts my message in the thread', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    expect(find.bySemanticsLabel('رسالة صوتية'), findsOneWidget);

    await tester.enterText(_field, 'السلام عليكم');
    await tester.pump();
    expect(_source.typingSent, [('c-maryam', true)]);
    expect(find.bySemanticsLabel('رسالة صوتية'), findsNothing);

    await tester.tap(find.bySemanticsLabel('إرسال'));
    await tester.pump();
    await tester.pump();
    expect(_label(tester, 'أنت، السلام عليكم'), endsWith('أُرسلت'));
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    expect(_source.typingSent.last, ('c-maryam', false));
    expect(find.bySemanticsLabel('رسالة صوتية'), findsOneWidget);
  });

  testWidgets('the field follows the direction of what is typed', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    TextDirection? direction() =>
        tester.widget<TextField>(_field).textDirection;
    expect(direction(), TextDirection.rtl);
    await tester.enterText(_field, 'Hello, teacher');
    await tester.pump();
    expect(direction(), TextDirection.ltr);
    await tester.enterText(_field, '١٢ مرحبًا');
    await tester.pump();
    expect(direction(), TextDirection.rtl);
  });

  testWidgets('without a recorder the mic says voice messages are coming, '
      'then the note goes', (tester) async {
    await _open(tester, 'c-maryam', recorder: const UnavailableChatRecorder());
    await tester.tap(find.bySemanticsLabel('رسالة صوتية'));
    await tester.pump();
    expect(find.text('الرسائل الصوتية قادمة في تحديث قريب.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('الرسائل الصوتية قادمة في تحديث قريب.'), findsNothing);
  });

  testWidgets('offline: a note, my message waits, then goes out', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    final connection = sl<ConnectionCubit>()
      ..onUpdateData(const ConnectionValue(status: ConnectionStatus.noNetwork));
    await tester.pumpAndSettle();
    expect(
      find.text('أنت غير متصل. ستُرسل رسائلك عند عودة الاتصال.'),
      findsOneWidget,
    );

    await tester.enterText(_field, 'سأرسل الواجب الليلة');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('إرسال'));
    await tester.pumpAndSettle();
    expect(
      _label(tester, 'أنت، سأرسل الواجب الليلة'),
      endsWith('جارٍ الإرسال'),
    );

    connection.onUpdateData(ConnectionValue.online);
    await tester.pumpAndSettle();
    expect(_label(tester, 'أنت، سأرسل الواجب الليلة'), endsWith('أُرسلت'));
    expect(
      find.text('أنت غير متصل. ستُرسل رسائلك عند عودة الاتصال.'),
      findsNothing,
    );
  });

  testWidgets('with motion, a new message rises in; the others stay', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman');
    // Motion on from here: decorative loops run, so no pumpAndSettle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    const live = 'ملخص حصة اليوم: أحكام النون الساكنة والتنوين';
    for (var i = 0; i < 40 && find.text(live).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(_opacity(tester, live), lessThan(0.5));
    final others = [
      for (final e
          in find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Opacity),
              )
              .evaluate())
        (e.widget as Opacity).opacity,
    ];
    expect(others.where((o) => o < 1), hasLength(1), reason: 'only the new');
    await tester.pump(const Duration(milliseconds: 400));
    expect(_opacity(tester, live), 1);
  });
}
