import 'package:dlibphonenumber/dlibphonenumber.dart' show NumberParseException;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:intl_phone_number_input/src/utils/formatter/as_you_type_formatter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AsYouTypeFormatter', () {
    test('formats digits as the user types for the region', () async {
      TextEditingValue? formatted;
      final formatter = AsYouTypeFormatter(
        isoCode: 'EG',
        dialCode: '+20',
        onInputFormatted: (v) => formatted = v,
      );
      formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '01012345678',
          selection: TextSelection.collapsed(offset: 11),
        ),
      );
      await pumpEventQueue();
      expect(formatted?.text.replaceAll(RegExp('[^0-9]'), ''), '01012345678');
    });
  });

  group('PhoneNumber', () {
    test('getRegionInfoFromPhoneNumber rejects an empty number', () {
      expect(
        PhoneNumber.getRegionInfoFromPhoneNumber('', ''),
        throwsA(isA<NumberParseException>()),
      );
    });

    test('getRegionInfoFromPhoneNumber resolves an E.164 number', () async {
      final number =
          await PhoneNumber.getRegionInfoFromPhoneNumber('+966501234567');
      expect(number.isoCode, 'SA');
      expect(number.dialCode, '966');
    });
  });
}
