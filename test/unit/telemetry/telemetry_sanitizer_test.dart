import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/telemetry/telemetry_sanitizer.dart';

final _arabicScript = RegExp(r'[؀-ۿݐ-ࣿﭐ-﷿ﹰ-﻿]');

void main() {
  group('sanitizeTelemetryText', () {
    test('redacts Quran text with tashkeel and ornate brackets', () {
      const verse = '﴿بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ﴾';
      final out = sanitizeTelemetryText('Failed to render $verse at index 3');

      expect(out, 'Failed to render [arabic] at index 3');
      expect(_arabicScript.hasMatch(out), isFalse);
    });

    test('redacts Arabic names, mixed text and Arabic-Indic digits', () {
      final out = sanitizeTelemetryText(
        'Student أحمد محمود scored ١٢٣ in مراجعة',
      );

      expect(out, 'Student [arabic] scored [arabic] in [arabic]');
    });

    test('redacts audio file references and links', () {
      expect(
        sanitizeTelemetryText(
          'PathNotFoundException: /var/mobile/Containers/Data/Application/'
          'A1/Documents/recitations/surah_1.m4a (OS Error)',
        ),
        'PathNotFoundException: [audio] (OS Error)',
      );
      expect(
        sanitizeTelemetryText(
          'ClientException: GET https://cdn.usayd.academy/a/1.mp3?sig=abc failed',
        ),
        'ClientException: GET [url] failed',
      );
      expect(sanitizeTelemetryText('open file:///tmp/take.WAV'), 'open [url]');
      expect(
        sanitizeTelemetryText('cache take-2.opus missing'),
        'cache [audio] missing',
      );
    });

    test('redacts tokens, e-mail addresses and phone numbers', () {
      expect(
        sanitizeTelemetryText(
          'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.c2ln',
        ),
        'Authorization: Bearer [token]',
      );
      expect(sanitizeTelemetryText('token eyJa.eyJb.c'), 'token [token]');
      expect(
        sanitizeTelemetryText('user parent@example.com not found'),
        'user [email] not found',
      );
      expect(
        sanitizeTelemetryText('OTP sent to +966 55 123 4567'),
        'OTP sent to [number]',
      );
    });

    test('keeps ordinary English error text intact', () {
      const message =
          'RangeError (index): Invalid value: Not in inclusive range 0..2: 5';
      expect(sanitizeTelemetryText(message), message);
    });

    test('truncates long messages', () {
      final out = sanitizeTelemetryText('a' * 2000);

      expect(out.length, 1001);
      expect(out, endsWith('…'));
    });
  });

  group('sanitizeMetricUrl', () {
    test('keeps scheme, host, port and allowlisted path segments', () {
      expect(
        sanitizeMetricUrl(Uri.parse('http://10.0.2.2:8000/api/v1/auth/login')),
        'http://10.0.2.2:8000/api/v1/auth/login',
      );
    });

    test('drops user info, query and fragment', () {
      expect(
        sanitizeMetricUrl(
          Uri.parse('https://u:p@api.usayd.academy/api/v1/me?token=x#top'),
        ),
        'https://api.usayd.academy/api/v1/me',
      );
    });

    test('replaces IDs, tokens, e-mails and Arabic segments with {id}', () {
      expect(
        sanitizeMetricUrl(
          Uri.parse(
            'https://api.usayd.academy/api/v1/students/8812/Ahmed%40x.com/'
            '%D8%B3%D9%88%D8%B1%D8%A9/eyJhbGciOi/f1c2e4a7-77aa',
          ),
        ),
        'https://api.usayd.academy/api/v1/students/{id}/{id}/{id}/{id}/{id}',
      );
    });
  });

  group('SanitizedError', () {
    test('keeps the type name and sanitizes the message', () {
      final error = SanitizedError(StateError('missing آية for سورة'));

      expect(error.type, 'StateError');
      expect(
        error.toString(),
        'StateError: Bad state: missing [arabic] for [arabic]',
      );
    });

    test('does not prefix the type twice', () {
      final error = SanitizedError(const FormatException('bad'));

      expect(error.toString(), 'FormatException: bad');
    });

    test('is not wrapped twice', () {
      final error = SanitizedError(StateError('x'));

      expect(SanitizedError(error), same(error));
    });
  });
}
