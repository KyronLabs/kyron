import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/config/financial_features.dart';

void main() {
  test('release builds deny finance even on the internal server', () {
    const testHost = 'https://kyron-play-test-api-77rm.onrender.com';
    expect(allowFinance(debug: false, origin: testHost), isFalse);
    expect(allowFinance(debug: true, origin: testHost), isTrue);
    expect(allowFinance(debug: true, origin: 'https://other.test'), isFalse);
    expect(allowFinance(debug: false, origin: 'https://other.test'), isFalse);
  });
}
