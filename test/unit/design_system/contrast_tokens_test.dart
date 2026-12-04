import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';

/// WCAG 2.x contrast ratio of two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// FR-MOB-005 (USYD-259): every text/background token pair the screens use
/// meets WCAG AA for body text (4.5 : 1) in all four colour sets. Checked on
/// the tokens because Flutter's screenshot heuristic misreads short labels
/// over gradient headers and tab pills.
void main() {
  const sets = {
    'light': UsaydColors.light,
    'dark': UsaydColors.dark,
    'light high contrast': UsaydColors.lightHighContrast,
    'dark high contrast': UsaydColors.darkHighContrast,
  };

  Map<String, (Color, Color)> pairs(UsaydColors c) => {
    'tx on bgPage': (c.tx, c.bgPage),
    'tx on bgRaised': (c.tx, c.bgRaised),
    'tx on bgSubtle': (c.tx, c.bgSubtle),
    'tx2 on bgPage': (c.tx2, c.bgPage),
    'tx2 on bgRaised': (c.tx2, c.bgRaised),
    'tx3 on bgPage': (c.tx3, c.bgPage),
    'txBrand on bgPage': (c.txBrand, c.bgPage),
    'txAccent on bgPage': (c.txAccent, c.bgPage),
    'txAccent on bgRaised': (c.txAccent, c.bgRaised),
    'txOnBrand on bgBrand (header titles)': (c.txOnBrand, c.bgBrand),
    'txOnBrand2 on bgBrand': (c.txOnBrand2, c.bgBrand),
    'txOnBrand on kidsNight': (c.txOnBrand, c.kidsNight),
    'txOnBrand2 on kidsNight': (c.txOnBrand2, c.kidsNight),
    'lamp on bgBrand': (c.lamp, c.bgBrand),
    'onAct on act': (c.onAct, c.act),
    'onLamp on lamp': (c.onLamp, c.lamp),
    'onErr on err': (c.onErr, c.err),
    'err on errBg': (c.err, c.errBg),
    'ok on okBg': (c.ok, c.okBg),
    'warn on warnBg': (c.warn, c.warnBg),
    'info on infoBg': (c.info, c.infoBg),
    'ai on aiBg': (c.ai, c.aiBg),
    'lock on lockBg': (c.lock, c.lockBg),
    'clay on clayBg': (c.clay, c.clayBg),
  };

  for (final set in sets.entries) {
    test('${set.key}: text pairs meet WCAG AA (4.5 : 1)', () {
      final failing = {
        for (final p in pairs(set.value).entries)
          if (contrastRatio(p.value.$1, p.value.$2) < 4.5)
            p.key: contrastRatio(p.value.$1, p.value.$2).toStringAsFixed(2),
      };
      expect(failing, isEmpty);
    });
  }

  test('high-contrast sets never lower a pair', () {
    for (final (base, high) in [
      (UsaydColors.light, UsaydColors.lightHighContrast),
      (UsaydColors.dark, UsaydColors.darkHighContrast),
    ]) {
      final b = pairs(base);
      final h = pairs(high);
      for (final key in b.keys) {
        expect(
          contrastRatio(h[key]!.$1, h[key]!.$2),
          greaterThanOrEqualTo(contrastRatio(b[key]!.$1, b[key]!.$2) - 0.01),
          reason: key,
        );
      }
    }
  });

  test('the ratio rejects a failing pair (boundary)', () {
    expect(contrastRatio(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(contrastRatio(Colors.white, Colors.white), closeTo(1, 0.01));
    // #767676 on white is the classic 4.5 : 1 edge; #777777 falls below.
    expect(
      contrastRatio(const Color(0xFF767676), Colors.white),
      greaterThanOrEqualTo(4.5),
    );
    expect(contrastRatio(const Color(0xFF777777), Colors.white), lessThan(4.5));
  });
}
