import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/config/financial_features.dart';

void main() {
  test('the public client starts with wallet and gifts disabled', () {
    expect(financialFeaturesEnabled, isFalse);
  });
}
