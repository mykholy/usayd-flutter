import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart'
    show PhoneNumberUtil;
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

/// USYD-751: email, password, phone and OTP inputs follow the app direction
/// (they start at the right in Arabic and at the left in English), while
/// the typed content keeps left-to-right order, so an email never shows as
/// `@name` and a number's digit groups are never reordered.
void main() {
  RenderEditable editable(WidgetTester tester, Finder field) => tester
      .state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .renderEditable;

  double caretX(RenderEditable r, int offset) =>
      r.getLocalRectForCaret(TextPosition(offset: offset)).left;

  /// The content reads left to right, and its end (Arabic) or start
  /// (English) touches the field's start edge.
  void expectLtrContentAtStartEdge(
    WidgetTester tester,
    Finder field,
    AppLocale locale,
  ) {
    final r = editable(tester, field);
    final length = r.text!.toPlainText().length;
    expect(r.textDirection, TextDirection.ltr);
    expect(
      caretX(r, 0),
      lessThan(caretX(r, length)),
      reason: 'the content reads left to right',
    );
    if (locale.isRtl) {
      expect(caretX(r, length), greaterThan(r.size.width - 4));
    } else {
      expect(caretX(r, 0), lessThan(4));
    }
  }

  for (final locale in AppLocale.values) {
    final side = locale.isRtl ? 'right' : 'left';

    group('${locale.name}: inputs start at the $side', () {
      testWidgets('email', (tester) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          UsaydTextField(
            label: 'Email',
            controller: TextEditingController(text: 'ahmed@'),
            icon: UsaydIcons.mail,
            ltr: true,
          ),
          locale: locale,
        );
        expectLtrContentAtStartEdge(
          tester,
          find.byType(UsaydTextField),
          locale,
        );
      });

      testWidgets('email hint', (tester) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          const UsaydTextField(
            label: 'Email',
            hint: 'name@example.com',
            ltr: true,
          ),
          locale: locale,
        );
        expect(
          tester.widget<Text>(find.text('name@example.com')).textAlign,
          locale.isRtl ? TextAlign.right : TextAlign.left,
        );
      });

      testWidgets('password, with the eye at the end', (tester) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          PasswordField(
            label: 'Password',
            controller: TextEditingController(text: 'secret12'),
          ),
          locale: locale,
        );
        final field = find.byType(PasswordField);
        expectLtrContentAtStartEdge(tester, field, locale);
        final eye = tester.getCenter(
          find.descendant(of: field, matching: find.byType(InkWell)),
        );
        final text = tester.getCenter(
          find.descendant(of: field, matching: find.byType(EditableText)),
        );
        expect(eye.dx < text.dx, locale.isRtl);
      });

      testWidgets('phone: code chip at the $side, number left to right', (
        tester,
      ) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          PhoneField(label: 'Phone', searchHint: 'Search', onChanged: (_) {}),
          locale: locale,
        );
        final field = find.byType(PhoneField);
        final hint = PhoneNumberUtil.exampleMobile('SA')!;
        expect(
          tester.widget<Text>(find.text(hint)).textDirection,
          TextDirection.ltr,
          reason: 'the example number keeps its digit order',
        );
        await tester.enterText(
          find.descendant(of: field, matching: find.byType(EditableText)),
          '501234567',
        );
        await tester.pumpAndSettle();
        expectLtrContentAtStartEdge(tester, field, locale);
        final code = tester.getCenter(find.text('+966'));
        final number = tester.getCenter(
          find.descendant(of: field, matching: find.byType(EditableText)),
        );
        expect(code.dx > number.dx, locale.isRtl);
      });

      testWidgets('OTP: the first digit fills the $side box', (tester) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          OtpCodeField(value: '12', onChanged: (_) {}, semanticLabel: 'Code'),
          locale: locale,
        );
        final first = tester.getCenter(find.text('1'));
        final second = tester.getCenter(find.text('2'));
        expect(first.dx > second.dx, locale.isRtl);
      });
    });
  }

  testWidgets('OTP: digits typed on an Arabic keyboard are kept as 0–9', (
    tester,
  ) async {
    String? code;
    await TestHarness.pumpUsaydWidget(
      tester,
      OtpCodeField(value: '', onChanged: (v) => code = v, semanticLabel: 'رمز'),
    );
    await tester.enterText(find.byType(TextField), '١٢٣٤٥٦');
    expect(code, '123456');
  });
}
