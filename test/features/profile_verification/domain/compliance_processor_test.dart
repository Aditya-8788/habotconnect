import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/models/compliance_check.dart';
import 'package:lsa/features/profile_verification/domain/services/compliance_processor.dart';

void main() {
  const processor = ComplianceProcessor();

  group('ComplianceProcessor — fail-closed gate', () {
    test('null compliance result quarantines immediately', () {
      final decision = processor.process(null);
      expect(decision.isApproved, isFalse);
      expect(decision.reason, contains('null'));
    });

    test('invalid compliance result quarantines immediately', () {
      final decision = processor.process(ComplianceCheck.denied('score low'));
      expect(decision.isApproved, isFalse);
      expect(decision.reason, contains('score low'));
    });

    test('valid compliance result is approved', () {
      final decision = processor.process(ComplianceCheck.approved);
      expect(decision.isApproved, isTrue);
    });
  });
}