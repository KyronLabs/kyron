import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/payout.dart';

PayoutDestination destination({String? bankCode, String? accountLast4}) {
  return PayoutDestination(
    id: 'dest-1',
    providerCode: 'paystack',
    countryCode: 'GH',
    currency: 'GHS',
    bankCode: bankCode,
    accountLast4: accountLast4,
    status: 'ACTIVE',
    createdAt: DateTime(2026, 12, 7),
  );
}

void main() {
  test('a Ghanaian mobile money destination names its carrier', () {
    final mtn = destination(bankCode: 'MTN', accountLast4: '0123');
    final telecel = destination(bankCode: 'VOD');
    final airtigo = destination(bankCode: 'ATL', accountLast4: '4567');
    expect(mtn.label, 'MTN MoMo ••0123');
    expect(telecel.label, 'Telecel Cash');
    expect(airtigo.label, 'AirtelTigo Cash ••4567');
  });

  test('bank and sandbox destinations keep the country label', () {
    final bank = destination(bankCode: 'ALG', accountLast4: '0123');
    final bare = destination();
    expect(bank.label, 'GH ••0123');
    expect(bare.label, 'GH');
  });
}
