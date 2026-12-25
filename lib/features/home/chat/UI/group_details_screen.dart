// ignore_for_file: use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/chat/UI/widgets/group_photo.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/utils/media_limits.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class GroupDetailsScreen extends StatefulWidget {
  final Conversation conversation;
  const GroupDetailsScreen({super.key, required this.conversation});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  late Conversation _conv;
  bool _uploadingPhoto = false;
  String? _myId;
  File? _localImage; // shown immediately before server confirms

  @override
  void initState() {
    super.initState();
    _conv = widget.conversation;
    _loadMyId();
  }

  Future<void> _loadMyId() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String? ??
        '';
    if (mounted) setState(() => _myId = id);
  }

  bool get _isAdmin =>
      _myId != null &&
      _conv.participants.any((p) => p.userId == _myId && p.role == 'admin');

  Future<void> _showEditSheet() async {
    final updated = await showRiffSheet<Conversation>(
      context,
      children: (_) => [
        _EditGroupSheet(
          conversationId: _conv.id,
          initialName: _conv.name ?? '',
          initialDescription: _conv.description ?? '',
        ),
      ],
    );

    if (updated != null && mounted) {
      setState(() => _conv = updated);
    }
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: kMaxImageDimension,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _localImage = File(picked.path);
      _uploadingPhoto = true;
    });

    try {
      // Upload and PATCH are one operation, and both belong behind the data
      // layer. This State class used to build the FormData, call getIt<Dio>()
      // itself and dig the URL out of the response map.
      final updated = await getIt<ChatsListCubit>().updateGroupPhoto(
        _conv.id,
        picked.path,
        picked.name,
      );
      if (updated == null) throw StateError('group photo upload failed');

      if (mounted) {
        setState(() {
          _conv = updated;
          _localImage = null;
          _uploadingPhoto = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _localImage = null;
          _uploadingPhoto = false;
        });
        showRiffSnack(context, S.of(context).groupPhotoFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final description = _conv.description ?? '';
    final members = [
      ..._conv.participants.where((m) => m.role == 'admin'),
      ..._conv.participants.where((m) => m.role != 'admin'),
    ];

    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(
        title: s.groupDetailsTitle,
        actions: [
          if (_isAdmin)
            IconButton(
              tooltip: s.editGroupTitle,
              icon: const RiffIcon(RiffIcons.edit),
              onPressed: _showEditSheet,
            ),
        ],
      ),
      body: RiffColumn(
        child: ListView(
          padding: EdgeInsets.only(
            top: 22.h,
            bottom: 24.h + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Center(
              child: GroupPhoto(
                exists: true,
                image: _localImage == null ? null : FileImage(_localImage!),
                imageUrl: _conv.imageUrl,
                isUploading: _uploadingPhoto,
                onTap: _isAdmin ? _pickAndUpload : null,
              ),
            ),
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                _conv.name ?? '',
                textAlign: TextAlign.center,
                style: RiffText.s24.copyWith(color: p.text),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              s.groupMemberCount(members.length),
              textAlign: TextAlign.center,
              style: RiffText.s14.copyWith(color: p.muted),
            ),
            RiffSectionLabel(s.groupDescriptionLabel),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                description.isEmpty ? s.groupNoDescription : description,
                style: RiffText.s15.copyWith(
                  color: description.isEmpty ? p.muted : p.text,
                ),
              ),
            ),
            RiffSectionLabel(s.groupMembersSection),
            for (final member in members) _MemberTile(participant: member),
          ],
        ),
      ),
    );
  }
}

// ── Edit group bottom sheet ──────────────────────────────────────────────────
// Owns its own TextEditingControllers so they are disposed with the widget,
// not while the dismiss animation is still running (which caused the crash).
class _EditGroupSheet extends StatefulWidget {
  final String conversationId;
  final String initialName;
  final String initialDescription;

  const _EditGroupSheet({
    required this.conversationId,
    required this.initialName,
    required this.initialDescription,
  });

  @override
  State<_EditGroupSheet> createState() => _EditGroupSheetState();
}

class _EditGroupSheetState extends State<_EditGroupSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  bool _saving = false;

  /// Said inside the sheet: a snackbar would open underneath it.
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _descCtrl = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      // Through the cubit so the conversations list is updated too: popping
      // with the new name left that list showing the old one until the next
      // full refresh. Resolved from GetIt rather than the widget tree because
      // this screen is pushed on a bare MaterialPageRoute with no provider
      // above it — `context.read` would throw. The cubit is an app-scoped
      // singleton, so both reach the same instance.
      final updated = await getIt<ChatsListCubit>().updateGroup(
        widget.conversationId,
        name: name,
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
      );
      if (!mounted) return;
      if (updated != null) {
        Navigator.pop(context, updated);
      } else {
        setState(() => _saving = false);
        setState(() => _failed = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        setState(() => _failed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.editGroupTitle, style: RiffText.s18.copyWith(color: p.text)),
          SizedBox(height: 18.h),
          RiffField(
            label: s.groupNameHint,
            controller: _nameCtrl,
            onRaised: true,
            // Rebuilds so Save follows whether there is a name to save.
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.groupDescriptionLabel,
            controller: _descCtrl,
            onRaised: true,
            maxLines: 4,
          ),
          SizedBox(height: 18.h),
          if (_failed)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  s.failedToUpdateGroup,
                  style: RiffText.s13.copyWith(color: p.error),
                ),
              ),
            ),
          RiffButton(
            label: s.saveChangesBtn,
            loading: _saving,
            onPressed: _nameCtrl.text.trim().isEmpty ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final ChatParticipant participant;
  const _MemberTile({required this.participant});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final username = participant.username;
    final name = participant.fullName ?? username ?? '';
    return RiffPersonRow(
      seed: participant.userId,
      imageUrl: participant.profileImageUrl,
      name: name,
      subtitle: username == null || username == name ? null : '@$username',
      trailing: participant.role != 'admin'
          ? null
          : Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: p.raised,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                S.of(context).groupAdminBadge,
                style: RiffText.s12.copyWith(color: p.accentText),
              ),
            ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserProfileScreen(userId: participant.userId),
        ),
      ),
    );
  }
}
