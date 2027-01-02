import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/entities/payment_entities.dart';
import '../domain/payment_ports.dart';

/// Ids only: no amount, card or personal data.
class SecurePendingPaymentStore implements PendingPaymentStore {
  SecurePendingPaymentStore({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  static const _key = 'usayd_pending_payment_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<PendingPayment?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return PendingPayment(
        accountId: map['account'] as String,
        quoteId: map['quote'] as String,
        idempotencyKey: map['key'] as String,
        paymentId: map['payment'] as String?,
      );
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(PendingPayment p) async {
    await _storage.write(
      key: _key,
      value: jsonEncode({
        'account': p.accountId,
        'quote': p.quoteId,
        'key': p.idempotencyKey,
        'payment': p.paymentId,
      }),
    );
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
    _changes.add(null);
  }
}
