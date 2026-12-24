import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/feature_request/feature_request_cubit.dart';
import 'package:riff/features/home/core/logic/feature_request/feature_request_state.dart';
import 'package:riff/generated/l10n.dart';

class FeatureRequestScreen extends StatefulWidget {
  const FeatureRequestScreen({super.key});

  @override
  State<FeatureRequestScreen> createState() => _FeatureRequestScreenState();
}

class _FeatureRequestScreenState extends State<FeatureRequestScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _whyController = TextEditingController();

  bool _submitted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _whyController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    final title = _titleController.text.trim();
    final description = _descController.text.trim();
    if (title.isEmpty || description.isEmpty) return;
    context.read<FeatureRequestCubit>().submit(
      title: title,
      description: description,
      motivation: _whyController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    String? missing(TextEditingController field, String message) =>
        _submitted && field.text.trim().isEmpty ? message : null;

    return BlocConsumer<FeatureRequestCubit, FeatureRequestState>(
      listener: (context, state) {
        if (state is FeatureRequestSuccess) {
          showRiffSnack(
            context,
            s.featureRequestSubmitted,
            icon: RiffIcons.check,
          );
          Navigator.pop(context);
        } else if (state is FeatureRequestFailure) {
          showRiffSnack(context, s.failedToSubmit);
        }
      },
      builder: (context, state) => RiffFormPage(
        title: s.featureRequestTitle,
        action: RiffButton(
          label: s.submitRequestBtn,
          loading: state is FeatureRequestLoading,
          onPressed: _submit,
        ),
        children: [
          Text(
            s.shareYourIdeaWithRiff,
            style: RiffText.s15.copyWith(color: p.muted),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.featureTitleLabel,
            hint: s.pleaseDescribeFeatureHint,
            controller: _titleController,
            minLines: 1,
            maxLines: 1,
            error: missing(_titleController, s.pleaseAddTitle),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.describeTheFeature,
            hint: s.whatShouldItDo,
            controller: _descController,
            minLines: 5,
            maxLines: 9,
            maxLength: 1000,
            error: missing(_descController, s.pleaseDescribeFeature),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.whyWouldBeUseful,
            hint: s.whoBenefitAndHow,
            controller: _whyController,
            minLines: 3,
            maxLines: 8,
          ),
        ],
      ),
    );
  }
}
