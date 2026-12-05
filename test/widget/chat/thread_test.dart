import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/inbox_view_model.dart';
import 'package:usayd_flutter/features/chat/presentation/widgets/messages_button.dart';

import '../../helpers/test_harness.dart';

final _thread = find.byKey(const ValueKey('screen-UX-CHAT-002'));
final _sentAt = DateTime.utc(2026, 12, 1, 15, 55);

/// The semantics node whose label starts with [start].
Finder _node(String start) => find.byWidgetPredicate(
  (w) => w is Semantics && (w.properties.label ?? '').startsWith(start),
);

String _label(WidgetTester tester, String start) =>
    tester.widget<Semantics>(_node(start).first).properties.label!;

/// The thread list's own scrollable (the composer field has one too).
Finder get _listScrollable => find
    .descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    )
    .first;

FixtureChatDataSource get _source =>
    sl<ChatRemoteDataSource>() as FixtureChatDataSource;

Future<void> _open(
  WidgetTester tester,
  String id, {
  String role = 'learner',
  AppLocale locale = AppLocale.ar,
  ThemeMode theme = ThemeMode.light,
  FixtureState state = FixtureState.data,
}) async {
  await TestHarness.pumpApp(
    tester,
    role: role,
    locale: locale,
    themeMode: theme,
    state: state,
  );
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/$id'));
  await tester.pumpAndSettle();
  expect(_thread, findsOneWidget);
}

/// Advances the fixture script without waiting for a settled frame (the
/// older-page spinner keeps animating).
Future<void> _wait(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 250);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

void main() {
  testWidgets('a row opens the thread, which reads it', (tester) async {
    await TestHarness.pumpApp(tester);
    await tester.tap(find.byType(MessagesButton));
    await tester.pumpAndSettle();
    await tester.tap(_node('عبد الرحمن السيد،'));
    await tester.pumpAndSettle();

    expect(_thread, findsOneWidget);
    expect(
      _label(tester, 'عبد الرحمن السيد،'),
      allOf(contains('متصل الآن'), contains('معلّم التجويد')),
    );
    expect(find.text('رسالتان جديدتان'), findsOneWidget);
    expect(_source.readReceipts.map((r) => r.$1), ['c-abdelrahman']);
    expect(sl<ChatUnreadBadge>().state.data, 0);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    expect(_label(tester, 'عبد الرحمن السيد،'), isNot(contains('غير مقروءة')));
  });

  testWidgets('bubbles read sender, text, time and delivery', (tester) async {
    await _open(tester, 'c-abdelrahman');
    expect(find.text('واجب'), findsWidgets);
    await tester.scrollUntilVisible(
      _node('أنت، أستاذ، هل نبدأ غدًا بسورة القلم؟'),
      120,
      scrollable: _listScrollable,
    );
    expect(
      _label(tester, 'أنت، أستاذ، هل نبدأ غدًا بسورة القلم؟'),
      allOf(contains('٤:٥٥ م'), endsWith('قُرئت')),
    );
    await tester.scrollUntilVisible(
      find.textContaining('تم حجز حصة'),
      120,
      scrollable: _listScrollable,
    );
    expect(find.textContaining('تم حجز حصة'), findsOneWidget);
  });

  testWidgets('the lesson chip joins the classroom in the window', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman');
    expect(find.textContaining('الحصة القادمة'), findsOneWidget);
    await tester.tap(find.text('ادخل الحصة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-UX-MOBILE-003')), findsOneWidget);
  });

  testWidgets('live: the header types, then the message arrives', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman');
    await _wait(tester, const Duration(seconds: 3));
    expect(_label(tester, 'عبد الرحمن السيد،'), contains('يكتب الآن…'));
    expect(find.bySemanticsLabel('عبد الرحمن السيد يكتب الآن…'), findsOne);

    await _wait(tester, const Duration(seconds: 4));
    expect(_label(tester, 'عبد الرحمن السيد،'), isNot(contains('يكتب')));
    expect(_node('عبد الرحمن السيد، ملخص الحصة'), findsOneWidget);
    expect(_source.readReceipts.last.$1, 'c-abdelrahman');
  });

  testWidgets('my message ticks from sent to read, then a reply', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    final outbox = sl<ChatOutbox>();
    outbox.enqueue(outbox.draft('c-maryam', 'سأرسل التلاوة الآن', _sentAt));
    await tester.pump();
    await tester.pump();
    expect(_label(tester, 'أنت، سأرسل التلاوة الآن'), endsWith('أُرسلت'));

    await _wait(tester, const Duration(milliseconds: 2600));
    expect(_label(tester, 'أنت، سأرسل التلاوة الآن'), endsWith('قُرئت'));
    expect(find.bySemanticsLabel('مريم الشافعي يكتب الآن…'), findsOne);

    await _wait(tester, const Duration(seconds: 4));
    expect(find.bySemanticsLabel('مريم الشافعي يكتب الآن…'), findsNothing);
    expect(_node('مريم الشافعي، '), findsWidgets);
  });

  testWidgets('a failed message retries on tap', (tester) async {
    await _open(tester, 'c-fatima');
    sl<FixtureScenario>().value = FixtureState.error;
    final outbox = sl<ChatOutbox>();
    outbox.enqueue(outbox.draft('c-fatima', 'هل نبدأ يوم الأحد؟', _sentAt));
    await tester.pumpAndSettle();
    expect(find.text('لم تُرسل. اضغط لإعادة المحاولة.'), findsOneWidget);
    expect(_label(tester, 'أنت، هل نبدأ يوم الأحد؟'), endsWith('لم تُرسل'));

    sl<FixtureScenario>().value = FixtureState.data;
    await tester.tap(find.text('هل نبدأ يوم الأحد؟'));
    await tester.pump();
    await tester.pump();
    expect(find.text('لم تُرسل. اضغط لإعادة المحاولة.'), findsNothing);
    expect(_label(tester, 'أنت، هل نبدأ يوم الأحد؟'), endsWith('أُرسلت'));
  });

  testWidgets('the menu pins and mutes', (tester) async {
    await _open(tester, 'c-abdelrahman');
    Future<void> choose(String action) async {
      await tester.tap(find.bySemanticsLabel('المزيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
    }

    await choose('إلغاء التثبيت');
    await choose('كتم');
    await tester.tap(find.bySemanticsLabel('المزيد'));
    await tester.pumpAndSettle();
    expect(find.text('تثبيت'), findsOneWidget);
    expect(find.text('إلغاء الكتم'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MessagesButton));
    await tester.pumpAndSettle();
    expect(
      _label(tester, 'عبد الرحمن السيد،'),
      allOf(isNot(contains('مثبّتة')), contains('مكتومة')),
    );
  });

  testWidgets('away from the bottom, the latest button counts arrivals', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman');
    final latest = find.semantics.byLabel(RegExp('^الانتقال إلى أحدث'));
    final list = find.byType(ListView).last;
    expect(latest, findsNothing);

    await tester.drag(list, const Offset(0, 900));
    await _wait(tester, const Duration(seconds: 8));
    expect(
      find.semantics.byLabel('الانتقال إلى أحدث الرسائل، رسالة جديدة'),
      findsOne,
    );

    await tester.tap(find.bySemanticsLabel(RegExp('^الانتقال إلى أحدث')));
    await _wait(tester, const Duration(seconds: 1));
    expect(latest, findsNothing);
    final position = tester.state<ScrollableState>(
      find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    expect(position.position.pixels, 0, reason: 'the newest message shows');
  });

  testWidgets('English and dark: days, kinds and the teacher side', (
    tester,
  ) async {
    await _open(tester, 'c-khaled', locale: AppLocale.en);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('1 new message'), findsOneWidget);
    expect(find.text('Homework'), findsOneWidget);
    expect(_label(tester, 'خالد عبد العزيز,'), contains('Revision teacher'));
  });

  testWidgets('teachers join from the chip on the web', (tester) async {
    await _open(tester, 'c-yousef', role: 'teacher', theme: ThemeMode.dark);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('ادخل الحصة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-UX-TEACHER-006')), findsOneWidget);
  });

  testWidgets('loading, error with retry, and an empty thread', (tester) async {
    await TestHarness.pumpApp(tester);
    sl<FixtureScenario>().value = FixtureState.loading;
    final context = tester.element(find.byType(Scaffold).first);
    unawaited(GoRouter.of(context).push('/messages/c-maryam'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel('جارٍ التحميل…'), findsOneWidget);

    sl<FixtureScenario>().value = FixtureState.error;
    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    unawaited(GoRouter.of(context).push('/messages/c-maryam'));
    await tester.pumpAndSettle();
    expect(find.text('أعد المحاولة'), findsOneWidget);

    sl<FixtureScenario>().value = FixtureState.empty;
    await tester.tap(find.text('أعد المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد رسائل بعد. ابدأ بالسلام.'), findsOneWidget);
  });
}
