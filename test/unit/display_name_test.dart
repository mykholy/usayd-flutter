import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/shared/widgets/display_name.dart';

void main() {
  group('firstName', () {
    test('takes the first word', () {
      expect(firstName('يوسف عبد الله'), 'يوسف');
      expect(firstName('Yousef Abdullah'), 'Yousef');
    });

    test('keeps Arabic compound first names whole', () {
      expect(firstName('عبد الرحمن السيد'), 'عبد الرحمن');
      expect(firstName('أبو بكر محمد'), 'أبو بكر');
      expect(firstName('أم كلثوم علي'), 'أم كلثوم');
      expect(firstName('Abdul Rahman Ali'), 'Abdul Rahman');
    });

    test('single names, extra spaces and empty input', () {
      expect(firstName('سلمى'), 'سلمى');
      expect(firstName('  مريم   الشافعي '), 'مريم');
      expect(firstName('عبد'), 'عبد');
      expect(firstName(''), '');
    });
  });
}
