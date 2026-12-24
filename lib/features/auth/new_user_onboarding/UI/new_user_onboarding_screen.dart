import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/new_user_onboarding/data/repos/suggested_users_repo.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/profile/logic/cubit/profile_cubit.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/generated/l10n.dart';

/// After signing up: a profile photo, then a few people to follow.
class NewUserOnboardingScreen extends StatefulWidget {
  const NewUserOnboardingScreen({super.key});

  @override
  State<NewUserOnboardingScreen> createState() =>
      _NewUserOnboardingScreenState();
}

class _NewUserOnboardingScreenState extends State<NewUserOnboardingScreen> {
  int _step = 1;

  File? _photo;
  bool _uploading = false;

  List<SearchUser> _suggested = [];
  bool _loadingSuggested = true;

  /// The follow state of each person tapped so far.
  final _status = <String, String>{};
  final _inProgress = <String>{};

  final ProfileCubit _profileCubit = getIt<ProfileCubit>();
  final SuggestedUsersRepo _suggestedRepo = getIt<SuggestedUsersRepo>();

  @override
  void initState() {
    super.initState();
    _loadSuggested();
  }

  Future<void> _loadSuggested() async {
    final result = await _suggestedRepo.getSuggested();
    // Started from initState, so finishing onboarding before it returns
    // disposes this screen. Same shape as the feed empty state, which Sentry
    // recorded as a fatal null-check in release.
    if (!mounted) return;
    setState(() {
      result.when(success: (users) => _suggested = users, failure: (_) {});
      _loadingSuggested = false;
    });
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null && mounted) setState(() => _photo = File(file.path));
  }

  Future<void> _savePhoto() async {
    setState(() => _uploading = true);
    await _profileCubit.uploadProfileImage(_photo!);
    if (!mounted) return;
    setState(() => _uploading = false);
    if (_profileCubit.state is ProfileImageUploadFailure) {
      showRiffSnack(context, S.of(context).photoUploadFailed);
    } else {
      setState(() => _step = 2);
    }
  }

  bool _isFollowed(String id) =>
      (_status[id] ?? 'not_following') != 'not_following';

  Future<void> _toggleFollow(SearchUser user) async {
    if (!_inProgress.add(user.id)) return;
    setState(() {});
    final cubit = getIt<FollowCubit>();
    if (_isFollowed(user.id)) {
      await cubit.unfollow(user.id);
    } else {
      await cubit.follow(user.id);
    }
    // The cubit never throws: what it ended on says whether it worked.
    final after = cubit.state;
    await cubit.close();
    if (!mounted) return;
    setState(() {
      _inProgress.remove(user.id);
      if (after is FollowSuccess) _status[user.id] = after.status;
    });
  }

  void _finish() =>
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (r) => false);

  @override
  Widget build(BuildContext context) =>
      _step == 1 ? _photoStep(context) : _peopleStep(context);

  Widget _photoStep(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final photo = _photo;
    void skip() => setState(() => _step = 2);
    return SetupStep(
      key: const ValueKey(1),
      step: 1,
      title: s.addAProfilePhoto,
      subtitle: s.helpFriendsRecogniseYou,
      onSkip: photo == null || _uploading ? null : skip,
      action: photo == null
          ? RiffButton(
              label: s.skipForNow,
              kind: RiffButtonKind.quiet,
              onPressed: skip,
            )
          : RiffButton(
              label: s.saveAndContinue,
              loading: _uploading,
              onPressed: _savePhoto,
            ),
      sliver: SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: photo == null ? s.chooseFromGallery : s.changePhoto,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: _uploading ? null : _pickPhoto,
                  child: Stack(
                    children: [
                      Container(
                        width: 180.r,
                        height: 180.r,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: p.surface,
                          shape: BoxShape.circle,
                        ),
                        child: photo == null
                            ? Center(
                                child: RiffIcon(
                                  RiffIcons.profile,
                                  size: 64.r,
                                  color: p.muted,
                                ),
                              )
                            : Image.file(photo, fit: BoxFit.cover),
                      ),
                      PositionedDirectional(
                        bottom: 6.r,
                        end: 6.r,
                        child: Container(
                          width: 44.r,
                          height: 44.r,
                          decoration: BoxDecoration(
                            color: RiffPalette.lime,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.background, width: 3),
                          ),
                          child: Center(
                            child: RiffIcon(
                              RiffIcons.camera,
                              size: 20.r,
                              color: RiffPalette.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              AuthLink(
                link: photo == null ? s.chooseFromGallery : s.changePhoto,
                onPressed: _uploading ? null : _pickPhoto,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _peopleStep(BuildContext context) {
    final s = S.of(context);
    return SetupStep(
      key: const ValueKey(2),
      step: 2,
      title: s.findYourPeople,
      subtitle: s.followArtistsToFillFeed,
      action: RiffButton(label: s.getStarted, onPressed: _finish),
      sliver: _loadingSuggested
          ? SliverList.builder(
              itemCount: 5,
              itemBuilder: (_, _) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: const RiffPersonSkeleton(),
              ),
            )
          : _suggested.isEmpty
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: RiffEmptyState(
                art: RiffArt.choir,
                title: s.noSuggestionsYet,
                body: s.noSuggestionsYetBody,
              ),
            )
          : SliverList.list(
              children: [
                for (final user in _suggested)
                  RiffPersonRow(
                    seed: user.id,
                    name: user.fullName,
                    subtitle: '@${user.username}',
                    imageUrl: user.profileImageUrl,
                    trailing: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 150.w),
                      child: RiffButton(
                        small: true,
                        loading: _inProgress.contains(user.id),
                        kind: _isFollowed(user.id)
                            ? RiffButtonKind.quiet
                            : RiffButtonKind.primary,
                        label: switch (_status[user.id]) {
                          'pending' => s.requestedBtn,
                          _ when _isFollowed(user.id) => s.followingStatus,
                          _ => s.followBtn,
                        },
                        onPressed: () => _toggleFollow(user),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
