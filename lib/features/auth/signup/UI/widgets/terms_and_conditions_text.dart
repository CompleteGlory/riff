import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_cubit.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';

/// Checkbox + "I have read and agree to the Privacy Policy" text.
/// Stores acceptance in [SignupCubit.privacyAccepted] so [SignupScreen]
/// can gate the submit button without extra state management.
class TermsAndConditionsText extends StatefulWidget {
  const TermsAndConditionsText({super.key});

  @override
  State<TermsAndConditionsText> createState() => _TermsAndConditionsTextState();
}

class _TermsAndConditionsTextState extends State<TermsAndConditionsText> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignupCubit>();
    return PolicyCheckbox(
      value: cubit.privacyAccepted,
      onChanged: (value) => setState(() => cubit.privacyAccepted = value),
      onOpenPolicy: () => Navigator.pushNamed(context, Routes.privacyPolicy),
    );
  }
}
