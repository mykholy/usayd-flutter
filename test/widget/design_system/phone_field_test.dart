import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/components/phone_field/phone_field.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

final _input = find.descendant(
  of: find.byType(PhoneField),
  matching: find.byType(EditableText),
);

void main() {
  testWidgets('reports a valid E.164 number for the selected country', (
    tester,
  ) async {
    PhoneEntry last = PhoneEntry.empty;
    await TestHarness.pumpUsaydWidget(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: PhoneField(
          label: 'الهاتف',
          searchHint: 'ابحث',
          initialIso: 'EG',
          onChanged: (e) => last = e,
        ),
      ),
    );
    expect(find.text('+20'), findsOneWidget);
    await tester.enterText(_input, '01012345678');
    await tester.pumpAndSettle();
    expect(last.iso, 'EG');
    expect(last.e164, '+201012345678');
    expect(last.valid, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a too-short number is reported as invalid', (tester) async {
    PhoneEntry last = PhoneEntry.empty;
    await TestHarness.pumpUsaydWidget(
      tester,
      PhoneField(
        label: 'Phone',
        searchHint: 'Search',
        errorText: 'Enter a valid phone number.',
        onChanged: (e) => last = e,
      ),
    );
    await tester.enterText(_input, '0501');
    await tester.pumpAndSettle();
    expect(last.iso, 'SA');
    expect(last.valid, isFalse);
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
  });

  testWidgets('a picked country survives parent rebuilds (no reset to SA)', (
    tester,
  ) async {
    PhoneEntry last = PhoneEntry.empty;
    String? error;
    late StateSetter rebuild;
    await TestHarness.pumpUsaydWidget(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          rebuild = setState;
          return PhoneField(
            label: 'Phone',
            searchHint: 'Search',
            errorText: error,
            onChanged: (e) => last = e,
          );
        },
      ),
    );
    await tester.tap(find.text('+966'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Egypt');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intl_country_EG_key')));
    await tester.pumpAndSettle();
    await tester.enterText(_input, '1069103550');
    await tester.pumpAndSettle();
    // Parent rebuilds (error shown on submit, then cleared) used to hand the
    // package a fresh initial value and reset the picker to Saudi Arabia.
    rebuild(() => error = 'Enter a valid phone number.');
    await tester.pumpAndSettle();
    rebuild(() => error = null);
    await tester.pumpAndSettle();
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('+966'), findsNothing);
    expect(last.iso, 'EG');
    expect(last.e164, '+201069103550');
    expect(last.valid, isTrue);
  });

  testWidgets('country sheet opens cleanly and picks a searched country', (
    tester,
  ) async {
    await TestHarness.pumpUsaydWidget(
      tester,
      PhoneField(label: 'الهاتف', searchHint: 'ابحث', onChanged: (_) {}),
    );
    await tester.tap(find.text('+966'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField).last, 'Afghanistan');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intl_country_AF_key')));
    await tester.pumpAndSettle();
    expect(find.text('+93'), findsOneWidget);
  });

  testWidgets('Arabic-Indic digits from an Arabic keyboard are accepted', (
    tester,
  ) async {
    PhoneEntry last = PhoneEntry.empty;
    await TestHarness.pumpUsaydWidget(
      tester,
      PhoneField(
        label: 'الهاتف',
        searchHint: 'ابحث',
        initialIso: 'EG',
        onChanged: (e) => last = e,
      ),
    );
    await tester.enterText(_input, '١٠٦٩١٠٣٥٥٠');
    await tester.pumpAndSettle();
    expect(last.e164, '+201069103550');
    expect(last.valid, isTrue);
  });

  for (final locale in AppLocale.values) {
    // USYD-751: the row follows the app direction (input_direction_test).
    testWidgets('code sits at the start edge · ${locale.name}', (tester) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        PhoneField(label: 'Phone', searchHint: 'Search', onChanged: (_) {}),
        locale: locale,
      );
      final code = tester.getCenter(find.text('+966'));
      final number = tester.getCenter(_input);
      expect(code.dx > number.dx, locale.isRtl);
    });
  }

  group('country picker in Arabic', () {
    Future<void> open(WidgetTester tester) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        PhoneField(label: 'الهاتف', searchHint: 'ابحث', onChanged: (_) {}),
        locale: AppLocale.ar,
      );
      await tester.tap(find.text('+966'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens right-to-left with the shortlist first', (tester) async {
      await open(tester);
      final saudi = find.byKey(const Key('intl_country_SA_suggested'));
      expect(saudi, findsOneWidget);
      expect(
        Directionality.of(tester.element(saudi)),
        TextDirection.rtl,
        reason: 'the sheet must follow the app direction',
      );
      expect(
        find.byKey(const Key('intl_country_EG_suggested')),
        findsOneWidget,
      );
    });

    for (final query in ['مصر', '٢٠', '+20', '20', 'eg']) {
      testWidgets('search “$query” finds Egypt', (tester) async {
        await open(tester);
        await tester.enterText(find.byType(TextField).last, query);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('intl_country_EG_key')), findsOneWidget);
      });
    }

    testWidgets('no match shows a message', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField).last, 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('لا توجد دولة تطابق بحثك'), findsOneWidget);
    });
  });
}
