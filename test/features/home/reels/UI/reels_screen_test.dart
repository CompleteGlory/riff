// ignore_for_file: depend_on_referenced_packages
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/feed/data/models/author.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/repos/feed_repo.dart';
import 'package:riff/features/home/feed/data/repos/like_repo.dart';
import 'package:riff/features/home/feed/logic/cubit/posts/post_cubit.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/reels/logic/cubit/reels_cubit.dart';
import 'package:riff/features/home/reels/logic/cubit/reels_state.dart';
import 'package:riff/features/home/reels/ui/reels_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../../../helpers/post_fixtures.dart';
import '../../../../helpers/pump_screen.dart';

class _Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reels extends Cubit<ReelsState> implements ReelsCubit {
  _Reels(super.state);

  int refreshes = 0;

  @override
  Future<void> loadReels({bool refresh = false}) async {
    if (refresh) refreshes++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Home extends Cubit<HomeState> implements HomeCubit {
  _Home() : super(const HomeState.initial());

  int? opened;

  @override
  void changeScreen(int index) => opened = index;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FeedRepo extends _Fake implements FeedRepo {
  @override
  Future<void> recordView(int postId) async {}
}

class _LikeRepo extends _Fake implements LikeRepo {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('no connection');
}

class _FollowRepo extends _Fake implements FollowRepo {}

/// Plays anything except an address containing "broken".
class _Player extends VideoPlayerPlatform {
  final playing = <int>{};
  final made = <int>[];

  /// The address each player was made for.
  final urls = <int, String>{};
  final _broken = <int>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = made.length + 1;
    made.add(id);
    urls[id] = options.dataSource.uri!;
    if (options.dataSource.uri!.contains('broken')) _broken.add(id);
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int id) => _broken.contains(id)
      ? Stream.error(PlatformException(code: 'VideoError', message: 'cannot decode'))
      : Stream.value(
          VideoEvent(
            eventType: VideoEventType.initialized,
            duration: const Duration(seconds: 20),
            size: const Size(100, 180),
          ),
        );

  @override
  Future<void> play(int id) async => playing.add(id);
  @override
  Future<void> pause(int id) async => playing.remove(id);
  @override
  Future<void> dispose(int id) async => playing.remove(id);
  @override
  Future<void> setLooping(int id, bool looping) async {}
  @override
  Future<void> setVolume(int id, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int id, double speed) async {}
  @override
  Future<void> seekTo(int id, Duration position) async {}
  @override
  Future<Duration> getPosition(int id) async => Duration.zero;
  @override
  Widget buildView(int id) => const SizedBox.expand();
  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

Author _by(String status) => Author.fromJson({
  'id': 'omar',
  'full_name': 'Omar Khalil',
  'username': 'omar',
  'profile_image_url': null,
  'follow_status': status,
});

/// See reels_screen_test.md.
void main() {
  late _Player player;
  late _Reels reels;
  late _Home home;

  setUp(() {
    SharedPreferences.setMockInitialValues({SharedPrefKeys.userId: 'me'});
    player = _Player();
    VideoPlayerPlatform.instance = player;
    home = _Home();
    GetIt.I
      ..registerFactory<ReelsCubit>(() => reels)
      ..registerFactory<PostCubit>(() => PostCubit(_LikeRepo(), _FeedRepo()))
      ..registerFactory<FeedRepo>(_FeedRepo.new)
      ..registerFactory<FollowCubit>(() => FollowCubit(_FollowRepo()));
  });

  tearDown(GetIt.I.reset);

  Post reel(
    int id, {
    String url = 'https://cdn.test/a.mp4',
    String status = 'not_following',
    String? sourceUrl,
  }) => samplePost(
    id,
    content: 'Second take',
    media: sourceUrl == null ? [url] : null,
    by: _by(status),
    likes: 7,
    comments: 2,
    sourceUrl: sourceUrl,
    sourcePlatform: sourceUrl == null ? null : 'spotify',
  );

  Widget screen({Post? opened, bool visible = true}) =>
      BlocProvider<HomeCubit>.value(
        value: home,
        child: TickerMode(
          enabled: visible,
          child: ReelsScreen(initialPost: opened),
        ),
      );

  /// Tears the page down inside the test, or a reel's timer outlives it.
  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }

  testWidgets('no reels yet offers to record one', (t) async {
    reels = _Reels(const ReelsSuccess(reels: [], hasMore: false));
    await pumpScreen(t, screen());
    expect(find.text('No reels yet'), findsOneWidget);
    await t.tap(find.byType(RiffButton));
    expect(home.opened, 2);
  });

  testWidgets('a failure can be retried', (t) async {
    reels = _Reels(const ReelsFailure('no'));
    await pumpScreen(t, screen());
    expect(find.byType(AppErrorWidget), findsOneWidget);
    await t.tap(find.byType(RiffButton));
    expect(reels.refreshes, 1);
  });

  testWidgets('a reel stops when its tab is left and starts again on return', (
    t,
  ) async {
    reels = _Reels(ReelsSuccess(reels: [reel(1)], hasMore: false));
    await pumpScreen(t, screen());
    reels.emit(ReelsSuccess(reels: [reel(1)], hasMore: false));
    await t.pump(const Duration(milliseconds: 300));
    expect(player.playing, isNotEmpty);

    await pumpScreen(t, screen(visible: false));
    expect(player.playing, isEmpty);

    await pumpScreen(t, screen());
    expect(player.playing, isNotEmpty);
    await close(t);
  });

  /// Lets a dropped player shut down, which needs the real event loop.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
    }
  }

  // Videos used to be remembered by position, so whatever moved up into a
  // removed reel's place played the removed video under its own caption.
  testWidgets('when a reel goes, the next one plays its own video', (t) async {
    final first = reel(1, url: 'https://cdn.test/first.mp4');
    final second = reel(2, url: 'https://cdn.test/second.mp4');
    reels = _Reels(ReelsSuccess(reels: [first, second], hasMore: false));
    await pumpScreen(t, screen());
    await t.pump(const Duration(milliseconds: 300));
    expect(player.playing.map((id) => player.urls[id]), [
      contains('first.mp4'),
    ]);

    reels.emit(ReelsSuccess(reels: [second], hasMore: false));
    await settle(t);
    expect(player.playing.map((id) => player.urls[id]), [
      contains('second.mp4'),
    ]);

    reels.emit(const ReelsSuccess(reels: [], hasMore: false));
    await settle(t);
    expect(player.playing, isEmpty);
    expect(find.text('No reels yet'), findsOneWidget);
    await close(t);
  });

  testWidgets('a video this phone cannot play says so', (t) async {
    reels = _Reels(const ReelsLoading());
    await pumpScreen(
      t,
      screen(opened: reel(1, url: 'https://cdn.test/broken.mp4')),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text("This video won't play on your phone."), findsOneWidget);
    await close(t);
  });

  testWidgets('a like the server refused goes back, and says so', (t) async {
    reels = _Reels(const ReelsLoading());
    await pumpScreen(t, screen(opened: reel(1)));
    await t.tap(find.bySemanticsLabel(RegExp('^Like')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('7'), findsOneWidget);
    expect(find.text("Couldn't update your like. Try again."), findsOneWidget);
    await close(t);
  });

  for (final (status, label) in [
    ('not_following', 'Follow'),
    ('pending', 'Requested'),
    ('following', null),
  ]) {
    testWidgets('someone you are $status shows ${label ?? 'no button'}', (
      t,
    ) async {
      reels = _Reels(const ReelsLoading());
      await pumpScreen(t, screen(opened: reel(1, status: status)));
      await t.pump(const Duration(milliseconds: 300));
      for (final l in ['Follow', 'Requested']) {
        expect(find.text(l), l == label ? findsOneWidget : findsNothing);
      }
      await close(t);
    });
  }

  testWidgets('a reel that is only a link opens it', (t) async {
    reels = _Reels(const ReelsLoading());
    await pumpScreen(
      t,
      screen(opened: reel(1, sourceUrl: 'https://open.spotify.com/track/1')),
    );
    expect(find.text('Play on Spotify'), findsOneWidget);
    expect(player.made, isEmpty);
    await close(t);
  });

  testNothingOverflows('a reel', (
    t, {
    required brightness,
    required language,
    required textScale,
    required size,
  }) async {
    reels = _Reels(const ReelsLoading());
    await pumpScreen(
      t,
      screen(opened: reel(1)),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    final problem = t.takeException();
    await close(t);
    expect(problem, isNull);
  });
}
