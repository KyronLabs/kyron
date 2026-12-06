// lib/repositories/payouts_repository.dart

import 'dart:math';

import '../models/payout.dart';
import '../services/api_client.dart';
import 'gifts_repository.dart';

/// The creator's own payout surface: destinations staff recorded, withdrawal
/// requests, and asking for one. Requests are idempotent the same way gifts
/// are -- a lost answer is the same withdrawal when retried, never a second
/// reservation.
class PayoutsRepository {
  PayoutsRepository(this._api);
  final ApiClient _api;

  Future<List<PayoutDestination>> destinations() async {
    final res = await _api.dio.get<List<dynamic>>('/payouts/destinations');
    final rows = res.data;
    if (rows == null) throw const FormatException('Missing destinations');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(PayoutDestination.fromJson)
        .toList();
  }

  Future<List<CreatorWithdrawal>> withdrawals() async {
    final res = await _api.dio.get<List<dynamic>>('/payouts/withdrawals');
    final rows = res.data;
    if (rows == null) throw const FormatException('Missing withdrawals');
    return rows
        .whereType<Map<String, dynamic>>()
        .map(CreatorWithdrawal.fromJson)
        .toList();
  }

  /// Asks to convert [coinAmount] of reserved earnings into a bank payout to
  /// [destinationId]. [idempotencyKey] is made once per press and reused for
  /// any retry.
  Future<CreatorWithdrawal> request({
    required String destinationId,
    required int coinAmount,
    required String idempotencyKey,
  }) async {
    final res = await _api.dio.post<Map<String, dynamic>>(
      '/payouts/withdrawals',
      data: {
        'destinationId': destinationId,
        'coinAmount': coinAmount,
        'idempotencyKey': idempotencyKey,
      },
    );
    return CreatorWithdrawal.fromJson(res.data ?? const {});
  }

  /// A random version 4 UUID, which is what the server accepts as an
  /// idempotency key. Shared with gifting, which established the generator.
  static String newIdempotencyKey([Random? random]) =>
      GiftsRepository.newRequestId(random);
}
