import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';

void main() {
  group('InterfaceMode Adaptive Tests', () {
    test('Age recommendation recommends Kids mode for ages 6 to 12', () {
      expect(InterfaceMode.recommendForAge(6), equals(InterfaceMode.kids));
      expect(InterfaceMode.recommendForAge(9), equals(InterfaceMode.kids));
      expect(InterfaceMode.recommendForAge(12), equals(InterfaceMode.kids));
    });

    test('Age recommendation recommends Professional mode from age 13', () {
      expect(InterfaceMode.recommendForAge(13), equals(InterfaceMode.pro));
      expect(InterfaceMode.recommendForAge(25), equals(InterfaceMode.pro));
      expect(InterfaceMode.recommendForAge(60), equals(InterfaceMode.pro));
      expect(InterfaceMode.recommendForAge(75), equals(InterfaceMode.pro));
    });

    test('only Kids and Professional exist', () {
      expect(InterfaceMode.values, [InterfaceMode.kids, InterfaceMode.pro]);
    });

    test('InterfaceMode provides Arabic and English display labels', () {
      expect(InterfaceMode.kids.displayNameArabic, contains('البراعم'));
      expect(InterfaceMode.kids.displayNameEnglish, equals('Kids Mode'));

      expect(InterfaceMode.pro.displayNameArabic, contains('المتقدم'));
      expect(InterfaceMode.pro.displayNameEnglish, equals('Professional Mode'));
    });
  });
}
