import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/services/predecessor_guard.dart';

void main() {
  const guard = PredecessorGuard();

  group('PredecessorGuard — data-lineage check', () {
    test('rejects null predecessor_id', () {
      expect(guard.isValid(null), isFalse);
    });

    test('rejects empty predecessor_id', () {
      expect(guard.isValid(''), isFalse);
    });

    test('rejects whitespace-only predecessor_id', () {
      expect(guard.isValid('   '), isFalse);
    });

    test('accepts a non-empty lineage id', () {
      expect(guard.isValid('PRED-001'), isTrue);
    });
  });
}