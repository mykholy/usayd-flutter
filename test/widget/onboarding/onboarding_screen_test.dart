import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/l10n/gen/app_localizations.dart';
import 'package:usayd_flutter/features/onboarding/data/datasources/onboarding_local_store.dart';
import 'package:usayd_flutter/features/onboarding/domain/repositories/onboarding_store.dart';
import 'package:usayd_flutter/features/onboarding/presentation/onboarding_screen.dart';

import '../../helpers/test_harness.dart';

/// UX-ONBOARDING-001: a first launch while signed out shows three welcome
/// pages; Next moves on; Skip and Start mark them seen and open sign-in.
void main() {
  const login = ValueKey('screen-UX-MOBILE-001');

  Future<AppLocalizations> firstLaunch(WidgetTester tester) async {
    await TestHarness.pumpApp(tester, role: null, onboarded: false);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    return AppLocalizations.of(tester.element(find.byType(OnboardingScreen)));
  }

  bool seen() => (sl<OnboardingStore>() as InMemoryOnboardingStore).value;

  testWidgets('Next walks the pages; Start opens sign-in', (tester) async {
    final t = await firstLaunch(tester);
    expect(find.text(t.onboarding1Title), findsOneWidget);

    await tester.tap(find.text(t.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(t.onboarding2Title), findsOneWidget);

    await tester.tap(find.text(t.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(t.onboarding3Title), findsOneWidget);
    expect(find.text(t.onboardingSkip), findsNothing, reason: 'last page');

    await tester.tap(find.text(t.onboardingStart));
    await tester.pumpAndSettle();
    expect(seen(), isTrue);
    expect(find.byKey(login), findsOneWidget);
  });

  testWidgets('Skip marks the pages seen and opens sign-in', (tester) async {
    final t = await firstLaunch(tester);
    await tester.tap(find.text(t.onboardingSkip));
    await tester.pumpAndSettle();
    expect(seen(), isTrue);
    expect(find.byKey(login), findsOneWidget);
  });

  testWidgets('once seen, a signed-out launch goes straight to sign-in', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, role: null);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byKey(login), findsOneWidget);
  });
}
