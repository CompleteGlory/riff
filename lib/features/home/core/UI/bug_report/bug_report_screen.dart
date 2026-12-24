import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/bug_report/bug_report_cubit.dart';
import 'package:riff/features/home/core/logic/bug_report/bug_report_state.dart';
import 'package:riff/generated/l10n.dart';

class BugReportScreen extends StatefulWidget {
  const BugReportScreen({super.key});

  @override
  State<BugReportScreen> createState() => _BugReportScreenState();
}

class _BugReportScreenState extends State<BugReportScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _stepsController = TextEditingController();
  String _severity = 'Medium';

  bool _submitted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    final title = _titleController.text.trim();
    final description = _descController.text.trim();
    if (title.isEmpty || description.isEmpty) return;
    context.read<BugReportCubit>().submit(
      title: title,
      description: description,
      stepsToReproduce: _stepsController.text.trim(),
      severity: _severity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    String? missing(TextEditingController field, String message) =>
        _submitted && field.text.trim().isEmpty ? message : null;

    return BlocConsumer<BugReportCubit, BugReportState>(
      listener: (context, state) {
        if (state is BugReportSuccess) {
          showRiffSnack(context, s.bugReportSubmitted, icon: RiffIcons.check);
          Navigator.pop(context);
        } else if (state is BugReportFailure) {
          showRiffSnack(context, s.failedToSubmit);
        }
      },
      builder: (context, state) => RiffFormPage(
        title: s.reportABugTitle,
        action: RiffButton(
          label: s.submitBugReportBtn,
          loading: state is BugReportLoading,
          onPressed: _submit,
        ),
        children: [
          RiffField(
            label: s.bugTitleLabel,
            hint: s.shortSummaryOfBug,
            controller: _titleController,
            minLines: 1,
            maxLines: 1,
            error: missing(_titleController, s.pleaseAddTitle),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.whatHappened,
            hint: s.describeBugInDetail,
            controller: _descController,
            minLines: 4,
            maxLines: 8,
            maxLength: 1000,
            error: missing(_descController, s.pleaseDescribeBug),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.stepsToReproduce,
            hint: s.stepsHint,
            controller: _stepsController,
            minLines: 3,
            maxLines: 8,
          ),
          SizedBox(height: 18.h),
          Text(s.severityLabel, style: RiffText.s14.copyWith(color: p.text)),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              // The first of each pair is what the team reads, in English.
              for (final (value, label) in [
                ('Low', s.lowSeverity),
                ('Medium', s.mediumSeverity),
                ('High', s.highSeverity),
                ('Critical', s.criticalSeverity),
              ])
                RiffChip(
                  label: label,
                  selected: _severity == value,
                  onTap: () => setState(() => _severity = value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
