import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/logic/post_events.dart';
import 'package:riff/core/cache/offline_cache.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/new_user_onboarding/data/repos/suggested_users_repo.dart';
import 'package:riff/features/commercial/data/models/ad.dart';
import 'package:riff/features/commercial/data/repos/ad_repo.dart';
import 'package:riff/features/home/add_post/data/repos/delete_post_repo.dart';
import 'package:riff/features/home/add_post/logic/cubit/delete_post_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/feed/Ui/post_detail_screen.dart';
import 'package:riff/features/home/feed/Ui/widgets/comments/comment_sheet.dart';
import 'package:riff/features/home/feed/Ui/widgets/feed/feed_screen_body.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/fullscsreen_image.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_options.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/share_sheet.dart';
import 'package:riff/features/home/feed/data/models/comment.dart';
import 'package:riff/features/home/feed/data/models/create_comment_request_model.dart';
import 'package:riff/features/home/feed/data/models/pagination.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/models/posts_response.dart';
import 'package:riff/features/home/feed/data/repos/comment_repo.dart';
import 'package:riff/features/home/feed/data/repos/feed_repo.dart';
import 'package:riff/features/home/feed/data/repos/like_repo.dart';
import 'package:riff/features/home/feed/data/repos/report_repo.dart';
import 'package:riff/features/home/feed/logic/cubit/comments/comment_cubit.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_cubit.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_state.dart';
import 'package:riff/features/home/feed/logic/cubit/posts/post_cubit.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/post_fixtures.dart';
import '../../../../helpers/pump_screen.dart';

final _error = ApiErrorModel(message: 'no');

class _Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _HomeCubit extends Cubit<HomeState> implements HomeCubit {
  _HomeCubit() : super(const HomeState.initial());

  @override
  final ScrollController feedScrollController = ScrollController();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FeedCubit extends Cubit<FeedState> implements FeedCubit {
  _FeedCubit(super.state, {this.lastError, this.trendingPost});

  int retries = 0;

  @override
  final ApiErrorModel? lastError;

  @override
  Post? trendingPost;

  @override
  bool get isLoadingMore => false;

  @override
  bool get hasMore => false;

  @override
  bool get isShowingCached => false;

  @override
  Future<void> loadTrending() async {}

  @override
  Future<void> retryLoadMore() async => retries++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AdRepo extends _Fake implements AdRepo {
  @override
  Future<ApiResult<List<Ad>>> getFeedAds({int limit = 5}) async =>
      ApiResult.success([
        Ad(
          id: 1,
          viewCount: 0,
          storeManagerId: 's',
          createdAt: '2026-08-02T09:30:00.000Z',
          caption: 'New reeds this week',
          link: 'https://store.test',
          // No name: the old card read its first letter and crashed.
          storeManager: AdStoreManager(id: 's', storeName: ''),
        ),
      ]);

  @override
  Future<void> trackView(int adId) async {}
}

class _FeedRepo extends _Fake implements FeedRepo {
  bool works = true;

  @override
  Future<void> recordView(int postId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #sharePost) return _share();
    return super.noSuchMethod(invocation);
  }

  Future<ApiResult<Post>> _share() async => works
      ? ApiResult.success(samplePost(99))
      : ApiResult.failure(_error);
}

class _LikeRepo extends _Fake implements LikeRepo {}

class _CommentRepo extends _Fake implements CommentRepo {
  Completer<ApiResult<List<Comment>>>? pending;
  bool loads = true;
  bool saves = true;
  List<Comment> comments = [];

  @override
  Future<ApiResult<List<Comment>>> getPostComments(String postId) {
    if (pending != null) return pending!.future;
    return Future.value(
      loads ? ApiResult.success(comments) : ApiResult.failure(_error),
    );
  }

  @override
  Future<ApiResult<Comment>> createComment(
    String postId,
    CreateCommentRequestModel body,
  ) async => saves
      ? ApiResult.success(_comment(50, body.content))
      : ApiResult.failure(_error);

  @override
  Future<ApiResult<bool>> likeComment(String commentId) async =>
      saves ? const ApiResult.success(true) : ApiResult.failure(_error);
}

class _DeleteRepo extends _Fake implements DeletePostRepo {
  bool works = true;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #deletePost) return _delete();
    return super.noSuchMethod(invocation);
  }

  Future<ApiResult<String>> _delete() async =>
      works ? const ApiResult.success('ok') : ApiResult.failure(_error);
}

class _ReportRepo extends _Fake implements ReportRepo {
  final reasons = <String>[];

  @override
  Future<ApiResult<void>> reportPost({
    required String postId,
    required String reason,
    String? details,
  }) async {
    reasons.add(reason);
    return const ApiResult.success(null);
  }
}

class _SuggestedRepo extends _Fake implements SuggestedUsersRepo {
  List<SearchUser> people = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getSuggested) return _get();
    return super.noSuchMethod(invocation);
  }

  Future<ApiResult<List<SearchUser>>> _get() async =>
      ApiResult.success(people);
}

/// Never throws, like the real one: a failure just leaves the state alone.
class _FollowCubit extends Cubit<FollowState> implements FollowCubit {
  _FollowCubit(this.result) : super(FollowInitial());

  final String? result;

  @override
  Future<void> follow(String userId) async {
    if (result != null) emit(FollowSuccess(result!));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Comment _comment(int id, String content, {int likes = 0, bool liked = false}) =>
    Comment(
      id: id,
      content: content,
      author: author('Omar Khalil', 'omar'),
      createdAt: '2026-08-02T10:00:00.000Z',
      isLiked: liked,
      likesCount: likes,
    );

FeedState _feed(List<Post> posts) => FeedState.success(
  PostsResponse(
    data: posts,
    pagination: Pagination(page: 1, limit: 4, total: posts.length, totalPages: 1),
  ),
);

/// See feed_screens_test.md for what this covers and why.
void main() {
  final it = GetIt.I;
  late _CommentRepo comments;
  late _FeedRepo feedRepo;
  late _DeleteRepo deletes;
  late _ReportRepo reports;
  late _SuggestedRepo suggested;
  String? followResult;

  setUp(() {
    ConnectivityService.resetInstanceForTest();
    OfflineCache.resetInstanceForTest();
    SharedPreferences.setMockInitialValues({'user_id': 'me'});
    comments = _CommentRepo();
    feedRepo = _FeedRepo();
    deletes = _DeleteRepo();
    reports = _ReportRepo();
    suggested = _SuggestedRepo();
    followResult = null;
    it
      ..registerSingleton<AdRepo>(_AdRepo())
      ..registerSingleton<ReportRepo>(reports)
      ..registerSingleton<FeedRepo>(feedRepo)
      ..registerSingleton<SuggestedUsersRepo>(suggested)
      ..registerFactory<CommentCubit>(() => CommentCubit(comments))
      ..registerFactory<PostCubit>(() => PostCubit(_LikeRepo(), feedRepo))
      ..registerFactory<DeletePostCubit>(() => DeletePostCubit(deletes))
      ..registerFactory<FollowCubit>(() => _FollowCubit(followResult));
  });
  tearDown(it.reset);

  Widget feed(_FeedCubit cubit) => MultiBlocProvider(
    providers: [
      BlocProvider<HomeCubit>(create: (_) => _HomeCubit()),
      BlocProvider<FeedCubit>.value(value: cubit),
    ],
    child: const Scaffold(body: FeedScreenBody()),
  );

  /// A page with one button that runs [action].
  Widget opener(void Function(BuildContext) action) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () => action(context),
        child: const Text('open'),
      ),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openComments(
    WidgetTester tester, {
    ValueChanged<int>? onCount,
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    await pumpScreen(
      tester,
      opener(
        (c) => showComments(c, postId: '1', onCountChanged: onCount ?? (_) {}),
      ),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  group('feed', () {
    testNothingOverflows('every kind of post', (
      tester, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) async {
      await pumpScreen(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              for (final post in everyKindOfPost())
                SizedBox(
                  height: 900,
                  child: PostDetailScreen(post: post),
                ),
            ],
          ),
        ),
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      );
      await settle(tester);
    });

    testWidgets('an open post shows an edit made to it', (tester) async {
      await pumpScreen(
        tester,
        PostDetailScreen(post: samplePost(1, content: 'Old words')),
      );
      await settle(tester);

      PostEvents.notifyEdited(samplePost(1, content: 'New words'));
      await settle(tester);
      expect(find.textContaining('New words'), findsOneWidget);
      expect(find.textContaining('Old words'), findsNothing);
    });

    testWidgets('marks the trending post', (tester) async {
      await pumpScreen(
        tester,
        feed(
          _FeedCubit(
            _feed([samplePost(1)]),
            trendingPost: samplePost(2, content: 'The hot one'),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('Trending'), findsOneWidget);
      expect(find.text('Popular posts'), findsNothing);
    });

    testWidgets('a store without a name does not crash its ad', (tester) async {
      await pumpScreen(
        tester,
        feed(_FeedCubit(_feed([for (var i = 1; i < 5; i++) samplePost(i)]))),
      );
      await settle(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await settle(tester);
      expect(find.text('New reeds this week'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a page that fails to load offers a retry', (tester) async {
      final cubit = _FeedCubit(_feed([samplePost(1)]), lastError: _error);
      await pumpScreen(tester, feed(cubit));
      await settle(tester);
      await tester.tap(find.text('Retry'));
      expect(cubit.retries, 1);
    });

    testWidgets('a failure shows the page and no dialog', (tester) async {
      await pumpScreen(tester, feed(_FeedCubit(FeedState.failure(_error))));
      await settle(tester);
      expect(find.byType(AppErrorWidget), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testNothingOverflows('empty feed', (
      tester, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) async {
      suggested.people = [
        for (final name in ['Salma Wahba', 'Omar Khalil With A Long Name'])
          SearchUser(id: name, fullName: name, username: name, isPrivate: false),
      ];
      await pumpScreen(
        tester,
        feed(_FeedCubit(_feed([]))),
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      );
      await settle(tester);
      expect(find.byType(RiffPersonRow), findsNWidgets(2));
    });

    for (final (result, label) in [
      (null, 'Follow'),
      ('following', 'Following'),
      ('pending', 'Requested'),
    ]) {
      testWidgets('following someone ends on "$label" for $result', (
        tester,
      ) async {
        followResult = result;
        suggested.people = const [
          SearchUser(id: '1', fullName: 'S', username: 's', isPrivate: false),
        ];
        await pumpScreen(tester, feed(_FeedCubit(_feed([]))));
        await settle(tester);
        await tester.tap(find.text('Follow'));
        await settle(tester);
        expect(find.text(label), findsOneWidget);
      });
    }
  });

  group('comments', () {
    testNothingOverflows('comments', (
      tester, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) async {
      comments.comments = [
        _comment(1, 'That bridge section is unreal', likes: 12, liked: true),
        _comment(2, 'Which reeds?'),
      ];
      await openComments(
        tester,
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      );
      expect(find.text('That bridge section is unreal'), findsOneWidget);
    });

    testWidgets('closing while they load leaves the page under it alone', (
      tester,
    ) async {
      comments.pending = Completer();
      await openComments(tester);
      Navigator.of(tester.element(find.byType(CommentsSheet))).pop();
      await settle(tester);
      comments.pending!.complete(ApiResult.success([_comment(1, 'Late')]));
      await settle(tester);
      expect(find.text('open'), findsOneWidget);
      expect(find.byType(CommentsSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a failed load can be retried', (tester) async {
      comments.loads = false;
      await openComments(tester);
      comments
        ..loads = true
        ..comments = [_comment(1, 'Here now')];
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(find.text('Here now'), findsOneWidget);
    });

    testWidgets('what goes wrong is said on the sheet, not behind it', (
      tester,
    ) async {
      comments.saves = false;
      await openComments(tester);
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Send comment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // hitTestable: a message under the sheet exists, but nobody can see it.
      expect(
        find.text('Failed to send comment').hitTestable(),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('sending adds the comment and raises the count', (
      tester,
    ) async {
      final counts = <int>[];
      comments.comments = [_comment(1, 'First')];
      await openComments(tester, onCount: counts.add);
      await tester.enterText(find.byType(TextField), 'Second');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Send comment'));
      await settle(tester);
      expect(find.text('Second'), findsOneWidget);
      expect(counts, [1, 2]);
    });

    testWidgets('a failed send gives the words back', (tester) async {
      comments.saves = false;
      await openComments(tester);
      await tester.enterText(find.byType(TextField), 'Keep me');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Send comment'));
      await settle(tester);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Keep me',
      );
      expect(find.text('No comments yet'), findsOneWidget);
    });

    testWidgets('a like that fails is taken back', (tester) async {
      comments
        ..saves = false
        ..comments = [_comment(1, 'Hi')];
      await openComments(tester);
      await tester.tap(find.byTooltip('Like'));
      await settle(tester);
      expect(find.byTooltip('Like'), findsOneWidget);
      expect(find.byTooltip('Unlike'), findsNothing);
    });
  });

  group('sharing', () {
    Future<int> share(WidgetTester tester) async {
      var shared = 0;
      await pumpScreen(
        tester,
        opener(
          (c) => showShareSheet(
            c,
            post: samplePost(1),
            onShared: () => shared++,
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
      await tester.tap(find.widgetWithText(RiffButton, 'Share'));
      await settle(tester);
      return shared;
    }

    testWidgets('counts a share the server took', (tester) async {
      expect(await share(tester), 1);
      expect(find.byType(RiffField), findsNothing);
    });

    testWidgets('a failed share is not counted and says so', (tester) async {
      feedRepo.works = false;
      expect(await share(tester), 0);
      expect(find.textContaining("Couldn't share"), findsOneWidget);
    });
  });

  group('post menu', () {
    Future<void> openMenu(
      WidgetTester tester, {
      required bool isMine,
      String language = 'en',
    }) async {
      await pumpScreen(
        tester,
        opener(
          (c) =>
              showPostOptions(isMine: isMine, context: c, post: samplePost(1)),
        ),
        language: language,
        size: const Size(393, 1100),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    testWidgets('a report is sent in English from an Arabic phone', (
      tester,
    ) async {
      await openMenu(tester, isMine: false, language: 'ar');
      await tester.tap(find.byType(RiffSheetOption));
      await settle(tester);
      final submit = find.byType(RiffButton);
      expect(tester.widget<RiffButton>(submit).onPressed, isNull);
      await tester.tap(
        find
            .descendant(
              of: find.byType(RiffChoices),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pump();
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await settle(tester);
      expect(reports.reasons, ['Spam or misleading']);
      expect(find.byType(RiffChoices), findsNothing);
    });

    for (final works in [true, false]) {
      testWidgets('deleting ${works ? 'works' : 'fails and says so'}', (
        tester,
      ) async {
        deletes.works = works;
        await openMenu(tester, isMine: true);
        await tester.tap(find.byType(RiffSheetOption).last);
        await settle(tester);
        await tester.tap(find.widgetWithText(RiffButton, 'Delete'));
        await settle(tester);
        expect(
          find.textContaining(works ? 'deleted' : 'Failed to delete'),
          findsOneWidget,
        );
      });
    }
  });

  testWidgets('the photo viewer counts its photos', (tester) async {
    await pumpScreen(
      tester,
      const FullScreenImage(
        images: ['https://cdn.test/a.jpg', 'https://cdn.test/b.jpg'],
        initialIndex: 1,
      ),
    );
    expect(find.text('2 of 2'), findsOneWidget);
  });
}
