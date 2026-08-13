class ComplianceCheck {
  const ComplianceCheck._({required this.valid, this.reason});

  final bool valid;
  final String? reason;

  static const ComplianceCheck approved = ComplianceCheck._(valid: true);

  const ComplianceCheck.denied(String reason) : this._(valid: false, reason: reason);

  factory ComplianceCheck.fromJson(Map<String, dynamic> json) {
    return ComplianceCheck._(
      valid: json['valid'] as bool? ?? false,
      reason: json['reason'] as String?,
    );
  }
}