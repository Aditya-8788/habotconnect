import '../models/verification_payload.dart';

class PayloadValidator {
  const PayloadValidator();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  List<String> validate(VerificationPayload payload) {
    final errors = <String>[];
    if (payload.fullName.trim().isEmpty) {
      errors.add('Full name is required.');
    }
    if (payload.lsaId.trim().isEmpty) {
      errors.add('LSA ID is required.');
    }
    final email = payload.email.trim();
    if (email.isEmpty) {
      errors.add('Email is required.');
    } else if (!_emailPattern.hasMatch(email)) {
      errors.add('A valid email is required.');
    }
    if (payload.gradeLevel.trim().isEmpty) {
      errors.add('Grade level is required.');
    }
    return errors;
  }
}