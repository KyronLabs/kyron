import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/services/read_backoff.dart';

void main() {
  test('connection failures pause only the affected origin', () {
    final reads = ReadBackoff();
    expect(reads.blocked('a'), isFalse);
    reads.failed('a');
    reads.failed('a');
    expect(reads.blocked('a'), isTrue);
    expect(reads.blocked('b'), isFalse);
    reads.reached('a');
    expect(reads.blocked('a'), isFalse);
  });
}
