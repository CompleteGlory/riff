import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/generated/l10n.dart';

/// Six boxes for the emailed code.
///
/// The boxes only draw what is in one real field laid over them, so a code can
/// be pasted or filled in by the phone. With a field per box, only the first
/// digit of a paste survived.
class EnterCodeFormField extends StatefulWidget {
  const EnterCodeFormField({
    super.key,
    required this.onChanged,
    this.wrong = false,
  });

  static const length = 6;

  final ValueChanged<String> onChanged;

  /// Outlines the boxes in red.
  final bool wrong;

  @override
  State<EnterCodeFormField> createState() => _EnterCodeFormFieldState();
}

class _EnterCodeFormFieldState extends State<EnterCodeFormField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Directionality(
      // Digits are typed left to right in Arabic too.
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([_controller, _focus]),
              builder: (_, _) {
                final code = _controller.text;
                return Row(
                  children: [
                    for (var i = 0; i < EnterCodeFormField.length; i++) ...[
                      if (i > 0) SizedBox(width: 8.w),
                      Expanded(
                        child: Container(
                          height: 58.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              width: 1.5,
                              color: widget.wrong
                                  ? RiffPalette.danger
                                  : _focus.hasFocus && i == code.length
                                  ? p.accentText
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            i < code.length ? code[i] : '',
                            style: RiffText.s24.copyWith(color: p.text),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: Semantics(
              label: S.of(context).enterCodeTitle,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(EnterCodeFormField.length),
                ],
                showCursor: false,
                style: const TextStyle(color: Colors.transparent),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: widget.onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
