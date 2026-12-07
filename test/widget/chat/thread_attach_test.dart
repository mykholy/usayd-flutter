import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_media_picker.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_media_picker_unavailable.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/domain/chat_media_picker.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';

import '../../helpers/test_harness.dart';

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  ChatMediaPicker? picker,
}) async {
  await TestHarness.pumpApp(tester, role: 'learner', locale: locale);
  if (picker != null) {
    await sl.unregister<ChatMediaPicker>();
    sl.registerSingleton<ChatMediaPicker>(picker);
  }
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/c-maryam'));
  await tester.pumpAndSettle();
}

Finder _icon(IconData icon) =>
    find.byWidgetPredicate((w) => w is UsaydIcon && w.icon == icon);

Future<void> _attach(WidgetTester tester, String row) async {
  await tester.tap(_icon(UsaydIcons.paperclip));
  await tester.pumpAndSettle();
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the paperclip sends a picked file at once (USYD-768)', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(_icon(UsaydIcons.paperclip));
    await tester.pumpAndSettle();
    expect(find.text('Attach'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Photo'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();

    expect(find.text('Attach'), findsNothing, reason: 'the sheet closed');
    expect(find.text('ورقة المراجعة.pdf'), findsOneWidget);
    expect(find.text('180 KB · PDF'), findsOneWidget);
    final picker = sl<ChatMediaPicker>() as FixtureChatMediaPicker;
    expect(picker.asked, [MessageKind.file]);
  });

  testWidgets('Camera takes a photo and sends it', (tester) async {
    await _open(tester);
    await _attach(tester, 'Camera');
    final picker = sl<ChatMediaPicker>() as FixtureChatMediaPicker;
    expect(picker.shots, 1);
    final source = sl<ChatRemoteDataSource>() as FixtureChatDataSource;
    expect(source.actions.uploads.single.name, 'camera-1.jpg');
  });

  testWidgets('a picked video shows its length in the thread', (tester) async {
    await _open(tester);
    await _attach(tester, 'Video');
    expect(find.text('0:24'), findsOneWidget);
  });

  testWidgets('production says attaching is coming', (tester) async {
    await _open(tester, picker: const UnavailableChatMediaPicker());
    await _attach(tester, 'Photo');
    expect(
      find.text(
        'Attaching photos, videos and files arrives with the media '
        'integration.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Arabic: the sheet and its rows', (tester) async {
    await _open(tester, locale: AppLocale.ar);
    await tester.tap(_icon(UsaydIcons.paperclip));
    await tester.pumpAndSettle();
    expect(find.text('إرفاق'), findsOneWidget);
    expect(find.text('الكاميرا'), findsOneWidget);
    expect(find.text('صورة'), findsOneWidget);
    expect(find.text('ملف'), findsOneWidget);
  });
}
