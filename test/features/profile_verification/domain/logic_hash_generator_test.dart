import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/services/logic_hash_generator.dart';

void main() {
  const generator = LogicHashGenerator();

  group('LogicHashGenerator (sha256)', () {
    test('returns a 64-char lowercase hex digest', () {
      final hash = generator.hash(
        canonicalPayload: const {'email': 'a@b.com', 'full_name': 'Rhea'},
        predecessorId: 'PRED-001',
      );
      expect(hash, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('is deterministic regardless of JSON key order (canonical input)', () {
      final a = generator.hash(
        canonicalPayload: const {'email': 'a@b.com', 'full_name': 'Rhea'},
        predecessorId: 'PRED-001',
      );
      final b = generator.hash(
        canonicalPayload: const {'full_name': 'Rhea', 'email': 'a@b.com'},
        predecessorId: 'PRED-001',
      );
      expect(a, equals(b));
    });

    test('changes when the payload changes', () {
      final a = generator.hash(
        canonicalPayload: const {'full_name': 'Rhea'},
        predecessorId: 'PRED-001',
      );
      final b = generator.hash(
        canonicalPayload: const {'full_name': 'Rhea Sharma'},
        predecessorId: 'PRED-001',
      );
      expect(a, isNot(equals(b)));
    });

    test('changes when predecessor_id changes', () {
      final a = generator.hash(
        canonicalPayload: const {'full_name': 'Rhea'},
        predecessorId: 'PRED-001',
      );
      final b = generator.hash(
        canonicalPayload: const {'full_name': 'Rhea'},
        predecessorId: 'PRED-002',
      );
      expect(a, isNot(equals(b)));
    });
  });
}