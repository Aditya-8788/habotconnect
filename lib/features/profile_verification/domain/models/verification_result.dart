import 'compliance_check.dart';

class VerificationResult {
  const VerificationResult({required this.verified, this.compliance});

  final bool verified;
  final ComplianceCheck? compliance;
}