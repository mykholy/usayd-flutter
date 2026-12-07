import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/config/user_preferences.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/presentation/inbox_screen.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/inbox_view_model.dart';
import 'package:usayd_flutter/features/chat/presentation/widgets/messages_button.dart';

import '../../helpers/test_harness.dart';

final _button = find.byType(MessagesButton);
final _inbox = find.byType(InboxScreen);

/// The row of the conversation with [name] (its own semantics node).
Finder _row(String name) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      RegExp('^${RegExp.escape(name)}[,،]').hasMatch(w.properties.label ?? ''),
);

String _label(WidgetTester tester, String name) =>
    tester.widget<Semantics>(_row(name)).properties.label!;

Future<void> _openInbox(
  WidgetTester tester, {
  String role = 'learner',
  AppLocale locale = AppLocale.ar,
  ThemeMode theme = ThemeMode.light,
}) async {
  await TestHarness.pumpApp(
    tester,
    role: role,
    locale: locale,
    themeMode: theme,
  );
  await tester.tap(_button);
  await tester.pumpAndSettle();
  expect(_inbox, findsOneWidget);
}

void main() {
  testWidgets('home shows the unread badge; the inbox lists pinned first', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester);
    expect(find.bySemanticsLabel('الرسائل، رسالتان غير مقروءتين'), findsOne);
    await tester.tap(_button);
    await tester.pumpAndSettle();

    final names = [
      'عبد الرحمن السيد',
      'مريم الشافعي',
      'خالد عبد العزيز',
      'فاطمة يوسف',
    ];
    final tops = [for (final n in names) tester.getTopLeft(_row(n)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(
      _label(tester, names.first),
      allOf(
        contains('معلّم التجويد'),
        contains('مثبّتة'),
        contains('متصل الآن'),
        contains('رسالتان غير مقروءتين'),
      ),
    );
    expect(
      _label(tester, 'مريم الشافعي'),
      allOf(contains('أنت: تلاوة'), contains('وصلت')),
    );
    expect(_label(tester, 'خالد عبد العزيز'), contains('مكتومة'));
  });

  testWidgets('English: kinds, times and delivery read in English', (
    tester,
  ) async {
    await _openInbox(tester, locale: AppLocale.en);
    expect(find.text('Messages'), findsWidgets);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(
      _label(tester, 'مريم الشافعي'),
      allOf(contains('You: Recitation'), contains('Delivered')),
    );
    expect(find.textContaining('Homework · Revise Al-Mulk'), findsOneWidget);
  });

  testWidgets('live: typing, a new message, then my message is read', (
    tester,
  ) async {
    await _openInbox(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('يكتب الآن…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('يكتب الآن…'), findsNothing);
    expect(find.textContaining('ملخص الحصة · ملخص حصة اليوم'), findsOneWidget);
    expect(_label(tester, 'عبد الرحمن السيد'), contains('٣ رسائل غير مقروءة'));
    await tester.pump(const Duration(seconds: 7));
    expect(_label(tester, 'مريم الشافعي'), contains('قُرئت'));
    expect(_label(tester, 'فاطمة يوسف'), contains('متصل الآن'));
  });

  testWidgets('swipes toggle read and pin; long press offers mute', (
    tester,
  ) async {
    await _openInbox(tester);
    // RTL: the reading direction is right → left.
    await tester.drag(_row('عبد الرحمن السيد'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(_label(tester, 'عبد الرحمن السيد'), isNot(contains('غير مقروءة')));
    expect(sl<ChatUnreadBadge>().state.data, 0);

    await tester.drag(_row('فاطمة يوسف'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(_label(tester, 'فاطمة يوسف'), contains('مثبّتة'));
    expect(
      tester.getTopLeft(_row('فاطمة يوسف')).dy,
      lessThan(tester.getTopLeft(_row('مريم الشافعي')).dy),
      reason: 'pinned rows move up',
    );

    await tester.longPress(_row('مريم الشافعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كتم'));
    await tester.pumpAndSettle();
    expect(_label(tester, 'مريم الشافعي'), contains('مكتومة'));
  });

  testWidgets('screen reader actions mirror the swipes', (tester) async {
    await _openInbox(tester);
    final node = tester.getSemantics(_row('فاطمة يوسف'));
    final pin = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'تثبيت'),
    );
    expect(node.getSemanticsData().customSemanticsActionIds, contains(pin));
    node.owner!.performAction(node.id, SemanticsAction.customAction, pin);
    await tester.pumpAndSettle();
    expect(_label(tester, 'فاطمة يوسف'), contains('مثبّتة'));
  });

  testWidgets('search, filters and the empty result', (tester) async {
    await _openInbox(tester);
    await tester.enterText(find.byType(TextField), 'فاطمه');
    await tester.pumpAndSettle();
    expect(_row('فاطمة يوسف'), findsOneWidget);
    expect(_row('مريم الشافعي'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد محادثات تطابق «zzz»'), findsOneWidget);
    await tester.tap(find.byTooltip('مسح البحث'));
    await tester.pumpAndSettle();
    expect(_row('مريم الشافعي'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('غير المقروءة، ٢'));
    await tester.pumpAndSettle();
    expect(_row('مريم الشافعي'), findsNothing);
    expect(_row('خالد عبد العزيز'), findsOneWidget);
  });

  testWidgets('opening a conversation reads it', (tester) async {
    await _openInbox(tester);
    await tester.tap(_row('عبد الرحمن السيد'));
    await tester.pumpAndSettle();
    expect(find.text('تُفتح المحادثة هنا في التحديث القادم.'), findsOne);
    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    expect(_label(tester, 'عبد الرحمن السيد'), isNot(contains('غير مقروءة')));
  });

  testWidgets('teachers reach their learners from the teacher header', (
    tester,
  ) async {
    await _openInbox(tester, role: 'teacher', theme: ThemeMode.dark);
    expect(_row('يوسف عبد الله'), findsOneWidget);
    expect(_label(tester, 'ليلى إبراهيم'), contains('Thank you, teacher!'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed load hides the badge', (tester) async {
    await TestHarness.pumpApp(tester, state: FixtureState.error);
    expect(_button, findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^الرسائل، ')), findsNothing);
  });

  testWidgets('the empty state', (tester) async {
    await TestHarness.pumpApp(tester, state: FixtureState.empty);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('لا توجد محادثات بعد'), findsOneWidget);
  });

  testWidgets('without chatV1 there is no messages button', (tester) async {
    TestHarness.reduceMotion(tester);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true),
      flags: const FeatureFlags(),
    );
    sl<AppPreferencesCubit>().replace(
      const UserPreferences(interfaceMode: InterfaceMode.pro),
    );
    await tester.pumpWidget(const UsaydApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.byType(UsaydMobileScaffold), findsWidgets);
    expect(_button, findsNothing);
  });
}
