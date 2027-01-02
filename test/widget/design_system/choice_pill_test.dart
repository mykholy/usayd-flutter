import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/shared/widgets/choice_pill.dart';

import '../../helpers/test_harness.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the chosen label reads on its pill (${brightness.name})', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        ChoicePill(label: 'Hifz', selected: true, onTap: () {}),
        brightness: brightness,
      );
      final text = tester.widget<Text>(find.text('Hifz')).style!.color!;
      final pill = tester
          .widget<Material>(
            find
                .ancestor(
                  of: find.text('Hifz'),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      final a = text.computeLuminance() + 0.05;
      final b = pill.computeLuminance() + 0.05;
      expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
    });
  }
}
