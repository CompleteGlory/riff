// ignore_for_file: use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/chat/UI/widgets/group_photo.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/user_search_cubit.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/utils/media_limits.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  /// Owned by the State, not created inside `build`.
  ///
  /// A `BlocProvider` created in `build` sits *below* this element, and
  /// `context.read` walks upward — so a State method reading it that way finds
  /// nothing and throws on the first keystroke. Holding it here and handing it
  /// down with `BlocProvider.value` gives both the State and the subtree the
  /// same instance.
  late final UserSearchCubit _userSearch = getIt<UserSearchCubit>();

  final List<SearchUser> _selected = [];
  bool _creating = false;

  /// Set by a tap on Create with the name empty, cleared by typing one.
  bool _nameMissing = false;

  File? _groupImage;
  bool _uploadingImage = false;
  String? _uploadedImageUrl;

  @override
  void dispose() {
    _userSearch.close();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickGroupPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: kMaxImageDimension,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _groupImage = File(picked.path);
      _uploadingImage = true;
      _uploadedImageUrl = null;
    });

    try {
      // The group does not exist yet, so this is the upload alone — but it
      // is still a network call with a payload to parse, which is the data
      // layer's job, not a widget's.
      final url = await getIt<ChatsListCubit>().uploadGroupPhoto(
        picked.path,
        picked.name,
      );
      if (url == null) throw StateError('group photo upload failed');
      // Backing out of group creation while the photo uploads disposes this
      // screen; the upload itself is already done and nothing here needs to
      // survive it.
      if (!mounted) return;
      setState(() {
        _uploadedImageUrl = url;
        _uploadingImage = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadingImage = false;
        // Drop the preview too: leaving it up says the group will have a photo
        // that never reached the server.
        _groupImage = null;
      });
      showRiffSnack(context, S.of(context).groupPhotoFailed);
    }
  }

  Future<void> _search(String q) async {
    // Debounce, request and result-ordering live on the cubit — this was
    // the second copy of the same logic, and it did not even debounce.
    _userSearch.search(q);
  }

  void _toggle(SearchUser user) {
    setState(() {
      if (_selected.any((u) => u.id == user.id)) {
        _selected.removeWhere((u) => u.id == user.id);
      } else {
        _selected.add(user);
      }
    });
  }

  bool _isSelected(String id) => _selected.any((u) => u.id == id);

  Future<void> _create() async {
    final s = S.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    if (_selected.isEmpty) {
      showRiffSnack(context, s.groupMemberRequired);
      return;
    }
    setState(() => _creating = true);
    try {
      // One call: the cubit creates the group and puts it at the top of its
      // own list, so the two halves cannot disagree.
      final conv = await context.read<ChatsListCubit>().createGroup(
        name: name,
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        imageUrl: _uploadedImageUrl,
        memberIds: _selected.map((u) => u.id).toList(),
      );
      if (!mounted) return;
      if (conv != null) {
        Navigator.pop(context);
      } else {
        setState(() => _creating = false);
        showRiffSnack(context, s.groupCreateFailed);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _creating = false);
      showRiffSnack(context, s.groupCreateFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    // This screen's own search field, so its own cubit — a factory, not a
    // singleton, or the chat list's field and this one would clear each other.
    return BlocProvider<UserSearchCubit>.value(
      value: _userSearch,
      child: Builder(builder: _buildBody),
    );
  }

  Widget _buildBody(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final search = context.watch<UserSearchCubit>().state;
    final query = _searchCtrl.text.trim();

    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(
        title: s.newGroupTitle,
        actions: [
          Center(
            child: RiffButton(
              label: s.createGroupBtn,
              small: true,
              loading: _creating,
              // Waits for the photo: creating now would leave it behind.
              onPressed: _uploadingImage ? null : _create,
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      // One scroll view, so the keyboard can't squeeze the results to nothing.
      body: RiffColumn(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 22.h, 16.w, 0),
              sliver: SliverList.list(
                children: [
                  Center(
                    child: GroupPhoto(
                      image: _groupImage == null
                          ? null
                          : FileImage(_groupImage!),
                      isUploading: _uploadingImage,
                      onTap: _pickGroupPhoto,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  RiffField(
                    label: s.groupNameHint,
                    controller: _nameCtrl,
                    error: _nameMissing ? s.groupNameRequired : null,
                    onChanged: (_) {
                      if (_nameMissing) setState(() => _nameMissing = false);
                    },
                  ),
                  SizedBox(height: 18.h),
                  RiffField(
                    label: s.groupDescriptionHint,
                    controller: _descCtrl,
                    maxLines: 3,
                  ),
                  SizedBox(height: 18.h),
                  RiffSearchField(
                    controller: _searchCtrl,
                    hint: s.searchUsersHint,
                    onChanged: _search,
                  ),
                  SizedBox(height: 12.h),
                  if (_selected.isNotEmpty)
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final user in _selected)
                          _MemberChip(
                            user: user,
                            onRemove: () => _toggle(user),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            if (search.isSearching && search.results.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40.r),
                  child: const Center(child: RiffSpinner()),
                ),
              )
            else if (query.isNotEmpty && search.results.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40.r),
                  child: Column(
                    children: [
                      RiffIcon(RiffIcons.search, size: 30.r, color: p.muted),
                      SizedBox(height: 10.h),
                      Text(
                        s.noResultsForQuery(query),
                        textAlign: TextAlign.center,
                        style: RiffText.s15.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: search.results.length,
                itemBuilder: (_, i) {
                  final user = search.results[i];
                  final selected = _isSelected(user.id);
                  return Semantics(
                    selected: selected,
                    child: RiffPersonRow(
                      seed: user.id,
                      imageUrl: user.profileImageUrl,
                      name: user.fullName.isEmpty
                          ? user.username
                          : user.fullName,
                      subtitle: '@${user.username}',
                      trailing: _Tick(on: selected),
                      onTap: () => _toggle(user),
                    ),
                  );
                },
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 24.h + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 26.r,
    height: 26.r,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? RiffPalette.accent : null,
      border: on
          ? null
          : Border.all(color: RiffPalette.of(context).muted, width: 1.5),
    ),
    child: on
        ? RiffIcon(RiffIcons.check, size: 16.r, color: RiffPalette.ink)
        : null,
  );
}

/// Someone already picked. Tapping the chip takes them out again.
class _MemberChip extends StatelessWidget {
  const _MemberChip({required this.user, required this.onRemove});

  final SearchUser user;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Semantics(
      button: true,
      hint: MaterialLocalizations.of(context).deleteButtonTooltip,
      child: Material(
        color: p.raised,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onRemove,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(4.w, 4.h, 11.w, 4.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RiffAvatar(
                  seed: user.id,
                  imageUrl: user.profileImageUrl,
                  size: 28,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    user.fullName.isEmpty
                        ? user.username
                        : user.fullName.split(' ').first,
                    overflow: TextOverflow.ellipsis,
                    style: RiffText.s14.copyWith(color: p.text),
                  ),
                ),
                SizedBox(width: 8.w),
                RiffIcon(RiffIcons.close, size: 15.r, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
