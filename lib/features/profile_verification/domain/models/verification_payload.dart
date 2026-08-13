class VerificationPayload {
  const VerificationPayload({
    required this.fullName,
    required this.lsaId,
    required this.email,
    required this.gradeLevel,
    required this.predecessorId,
  });

  final String fullName;
  final String lsaId;
  final String email;
  final String gradeLevel;
  final String predecessorId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'full_name': fullName,
        'lsa_id': lsaId,
        'email': email,
        'grade_level': gradeLevel,
        'predecessor_id': predecessorId,
      };
}