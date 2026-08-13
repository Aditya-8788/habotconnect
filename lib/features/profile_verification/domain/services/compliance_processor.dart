import '../models/compliance_check.dart';

enum ComplianceDecisionKind { approved, quarantined }

class ComplianceDecision {
  const ComplianceDecision._(this.kind, {this.reason});

  final ComplianceDecisionKind kind;
  final String? reason;

  bool get isApproved => kind == ComplianceDecisionKind.approved;
}

class ComplianceProcessor {
  const ComplianceProcessor();

  ComplianceDecision process(ComplianceCheck? check) {
    if (check == null) {
      return const ComplianceDecision._(
        ComplianceDecisionKind.quarantined,
        reason: 'Compliance response is null.',
      );
    }
    if (!check.valid) {
      return ComplianceDecision._(
        ComplianceDecisionKind.quarantined,
        reason: 'Compliance denied: ${check.reason ?? 'unknown reason'}.',
      );
    }
    return const ComplianceDecision._(ComplianceDecisionKind.approved);
  }
}