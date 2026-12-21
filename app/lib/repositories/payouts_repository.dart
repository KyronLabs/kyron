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

  /// The countries a payout method can be recorded in, asked from the server
  /// rather than read off the device: a creator in Ghana whose phone is set
  /// to en_US must still reach the hosted setup page.
  Future<List<String>> supportedPayoutCountries() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      '/payouts/payout-methods/supported-countries',
    );
    final rows = res.data?['countries'];
    if (rows is! List<dynamic>) return const [];
    return rows.whereType<String>().toList();
  }

  /// Asks for a short-lived link to the provider's hosted payout destination
  /// page. [requestId] makes a retried ask answer with the same link instead
  /// of minting a second one. The details the creator gives on that page
  /// never pass through Kyron; the destination appears in the list once the
  /// provider's own verdict approves it.
  Future<PayoutMethodSetup> startPayoutMethodSetup({
    required String countryCode,
  }) async {
    final res = await _api.dio.post<Map<String, dynamic>>(
      '/payouts/payout-methods/setup',
      data: {
        'requestId': newIdempotencyKey(),
        'countryCode': countryCode,
      },
    );
    return PayoutMethodSetup.fromJson(res.data ?? const {});
  }

  /// What [coinAmount] coins would pay out to [destinationId], priced by the
  /// server without reserving anything. Nothing is committed: the request
  /// itself is priced again at submission.
  Future<WithdrawalQuote> quote({
    required String destinationId,
    required int coinAmount,
  }) async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      '/payouts/quote',
      queryParameters: {
        'destinationId': destinationId,
        'coinAmount': coinAmount,
      },
    );
    return WithdrawalQuote.fromJson(res.data ?? const {});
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
