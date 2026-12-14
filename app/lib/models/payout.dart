// lib/models/payout.dart

/// A payout destination on the provider. Staff record some against the
/// platform balance; a creator can also add one themselves through the
/// provider's hosted page, and those arrive here once the provider's own
/// verdict approves them. Creators only ever see verified facts, never raw
/// account details.
class PayoutDestination {
  static const _carrierNames = {
    'MTN': 'MTN MoMo',
    'VOD': 'Telecel Cash',
    'ATL': 'AirtelTigo Cash',
  };

  final String id;
  final String providerCode;
  final String countryCode;
  final String currency;
  final String? bankCode;
  final String? accountLast4;
  final String status;
  final bool providerUsable;

  /// True when the creator recorded this destination themselves through the
  /// provider's hosted page. Such a destination is verified by the provider,
  /// but payouts to it are not available yet, so it never offers itself as a
  /// withdrawal target.
  final bool selfRecorded;
  final DateTime createdAt;

  const PayoutDestination({
    required this.id,
    required this.providerCode,
    required this.countryCode,
    required this.currency,
    this.bankCode,
    this.accountLast4,
    required this.status,
    this.providerUsable = false,
    this.selfRecorded = false,
    required this.createdAt,
  });

  factory PayoutDestination.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final providerCode = json['providerCode'];
    final countryCode = json['countryCode'];
    final currency = json['currency'];
    final status = json['status'];
    final createdAt = json['createdAt'];
    final bankCode = json['bankCode'];
    final accountLast4 = json['accountLast4'];
    if (id is! String ||
        providerCode is! String ||
        countryCode is! String ||
        currency is! String ||
        status is! String ||
        createdAt is! String) {
      throw const FormatException('Incomplete payout destination');
    }
    return PayoutDestination(
      id: id,
      providerCode: providerCode,
      countryCode: countryCode,
      currency: currency,
      bankCode: bankCode is String ? bankCode : null,
      accountLast4: accountLast4 is String ? accountLast4 : null,
      status: status,
      providerUsable: json['providerUsable'] is bool
          ? json['providerUsable'] as bool
          : false,
      selfRecorded: json['connectedAccountId'] is String,
      createdAt: DateTime.parse(createdAt),
    );
  }

  /// The wallet carrier a Ghanaian mobile money destination names, or null
  /// when it is a bank account or an unknown carrier code.
  String? get carrierName => _carrierNames[bankCode];

  /// What a creator recognises: the wallet carrier or the country, plus the
  /// last four digits the provider recorded, never the raw recipient
  /// reference.
  String get label {
    final tail = accountLast4;
    final carrier = carrierName;
    if (carrier != null) {
      return tail == null ? carrier : '$carrier ••$tail';
    }
    return tail == null ? countryCode : '$countryCode ••$tail';
  }
}

/// One provider submission of a withdrawal.
/// A short-lived link to the provider's hosted payout destination page. The
/// creator gives their bank or wallet details on that page, never to Kyron;
/// the verdict travels back through the provider's own event.
class PayoutMethodSetup {
  final String url;
  final DateTime expiresAt;
  final String accountStatus;

  const PayoutMethodSetup({
    required this.url,
    required this.expiresAt,
    required this.accountStatus,
  });

  factory PayoutMethodSetup.fromJson(Map<String, dynamic> json) {
    final url = json['url'];
    final expiresAt = json['expiresAt'];
    final accountStatus = json['accountStatus'];
    if (url is! String ||
        expiresAt is! String ||
        accountStatus is! String) {
      throw const FormatException('Incomplete payout method setup');
    }
    return PayoutMethodSetup(
      url: url,
      expiresAt: DateTime.parse(expiresAt),
      accountStatus: accountStatus,
    );
  }
}

class PayoutAttempt {
  final String id;
  final String status;
  final DateTime? submittedAt;
  final DateTime? completedAt;
  final String? providerErrorCode;

  const PayoutAttempt({
    required this.id,
    required this.status,
    this.submittedAt,
    this.completedAt,
    this.providerErrorCode,
  });

  factory PayoutAttempt.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final status = json['status'];
    final errorCode = json['providerErrorCode'];
    if (id is! String || status is! String) {
      throw const FormatException('Incomplete payout attempt');
    }
    return PayoutAttempt(
      id: id,
      status: status,
      submittedAt: _date(json['submittedAt']),
      completedAt: _date(json['completedAt']),
      providerErrorCode: errorCode is String ? errorCode : null,
    );
  }
}

/// A creator's withdrawal request and where it ended up. [fiatAmountMinor]
/// arrives as a string because the server keeps it as an exact integer too
/// large for a mobile double.
class CreatorWithdrawal {
  final String id;
  final String status;
  final int coinAmount;
  final String currency;
  final String fiatAmountMinor;
  final DateTime requestedAt;
  final DateTime? completedAt;
  final String? failureCode;
  final PayoutDestination? destination;
  final List<PayoutAttempt> attempts;

  const CreatorWithdrawal({
    required this.id,
    required this.status,
    required this.coinAmount,
    required this.currency,
    required this.fiatAmountMinor,
    required this.requestedAt,
    this.completedAt,
    this.failureCode,
    this.destination,
    this.attempts = const [],
  });

  factory CreatorWithdrawal.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final status = json['status'];
    final coinAmount = json['coinAmount'];
    final currency = json['currency'];
    final fiatAmountMinor = json['fiatAmountMinor'];
    final requestedAt = json['requestedAt'];
    final failureCode = json['failureCode'];
    if (id is! String ||
        status is! String ||
        coinAmount is! int ||
        currency is! String ||
        fiatAmountMinor is! String ||
        requestedAt is! String) {
      throw const FormatException('Incomplete withdrawal');
    }
    final destination = json['destination'];
    final attempts = json['attempts'];
    return CreatorWithdrawal(
      id: id,
      status: status,
      coinAmount: coinAmount,
      currency: currency,
      fiatAmountMinor: fiatAmountMinor,
      requestedAt: DateTime.parse(requestedAt),
      completedAt: _date(json['completedAt']),
      failureCode: failureCode is String ? failureCode : null,
      destination: destination is Map<String, dynamic>
          ? PayoutDestination.fromJson(destination)
          : null,
      attempts: attempts is List
          ? attempts
              .whereType<Map<String, dynamic>>()
              .map(PayoutAttempt.fromJson)
              .toList()
          : const [],
    );
  }
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.parse(value) : null;

/// What a withdrawal of some coins to a destination would pay out, priced by
/// the server before anything is reserved. The final request is priced again,
/// so this is an estimate the app shows before the creator commits.
class WithdrawalQuote {
  final String currency;

  /// What lands in the payout account, in minor units, payout fees included.
  final String fiatAmountMinor;

  const WithdrawalQuote({
    required this.currency,
    required this.fiatAmountMinor,
  });

  factory WithdrawalQuote.fromJson(Map<String, dynamic> json) {
    final currency = json['currency'];
    final fiatAmountMinor = json['fiatAmountMinor'];
    if (currency is! String || fiatAmountMinor is! String) {
      throw const FormatException('Incomplete withdrawal quote');
    }
    return WithdrawalQuote(
      currency: currency,
      fiatAmountMinor: fiatAmountMinor,
    );
  }
}
