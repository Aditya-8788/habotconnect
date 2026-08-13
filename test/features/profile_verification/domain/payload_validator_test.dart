import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/models/verification_payload.dart';
import 'package:lsa/features/profile_verification/domain/services/payload_validator.dart';

void main() {
  const validator = PayloadValidator();

  VerificationPayload payload({String fullName = '', String email = 'a@b.com', String grade = 'Grade 4'}) {
    return VerificationPayload(
      fullName: fullName,
      lsaId: 'LSA-2026-0112',
      email: email,
      gradeLevel: grade,
      predecessorId: 'PRED-001',
    );
  }

  group('PayloadValidator', () {
    test('valid payload passes', () {
      expect(validator.validate(payload(fullName: 'Rhea Sharma')), isEmpty);
    });

    test('missing full name fails', () {
      expect(validator.validate(payload()), contains('Full name is required.'));
    });

    test('invalid email fails', () {
      expect(validator.validate(payload(fullName: 'Rhea', email: 'not-an-email')), isNotEmpty);
    });

    test('missing grade fails', () {
      expect(validator.validate(payload(fullName: 'Rhea', grade: '  ')), isNotEmpty);
    });
  });
}