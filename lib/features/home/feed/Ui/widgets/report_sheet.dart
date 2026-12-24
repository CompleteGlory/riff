import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/repos/report_repo.dart';
import 'package:riff/features/home/feed/logic/cubit/report/report_cubit.dart';
import 'package:riff/features/home/feed/logic/cubit/report/report_state.dart';
import 'package:riff/generated/l10n.dart';

export 'package:riff/features/home/feed/logic/cubit/report/report_cubit.dart'
    show ReportTarget;

/// Reports a post, a comment or an account to the moderators.
void showReportSheet(
  BuildContext context, {
  required ReportTarget target,
  required String id,
}) => showRiffSheet<void>(
  context,
  children: (_) => [
    BlocProvider(
      create: (_) => ReportCubit(getIt<ReportRepo>()),
      child: _ReportForm(target: target, id: id, screen: context),
    ),
  ],
);

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    required this.target,
    required this.id,
    required this.screen,
  });

  final ReportTarget target;
  final String id;

  /// What the sheet was opened from, which outlives it and says thank you.
  final BuildContext screen;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _details = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final isAccount = widget.target == ReportTarget.account;
    return BlocConsumer<ReportCubit, ReportState>(
      listener: (context, state) {
        if (state is! ReportSuccess) return;
        Navigator.pop(context);
        if (!widget.screen.mounted) return;
        showRiffSnack(
          widget.screen,
          s.reportSubmittedThankYou,
          icon: RiffIcons.check,
        );
      },
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
            child: Text(switch (widget.target) {
              ReportTarget.post => s.whyReportingPost,
              ReportTarget.comment => s.whyReportingComment,
              ReportTarget.account => s.whyReportingAccount,
            }, style: RiffText.s18.copyWith(color: p.text)),
          ),
          RiffChoices(
            // The keys are what the moderators read, so they stay in English.
            options: {
              'Spam or misleading': s.spamOrMisleading,
              'Hate speech or discrimination': s.hateSpeechOrDiscrimination,
              'Violence or dangerous content': s.violenceOrDangerous,
              'Nudity or sexual content': s.nudityOrSexual,
              'Harassment or bullying': s.harassmentOrBullying,
              if (isAccount)
                'Impersonation': s.impersonation
              else
                'False information': s.falseInformation,
              'Intellectual property violation':
                  s.intellectualPropertyViolation,
              'Other': s.otherReason,
            },
            selected: _reason,
            onSelected: (reason) => setState(() => _reason = reason),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RiffField(
                  label: s.additionalDetails,
                  hint: s.tellUsMoreAboutIssue,
                  controller: _details,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 500,
                  onRaised: true,
                  capitalization: TextCapitalization.sentences,
                ),
                SizedBox(height: 10.h),
                Text(
                  state is ReportFailure
                      ? s.failedToSubmitReport
                      : s.yourReportIsAnonymous,
                  style: RiffText.s13.copyWith(
                    color: state is ReportFailure ? p.error : p.muted,
                  ),
                ),
                SizedBox(height: 14.h),
                RiffButton(
                  label: s.submitReportBtn,
                  loading: state is ReportLoading,
                  onPressed: _reason == null
                      ? null
                      : () => context.read<ReportCubit>().report(
                          widget.target,
                          widget.id,
                          reason: _reason!,
                          details: _details.text.trim(),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
