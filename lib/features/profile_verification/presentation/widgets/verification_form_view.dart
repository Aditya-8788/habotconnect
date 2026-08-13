import 'package:flutter/material.dart';

import '../../../../core/byt/byt_button.dart';
import '../../../../core/byt/byt_text_field.dart';

class VerificationFormView extends StatelessWidget {
  const VerificationFormView({
    super.key,
    required this.fullNameController,
    required this.lsaIdController,
    required this.emailController,
    required this.gradeController,
    required this.predecessorController,
    required this.onPrimaryChanged,
    required this.onSubmit,
    required this.isSubmitting,
  });

  final TextEditingController fullNameController;
  final TextEditingController lsaIdController;
  final TextEditingController emailController;
  final TextEditingController gradeController;
  final TextEditingController predecessorController;
  final ValueChanged<String> onPrimaryChanged;
  final VoidCallback onSubmit;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BytTextField(
          key: const Key('full_name_field'),
          label: 'Full name',
          controller: fullNameController,
          onChanged: onPrimaryChanged,
          textInputAction: TextInputAction.next,
          isPrimary: true,
        ),
        const SizedBox(height: 14),
        BytTextField(
          key: const Key('lsa_id_field'),
          label: 'LSA ID',
          controller: lsaIdController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        BytTextField(
          key: const Key('email_field'),
          label: 'Email',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: 14),
        BytTextField(
          key: const Key('grade_field'),
          label: 'Grade level',
          controller: gradeController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        BytTextField(
          key: const Key('predecessor_field'),
          label: 'Predecessor ID (lineage)',
          controller: predecessorController,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 22),
        BytButton(
          key: const Key('submit_button'),
          label: 'Submit for verification',
          onPressed: isSubmitting ? null : onSubmit,
          isLoading: isSubmitting,
        ),
      ],
    );
  }
}