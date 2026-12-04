import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/connection/connection_status.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

/// USYD-754: the connection strip's four faces, in Arabic and English.
void main() {
  const noNetwork = ConnectionValue(status: ConnectionStatus.noNetwork);
  const unreachable = ConnectionValue(status: ConnectionStatus.unreachable);
  const checking = ConnectionValue(
    status: ConnectionStatus.noNetwork,
    checking: true,
  );
  const restored = ConnectionValue(status: ConnectionStatus.restored);

  final copy = {
    AppLocale.ar: {
      noNetwork: 'لا يوجد اتصال بالإنترنت',
      unreachable: 'تعذّر الاتصال الآن',
      checking: 'جارٍ الاتصال…',
      restored: 'عاد الاتصال',
    },
    AppLocale.en: {
      noNetwork: 'No internet connection',
      unreachable: 'Can’t connect right now',
      checking: 'Connecting…',
      restored: 'Back online',
    },
  };
  const retry = {AppLocale.ar: 'أعد المحاولة', AppLocale.en: 'Retry'};

  Future<void> pump(
    WidgetTester tester,
    ConnectionValue value, {
    AppLocale locale = AppLocale.en,
    InterfaceMode mode = InterfaceMode.pro,
    VoidCallback? onRetry,
  }) => TestHarness.pumpUsaydWidget(
    tester,
    ConnectionStrip(value: value, onRetry: onRetry ?? () {}),
    locale: locale,
    mode: mode,
    // The progress indicator spins while checking.
    settle: !value.checking,
  );

  for (final locale in AppLocale.values) {
    group(locale.name, () {
      for (final e in copy[locale]!.entries) {
        testWidgets('${e.key.status.name}${e.key.checking ? ' · checking' : ''}'
            ' reads “${e.value}”', (tester) async {
          await pump(tester, e.key, locale: locale);
          expect(find.text(e.value), findsOneWidget);
          final offerRetry = e.key.isOffline && !e.key.checking;
          expect(
            find.text(retry[locale]!),
            offerRetry ? findsOneWidget : findsNothing,
          );
          expect(
            find.byType(CircularProgressIndicator),
            e.key.checking ? findsOneWidget : findsNothing,
          );
        });
      }

      testWidgets('the icon sits at the start edge', (tester) async {
        await pump(tester, noNetwork, locale: locale);
        final icon = tester.getCenter(find.byIcon(UsaydIcons.wifiOff));
        final text = tester.getCenter(find.text(copy[locale]![noNetwork]!));
        expect(icon.dx > text.dx, locale.isRtl);
      });
    });
  }

  testWidgets('Retry runs the check', (tester) async {
    var taps = 0;
    await pump(tester, unreachable, onRetry: () => taps++);
    await tester.tap(find.text('Retry'));
    expect(taps, 1);
  });

  testWidgets('each change is announced (live region)', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, noNetwork);
    expect(
      tester.getSemantics(find.text('No internet connection')),
      matchesSemantics(isLiveRegion: true, label: 'No internet connection'),
    );
    handle.dispose();
  });

  for (final (mode, min) in [
    (InterfaceMode.pro, 44.0),
    (InterfaceMode.kids, 56.0),
  ]) {
    testWidgets('${mode.name}: the strip and Retry meet the $min px target', (
      tester,
    ) async {
      await pump(tester, noNetwork, mode: mode);
      final strip = tester.getSize(find.byType(ConnectionStrip));
      expect(strip.height, greaterThanOrEqualTo(min));
      final link = tester.getSize(find.byType(UsaydLink));
      expect(link.height, greaterThanOrEqualTo(min));
      expect(link.width, greaterThanOrEqualTo(min));
    });
  }

  testWidgets('restored uses the success tone; offline the offline tone', (
    tester,
  ) async {
    Color background() =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(ConnectionStrip),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color!;
    await pump(tester, restored);
    const c = UsaydColors.light;
    expect(background(), c.okBg);
    await pump(tester, noNetwork);
    expect(background(), c.lockBg);
  });
}
