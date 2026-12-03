import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/config/user_preferences.dart';
import 'package:usayd_flutter/core/l10n/gen/app_localizations_ar.dart';
import 'package:usayd_flutter/core/l10n/gen/app_localizations_en.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

void main() {
  group(
    'Localization & Preference Independence Tests (02_locale_independence.mmd)',
    () {
      test(
        'Locale switching strictly preserves market, currency, and timezone',
        () {
          const initial = UserPreferences(
            locale: AppLocale.ar,
            marketCountry: 'GB',
            currency: 'GBP',
            timezone: 'Europe/London',
            themeMode: ThemeMode.light,
            interfaceMode: InterfaceMode.pro,
          );

          // Change UI language from Arabic to English
          final updated = initial.copyWith(locale: AppLocale.en);

          expect(updated.locale, AppLocale.en);
          expect(updated.textDirection, TextDirection.ltr);

          // Crucial verification: market, currency, timezone remain unmodified!
          expect(updated.marketCountry, 'GB');
          expect(updated.currency, 'GBP');
          expect(updated.timezone, 'Europe/London');
          expect(updated.themeMode, ThemeMode.light);
          expect(updated.interfaceMode, InterfaceMode.pro);
        },
      );

      test('Market change preserves user language locale preference', () {
        const initial = UserPreferences(
          locale: AppLocale.ar,
          marketCountry: 'EG',
          currency: 'EGP',
          timezone: 'Africa/Cairo',
        );

        // Student changes market to Saudi Arabia
        final updated = initial.copyWith(
          marketCountry: 'SA',
          currency: 'SAR',
          timezone: 'Asia/Riyadh',
        );

        expect(updated.locale, AppLocale.ar);
        expect(updated.marketCountry, 'SA');
        expect(updated.currency, 'SAR');
        expect(updated.timezone, 'Asia/Riyadh');
      });

      test('AppLocale defines correct text directionality', () {
        expect(AppLocale.ar.textDirection, TextDirection.rtl);
        expect(AppLocale.ar.isRtl, isTrue);

        expect(AppLocale.en.textDirection, TextDirection.ltr);
        expect(AppLocale.en.isRtl, isFalse);
      });

      test('Generated localizations keep the sacred name and tagline', () {
        final ar = AppLocalizationsAr();
        final en = AppLocalizationsEn();
        expect(ar.appName, 'أكاديمية أُسَيْد');
        expect(en.appName, 'Usayd Academy');
        expect(ar.splashTagline, contains('الملائكة'));
        expect(en.splashTagline, contains('angels'));
      });
    },
  );
}
