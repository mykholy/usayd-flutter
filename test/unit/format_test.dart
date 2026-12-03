import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/design_system/components/amount_display/amount_display.dart';
import 'package:usayd_flutter/core/l10n/usayd_format.dart';

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  final lesson = DateTime.utc(2026, 12, 1, 16);

  test('UTC instant shows in the IANA zone with its offset', () {
    const en = UsaydFormat('en');
    final time = en.time(lesson, 'Asia/Riyadh');
    expect(time.replaceAll(RegExp(r'\s'), ' '), '7:00 PM');
    expect(en.offsetLabel(lesson, 'Asia/Riyadh'), 'UTC+03:00');
    expect(en.offsetLabel(lesson, 'Africa/Cairo'), 'UTC+02:00');
  });

  test('changing language never shifts the lesson', () {
    const en = UsaydFormat('en');
    const ar = UsaydFormat('ar');
    expect(ar.time(lesson, 'Asia/Riyadh'), contains('٧:٠٠'));
    expect(
      en.inZone(lesson, 'Asia/Riyadh').hour,
      ar.inZone(lesson, 'Asia/Riyadh').hour,
    );
  });

  test('Arabic UI uses Arabic-Indic digits; English keeps Western', () {
    expect(const UsaydFormat('ar').count(24), '٢٤');
    expect(const UsaydFormat('en').count(24), '24');
  });

  test('money: integer minor units, 3-decimal currencies, no floats', () {
    expect(AmountDisplay.format(12345, 2), '123.45');
    expect(AmountDisplay.format(12345, 3), '12.345');
    expect(AmountDisplay.format(5, 3), '0.005');
    expect(AmountDisplay.format(123456789, 0), '123,456,789');
    expect(AmountDisplay.format(-1050, 2), '-10.50');
  });

  test('idempotency keys are RFC 4122 v4 and unique', () {
    final a = newIdempotencyKey();
    final b = newIdempotencyKey();
    expect(
      a,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(a, isNot(b));
  });

  test('ARB parity: AR and EN define the same keys', () {
    Map<String, dynamic> read(String f) =>
        jsonDecode(File('lib/core/l10n/arb/$f').readAsStringSync())
            as Map<String, dynamic>;
    Set<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@')).toSet();
    final en = read('app_en.arb');
    final ar = read('app_ar.arb');
    expect(keys(ar), keys(en));
    expect(ar['appName'], 'أكاديمية أُسَيْد');
  });
}
