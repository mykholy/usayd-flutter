import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/features/subscription/domain/payment_return_policy.dart';

void main() {
  const policy = PaymentReturnPolicy(hosts: {'app.example'});
  String? read(String link) => policy.paymentIdIn(Uri.parse(link));

  test('reads the payment id of an allowed link', () {
    expect(read('https://app.example/pay/return?payment=p_1-A'), 'p_1-A');
  });

  test('rejects everything else', () {
    for (final link in [
      'http://app.example/pay/return?payment=p1',
      'https://evil.example/pay/return?payment=p1',
      'https://app.example.evil.com/pay/return?payment=p1',
      'https://app.example@evil.com/pay/return?payment=p1',
      'https://user@app.example/pay/return?payment=p1',
      'https://app.example/pay/return/x?payment=p1',
      'https://app.example/other?payment=p1',
      'https://app.example/pay/return',
      'https://app.example/pay/return?payment=p1&payment=p2',
      'https://app.example/pay/return?payment=../x',
      '/pay/return?payment=p1',
    ]) {
      expect(read(link), isNull, reason: link);
    }
  });

  test('production allows no host yet', () {
    expect(
      const PaymentReturnPolicy().paymentIdIn(
        Uri.parse('https://app.example/pay/return?payment=p1'),
      ),
      isNull,
    );
  });
}
