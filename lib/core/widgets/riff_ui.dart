import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_record.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Building blocks of the redesign, shared by every screen that has moved to it.

/// A pill that filters or picks: inverted when it is on.
class RiffChip extends StatelessWidget {
  const RiffChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// The drawing beside a genre or instrument.
  final MusicIcons? icon;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.text : p.surface,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: icon == null
                ? EdgeInsets.symmetric(horizontal: 15.w, vertical: 9.h)
                : EdgeInsetsDirectional.fromSTEB(5.w, 5.h, 14.w, 5.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final icon?) ...[
                  Container(
                    width: 28.r,
                    height: 28.r,
                    padding: EdgeInsets.all(4.r),
                    decoration: BoxDecoration(
                      color: icon.color,
                      shape: BoxShape.circle,
                    ),
                    child: MusicIcon(icon),
                  ),
                  SizedBox(width: 8.w),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: RiffText.s14.strong.copyWith(
                      color: selected ? p.background : p.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A person or group: their photo, or their record when they have none.
class RiffAvatar extends StatelessWidget {
  const RiffAvatar({
    super.key,
    required this.seed,
    this.imageUrl,
    this.image,
    this.size = 40,
    this.isGroup = false,
    this.isOnline = false,
  });

  /// Picks the stand-in record. Use the id, which never changes.
  final String seed;
  final String? imageUrl;

  /// Shown ahead of [imageUrl], for a photo that is still uploading.
  final ImageProvider? image;
  final double size;
  final bool isGroup;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final url = MediaUrl.resolve(imageUrl);
    final standIn = isGroup
        // A crate rather than one record: two, overlapping.
        ? _GroupRecords(seed: seed)
        : RiffRecord.of(seed);
    final picture = ClipOval(
      child: SizedBox.square(
        dimension: size.r,
        child: image != null
            ? Image(image: image!, fit: BoxFit.cover)
            : url == null
            ? standIn
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => standIn,
                errorWidget: (_, __, ___) => standIn,
              ),
      ),
    );
    if (!isOnline) return ExcludeSemantics(child: picture);

    final dot = size >= 50 ? 14.r : 12.r;
    return ExcludeSemantics(
      child: Stack(
        children: [
          picture,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: RiffPalette.accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: RiffPalette.of(context).background,
                  width: 2.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupRecords extends StatelessWidget {
  const _GroupRecords({required this.seed});

  final String seed;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: RiffPalette.of(context).raised,
    child: Stack(
      children: [
        Align(
          alignment: const AlignmentDirectional(.75, -.55),
          child: FractionallySizedBox(
            widthFactor: .58,
            heightFactor: .58,
            child: RiffRecord.of('$seed-b'),
          ),
        ),
        Align(
          alignment: const AlignmentDirectional(-.75, .55),
          child: FractionallySizedBox(
            widthFactor: .62,
            heightFactor: .62,
            child: RiffRecord.of(seed),
          ),
        ),
      ],
    ),
  );
}

class RiffSpinner extends StatelessWidget {
  const RiffSpinner({super.key, this.size = 28, this.color, this.value});

  final double size;
  final Color? color;
  final double? value;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size.r,
    child: CircularProgressIndicator(
      value: value,
      strokeWidth: size < 20 ? 1.75 : 2.25,
      strokeCap: StrokeCap.round,
      color: color ?? RiffPalette.of(context).accentText,
    ),
  );
}

enum RiffButtonKind { primary, quiet, danger }

/// A pill button. [small] is the 36-high one that sits inside rows and bars.
class RiffButton extends StatelessWidget {
  const RiffButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = RiffButtonKind.primary,
    this.small = false,
    this.loading = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final RiffButtonKind kind;
  final bool small;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final enabled = onPressed != null || loading;
    final (background, foreground) = !enabled
        ? (p.raised, p.muted)
        : switch (kind) {
            RiffButtonKind.primary => (RiffPalette.accent, RiffPalette.ink),
            RiffButtonKind.quiet => (p.raised, p.text),
            RiffButtonKind.danger => (RiffPalette.danger, RiffPalette.ink),
          };
    final height = small ? 38.r : 54.r;

    return Semantics(
      button: true,
      enabled: onPressed != null && !loading,
      label: loading ? label : null,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(height / 2),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: loading ? null : onPressed,
          child: Container(
            // A minimum rather than a fixed height, so large system text grows
            // the button instead of being cut off by it.
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: loading
                  ? RiffSpinner(size: small ? 18 : 22, color: foreground)
                  : Text(
                      label,
                      textAlign: TextAlign.center,
                      style: (small ? RiffText.labelSmall : RiffText.label)
                          .copyWith(color: foreground),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round 44-unit icon button, as used either side of the message field.
class RiffRoundButton extends StatelessWidget {
  const RiffRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.color,
  });

  final RiffIcons icon;
  final String label;
  final VoidCallback? onPressed;

  /// The accent: the one main action. Otherwise it matches the field.
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Opacity(
      opacity: onPressed == null ? .35 : 1,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label,
        child: Material(
          color: filled ? RiffPalette.accent : p.raised,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: 44.r,
              child: Center(
                child: RiffIcon(
                  icon,
                  size: 24.r,
                  color: color ?? (filled ? RiffPalette.ink : p.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The app bar: the title starts beside a round back button, with no line
/// under it.
class RiffAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RiffAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions = const [],
    this.large = false,
    this.height = 60,
  }) : assert(title != null || titleWidget != null);

  final String? title;
  final Widget? titleWidget;
  final List<Widget> actions;

  /// A tab's own title, in the larger heading.
  final bool large;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final canPop = Navigator.of(context).canPop();
    return AppBar(
      toolbarHeight: height,
      backgroundColor: p.background,
      foregroundColor: p.text,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leadingWidth: 64,
      titleSpacing: canPop ? 4 : 16,
      leading: canPop
          ? Center(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
                style: IconButton.styleFrom(backgroundColor: p.surface),
                icon: RiffIcon(RiffIcons.back, size: 22, color: p.text),
              ),
            )
          : null,
      title:
          titleWidget ??
          Text(
            title!,
            style: (large ? RiffText.s24 : RiffText.s18).copyWith(
              color: p.text,
            ),
          ),
      actions: [...actions, const SizedBox(width: 8)],
    );
  }
}

/// The pill-shaped search field.
class RiffSearchField extends StatelessWidget {
  const RiffSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    OutlineInputBorder border([Color? color]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: 1.5),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      // Names are what gets searched, and the phone "corrects" them.
      autocorrect: false,
      style: RiffText.s15.copyWith(color: p.text),
      cursorColor: p.accentText,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: RiffText.s15.copyWith(color: p.muted),
        filled: true,
        fillColor: p.surface,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 13.h),
        prefixIconConstraints: BoxConstraints(minWidth: 46.w),
        prefixIcon: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: RiffIcon(RiffIcons.search, size: 20.r, color: p.muted),
        ),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                  icon: RiffIcon(RiffIcons.close, size: 18.r, color: p.muted),
                ),
        ),
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(p.accentText),
      ),
    );
  }
}

/// A labelled text field, with room under it for a problem or a note.
class RiffField extends StatefulWidget {
  const RiffField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.note,
    this.success = false,
    this.suffix,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.onRaised = false,
    this.password = false,
    this.latin = false,
    this.enabled = true,
    this.capitalization = TextCapitalization.sentences,
    this.keyboardType,
    this.action,
    this.autofill,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;

  /// Shown under the field when there is no [error].
  final String? note;

  /// Marks [note] as good news.
  final bool success;
  final Widget? suffix;
  final int minLines;
  final int maxLines;
  final int? maxLength;

  /// Set inside a sheet, where the field's usual colour is the sheet's own.
  final bool onRaised;

  /// Hides what is typed, with a button to show it.
  final bool password;

  /// An email, username or password: left to right in any language, and never
  /// corrected or capitalised.
  final bool latin;
  final bool enabled;
  final TextCapitalization capitalization;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final Iterable<String>? autofill;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<RiffField> createState() => _RiffFieldState();
}

class _RiffFieldState extends State<RiffField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final w = widget;
    final latin = w.latin || w.password;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    OutlineInputBorder border([Color? color]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: 1.5),
    );
    final suffix = w.password
        // Out of the focus order, so the keyboard's Next goes to the next
        // field rather than stopping here and closing the keyboard.
        ? ExcludeFocus(
            child: IconButton(
              tooltip: _hidden
                  ? S.of(context).showPassword
                  : S.of(context).hidePassword,
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: RiffIcon(
                _hidden ? RiffIcons.eye : RiffIcons.eyeOff,
                size: 20.r,
                color: p.muted,
              ),
            ),
          )
        : w.suffix == null
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Align(widthFactor: 1, heightFactor: 1, child: w.suffix),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            w.label,
            style: RiffText.s14.strong.copyWith(color: p.text),
          ),
        ),
        SizedBox(height: 8.h),
        Semantics(
          label: w.label,
          child: TextField(
            controller: w.controller,
            enabled: w.enabled,
            obscureText: w.password && _hidden,
            onChanged: w.onChanged,
            onSubmitted: w.onSubmitted,
            keyboardType: w.keyboardType,
            textInputAction: w.action,
            autofillHints: w.autofill,
            minLines: w.password ? null : w.minLines,
            maxLines: w.maxLines,
            maxLength: w.maxLength,
            autocorrect: !latin,
            enableSuggestions: !latin,
            textDirection: latin ? TextDirection.ltr : null,
            textAlign: latin && rtl ? TextAlign.right : TextAlign.start,
            textCapitalization: latin
                ? TextCapitalization.none
                : w.capitalization,
            style: RiffText.s15.copyWith(color: w.enabled ? p.text : p.muted),
            cursorColor: p.accentText,
            decoration: InputDecoration(
              hintText: w.hint,
              hintTextDirection: Directionality.of(context),
              hintStyle: RiffText.s15.copyWith(color: p.muted),
              counterText: '',
              filled: true,
              fillColor: w.onRaised ? p.raised : p.surface,
              isDense: true,
              suffixIcon: suffix,
              suffixIconConstraints: const BoxConstraints(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              border: border(),
              disabledBorder: border(),
              enabledBorder: border(
                w.error == null ? null : RiffPalette.danger,
              ),
              focusedBorder: border(
                w.error == null ? p.accentText : RiffPalette.danger,
              ),
            ),
          ),
        ),
        if (w.error != null || w.note != null)
          Padding(
            padding: EdgeInsets.only(top: 7.h),
            child: Row(
              children: [
                if (w.error != null || w.success) ...[
                  RiffIcon(
                    w.error != null ? RiffIcons.warn : RiffIcons.check,
                    size: 16.r,
                    color: w.error != null ? p.error : p.accentText,
                  ),
                  SizedBox(width: 6.w),
                ],
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      w.error ?? w.note!,
                      style: RiffText.s13.copyWith(
                        color: w.error != null
                            ? p.error
                            : w.success
                            ? p.accentText
                            : p.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A form: fields that scroll, and the one main action held at the bottom.
class RiffFormPage extends StatelessWidget {
  const RiffFormPage({
    super.key,
    required this.title,
    required this.children,
    required this.action,
  });

  final String title;
  final List<Widget> children;
  final Widget action;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RiffPalette.of(context).background,
    appBar: RiffAppBar(title: title),
    body: RiffColumn(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
              child: SizedBox(width: double.infinity, child: action),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One line of a settings screen or menu.
class RiffTile extends StatelessWidget {
  const RiffTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final RiffIcons icon;
  final String title;
  final String? subtitle;

  /// Defaults to an arrow when the tile can be tapped.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final color = destructive ? p.error : p.text;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null && trailing == null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
            child: Row(
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: destructive
                        ? RiffPalette.danger.withValues(alpha: .16)
                        : p.raised,
                    shape: BoxShape.circle,
                  ),
                  child: RiffIcon(icon, size: 21.r, color: color),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: RiffText.label.copyWith(color: color)),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: RiffText.s13.copyWith(color: p.muted),
                        ),
                    ],
                  ),
                ),
                if (trailing != null || onTap != null) ...[
                  SizedBox(width: 12.w),
                  trailing ??
                      RiffIcon(RiffIcons.next, size: 18.r, color: p.muted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An on/off switch.
class RiffSwitch extends StatelessWidget {
  const RiffSwitch({super.key, required this.value, required this.onChanged});

  final bool value;

  /// Null disables it.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: RiffPalette.ink,
      activeTrackColor: RiffPalette.accent,
      inactiveThumbColor: p.muted,
      inactiveTrackColor: p.raised,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

/// A heading above a group of rows.
class RiffSectionLabel extends StatelessWidget {
  const RiffSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 22.h, 16.w, 8.h),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: RiffText.s18.copyWith(
          fontSize: 17,
          color: RiffPalette.of(context).text,
        ),
      ),
    ),
  );
}

/// A person in a list.
class RiffPersonRow extends StatelessWidget {
  const RiffPersonRow({
    super.key,
    required this.seed,
    required this.name,
    this.subtitle,
    this.imageUrl,
    this.trailing,
    this.onTap,
  });

  final String seed;
  final String name;
  final String? subtitle;
  final String? imageUrl;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            RiffAvatar(seed: seed, imageUrl: imageUrl, size: 50),
            SizedBox(width: 13.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RiffText.label.copyWith(color: p.text),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      // In Arabic the @ would otherwise land after the name.
                      textDirection: subtitle!.startsWith('@')
                          ? TextDirection.ltr
                          : null,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RiffText.s13.copyWith(color: p.muted),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[SizedBox(width: 10.w), trailing!],
          ],
        ),
      ),
    );
  }
}

/// Nothing to show, and why. Also used for a failure, with [onAction] to retry.
class RiffEmptyState extends StatelessWidget {
  const RiffEmptyState({
    super.key,
    required this.art,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final RiffArt art;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    // Scrolls because the keyboard can leave less room than the picture needs.
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 176.r,
                child: RiffRecord(
                  art: art,
                  child: MusicIcon(art.icon, size: 48),
                ),
              ),
            ),
            SizedBox(height: 26.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: RiffText.s24.copyWith(color: p.text),
            ),
            if (body != null) ...[
              SizedBox(height: 9.h),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: RiffText.s15.copyWith(color: p.muted),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: 22.h),
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: 160.w),
                child: RiffButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A still grey block where content is about to be.
class RiffSkeleton extends StatelessWidget {
  const RiffSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width.w,
    height: height.r,
    decoration: BoxDecoration(
      color: RiffPalette.of(context).raised,
      borderRadius: BorderRadius.circular(radius.r),
    ),
  );
}

/// One line in a [showRiffSheet] menu.
class RiffSheetOption extends StatelessWidget {
  const RiffSheetOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final RiffIcons icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final color = destructive ? p.error : p.text;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
          child: Row(
            children: [
              RiffIcon(icon, size: 23.r, color: color),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  label,
                  style: RiffText.label.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pick one of several. [options] maps each value to what the reader sees.
class RiffChoices extends StatelessWidget {
  const RiffChoices({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<String, String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Column(
      children: [
        for (final MapEntry(key: value, value: label) in options.entries)
          Semantics(
            inMutuallyExclusiveGroup: true,
            checked: value == selected,
            child: InkWell(
              onTap: () => onSelected(value),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 11.h),
                child: Row(
                  children: [
                    Container(
                      width: 24.r,
                      height: 24.r,
                      padding: EdgeInsets.all(4.5.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: value == selected ? p.accentText : p.muted,
                          width: 1.5,
                        ),
                      ),
                      child: value == selected
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                color: p.accentText,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Text(
                        label,
                        style: RiffText.s15.copyWith(color: p.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A [RiffPersonRow]'s picture and two lines while they load.
class RiffPersonSkeleton extends StatelessWidget {
  const RiffPersonSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const RiffSkeleton(width: 48, height: 48, radius: 24),
      SizedBox(width: 13.w),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RiffSkeleton(width: 130, height: 13),
          SizedBox(height: 9),
          RiffSkeleton(width: 90, height: 11),
        ],
      ),
    ],
  );
}

/// A bottom sheet with the redesign's handle, corners and scrim. Lifts itself
/// above the keyboard, and scrolls if it is taller than the room it has.
Future<T?> showRiffSheet<T>(
  BuildContext context, {
  required List<Widget> Function(BuildContext) children,
}) {
  final p = RiffPalette.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.surface,
    barrierColor: RiffPalette.scrim,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(top: 10.h, bottom: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4,
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: p.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              ...children(context),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Asks before going ahead. True only on [confirmLabel], which is red unless
/// [destructive] is off.
Future<bool> showRiffConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final p = RiffPalette.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: RiffPalette.scrim,
    builder: (context) => Dialog(
      backgroundColor: p.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 440),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 18.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: RiffText.s18.copyWith(color: p.text)),
            SizedBox(height: 8.h),
            Text(body, style: RiffText.s15.copyWith(color: p.muted)),
            SizedBox(height: 22.h),
            Row(
              children: [
                Expanded(
                  child: RiffButton(
                    label: cancelLabel,
                    kind: RiffButtonKind.quiet,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: RiffButton(
                    label: confirmLabel,
                    kind: destructive
                        ? RiffButtonKind.danger
                        : RiffButtonKind.primary,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}

/// A short message at the bottom, in inverted colours.
void showRiffSnack(
  BuildContext context,
  String message, {
  RiffIcons icon = RiffIcons.warn,
}) {
  final p = RiffPalette.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: p.text,
        margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        content: Row(
          children: [
            RiffIcon(icon, size: 20.r, color: p.background),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                message,
                style: RiffText.s14.strong.copyWith(color: p.background),
              ),
            ),
          ],
        ),
      ),
    );
}
