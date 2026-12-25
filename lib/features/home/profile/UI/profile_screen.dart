import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/offline_banner.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/fullscsreen_image.dart';
import 'package:riff/features/home/follow/UI/follow_list_screen.dart';
import 'package:riff/features/home/profile/UI/widgets/music_tags.dart';
import 'package:riff/features/home/profile/UI/widgets/profile_parts.dart';
import 'package:riff/features/home/profile/logic/cubit/profile_cubit.dart';
import 'package:riff/features/home/profile_settings/UI/profile_settings_screen.dart'
    show ProfileSettingsArgs;
import 'package:riff/features/social_share/UI/widgets/now_playing_card.dart';
import 'package:riff/generated/l10n.dart';

// Imported by HomeRepo + HomeCubit — keep this class here.
class UserProfile {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String? provider;
  final String? bio;
  final List<String>? instruments;
  final List<String>? genres;
  final String? profileImageUrl;
  final int followersCount;
  final int followingCount;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.provider,
    this.bio,
    this.instruments,
    this.genres,
    this.profileImageUrl,
    this.followersCount = 0,
    this.followingCount = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String,
    fullName: json['full_name'] ?? '',
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    provider: json['provider'],
    bio: json['bio'] as String?,
    instruments: (json['instruments'] as List?)?.cast<String>(),
    genres: (json['genres'] as List?)?.cast<String>(),
    profileImageUrl: json['profile_image_url'],
    followersCount: json['followersCount'] as int? ?? 0,
    followingCount: json['followingCount'] as int? ?? 0,
  );

  /// Round-trips through [UserProfile.fromJson], for the offline cache — the
  /// profile tab is the one screen a user expects to work with no signal at all.
  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'username': username,
    'email': email,
    'provider': provider,
    'bio': bio,
    'instruments': instruments,
    'genres': genres,
    'profile_image_url': profileImageUrl,
    'followersCount': followersCount,
    'followingCount': followingCount,
  };
}

/// Your own profile: a tab, so the home screen provides the Scaffold.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileCubit _cubit;
  final _picker = ImagePicker();

  /// A photo uploaded on this screen, ahead of the profile it was built with.
  String? _newPhoto;

  UserProfile get _profile => widget.profile;
  String? get _photo => _newPhoto ?? _profile.profileImageUrl;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<ProfileCubit>();
    _cubit.loadUserPosts(_profile.id);
  }

  @override
  void didUpdateWidget(covariant ProfileScreen old) {
    super.didUpdateWidget(old);
    // Saving the profile rebuilds this tab with a newer photo than ours.
    if (old.profile.profileImageUrl != _profile.profileImageUrl) {
      _newPhoto = null;
    }
    // A fresh profile comes with fresh posts, unless a pull is fetching both.
    if (!identical(old.profile, _profile) && !_refreshing) {
      _cubit.loadUserPosts(_profile.id);
    }
  }

  bool _refreshing = false;

  Future<void> _refresh() async {
    _refreshing = true;
    final home = context.read<HomeCubit>();
    await Future.wait([
      _cubit.loadUserPosts(_profile.id),
      home.refreshProfile(),
    ]);
    _refreshing = false;
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    await _cubit.uploadProfileImage(File(file.path));
  }

  Future<void> _changePhoto() async {
    HapticFeedback.lightImpact();
    final s = S.of(context);
    final source = await showRiffSheet<ImageSource>(
      context,
      children: (sheet) => [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
          child: Text(
            s.changePhoto,
            style: RiffText.s18.copyWith(color: RiffPalette.of(sheet).text),
          ),
        ),
        RiffSheetOption(
          icon: RiffIcons.image,
          label: s.chooseFromGalleryProfile,
          onTap: () => Navigator.pop(sheet, ImageSource.gallery),
        ),
        RiffSheetOption(
          icon: RiffIcons.camera,
          label: s.takeAPhoto,
          onTap: () => Navigator.pop(sheet, ImageSource.camera),
        ),
        RiffSheetOption(
          icon: RiffIcons.close,
          label: s.cancelBtn,
          onTap: () => Navigator.pop(sheet),
        ),
      ],
    );
    if (source != null) await _pickAndUpload(source);
  }

  void _openPhoto() {
    final url = MediaUrl.resolve(_photo);
    if (url == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FullScreenImage.single(imageUrl: url)),
    );
  }

  void _openList(FollowListType type) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FollowListScreen(
        userId: _profile.id,
        type: type,
        profileName: _profile.username,
      ),
    ),
  );

  void _editProfile() => Navigator.pushNamed(
    context,
    Routes.profileSettings,
    arguments: ProfileSettingsArgs(
      profile: _profile,
      homeCubit: context.read<HomeCubit>(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final tags = [...?_profile.instruments, ...?_profile.genres];

    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileImageUploadSuccess) {
            setState(() => _newPhoto = state.imageUrl);
            showRiffSnack(
              context,
              s.profilePhotoUpdated,
              icon: RiffIcons.check,
            );
          } else if (state is ProfileImageUploadFailure) {
            showRiffSnack(context, state.message);
          }
        },
        child: ColoredBox(
          color: p.background,
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: RiffPalette.ink,
            backgroundColor: RiffPalette.accent,
            edgeOffset: 300.h,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, state) => ProfileStage(
                    seed: _profile.id,
                    name: _profile.fullName,
                    username: _profile.username,
                    imageUrl: _photo,
                    busy: state is ProfileImageUploading,
                    notice: _cubit.isShowingCached
                        ? OfflineCachedNotice.label(s, _cubit.cacheSavedAt)
                        : null,
                    onOpenPhoto: _openPhoto,
                    action: const ProfileMenuButton(),
                  ),
                ),
                SliverSafeArea(
                  top: false,
                  bottom: false,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const SliverToBoxAdapter(
                        child: NowPlayingCard(isOwnProfile: true),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BlocBuilder<ProfileCubit, ProfileState>(
                              buildWhen: (_, state) => state is ProfileSuccess,
                              builder: (context, _) => ProfileCounts(
                                posts: _cubit.posts.length,
                                followers: _profile.followersCount,
                                following: _profile.followingCount,
                                onFollowers: () =>
                                    _openList(FollowListType.followers),
                                onFollowing: () =>
                                    _openList(FollowListType.following),
                              ),
                            ),
                            ProfileBio(_profile.bio),
                            ProfileActions(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  14.h,
                                  16.w,
                                  16.h,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: RiffButton(
                                        label: s.editProfileBtn,
                                        kind: RiffButtonKind.quiet,
                                        onPressed: _editProfile,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    BlocBuilder<ProfileCubit, ProfileState>(
                                      builder: (context, state) =>
                                          RiffRoundButton(
                                            icon: RiffIcons.camera,
                                            label: s.changePhoto,
                                            onPressed:
                                                state is ProfileImageUploading
                                                ? null
                                                : _changePhoto,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (tags.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  0,
                                  16.w,
                                  16.h,
                                ),
                                child: MusicTags(tags),
                              ),
                          ],
                        ),
                      ),
                      _posts(),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: MediaQuery.paddingOf(context).bottom + 16.h,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _posts() => BlocBuilder<ProfileCubit, ProfileState>(
    // A photo upload goes through the same cubit and must not touch the grid.
    buildWhen: (_, state) =>
        state is ProfileLoading ||
        state is ProfileSuccess ||
        state is ProfileFailure,
    builder: (context, state) {
      if (state is ProfileInitial || state is ProfileLoading) {
        return const ProfileGridSkeleton();
      }
      if (state is ProfileFailure) {
        return SliverToBoxAdapter(
          child: AppErrorWidget(
            message: state.message,
            onRetry: () => _cubit.loadUserPosts(_profile.id),
          ),
        );
      }
      return ProfilePosts(
        posts: _cubit.posts,
        onPost: () => context.read<HomeCubit>().changeScreen(2),
      );
    },
  );
}
