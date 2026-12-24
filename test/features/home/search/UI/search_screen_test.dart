import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/features/home/search/UI/search_screen.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/features/home/search/logic/search_cubit.dart';
import 'package:riff/features/home/search/logic/search_state.dart';

import '../../../../helpers/post_fixtures.dart';
import '../../../../helpers/pump_screen.dart';

class _FakeSearchCubit extends Cubit<SearchState> implements SearchCubit {
  _FakeSearchCubit(super.state, {this.isShowingCached = false});

  final calls = <String>[];

  @override
  final bool isShowingCached;

  @override
  DateTime? get cacheSavedAt =>
      DateTime.now().subtract(const Duration(minutes: 8));

  @override
  Future<void> loadDiscover({String? genre, String? instrument}) async =>
      calls.add('discover ${genre ?? '-'} ${instrument ?? '-'}');

  @override
  void onQueryChanged(String q) => calls.add('search $q');

  void show(SearchState state) => emit(state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _people = [
  SearchUser(
    id: '1',
    fullName: 'Salma Wahba',
    username: 'salma.keys',
    isPrivate: true,
  ),
  SearchUser(
    id: '2',
    fullName: 'Salem Fathy',
    username: 'salem.oud',
    isPrivate: false,
  ),
];

/// See search_screen_test.md for what this covers and why.
void main() {
  setUp(ConnectivityService.resetInstanceForTest);
  tearDown(() async {
    await GetIt.I.reset();
    ConnectivityService.resetInstanceForTest();
  });

  Future<_FakeSearchCubit> pump(
    WidgetTester tester,
    SearchState state, {
    bool cached = false,
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    final cubit = _FakeSearchCubit(state, isShowingCached: cached);
    GetIt.I.registerFactory<SearchCubit>(() => cubit);
    await pumpScreen(
      tester,
      const SearchScreen(),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    cubit.calls.clear();
    return cubit;
  }

  Finder chip(String label) => find.widgetWithText(RiffChip, label);
  bool isOn(WidgetTester tester, String label) =>
      tester.widget<RiffChip>(chip(label)).selected;

  group('filters', () {
    testWidgets('a chip filters, and tapping it again clears', (tester) async {
      final cubit = await pump(
        tester,
        SearchDiscoverLoaded(posts: everyKindOfPost()),
      );
      await tester.tap(chip('Jazz'));
      await tester.pump();
      expect(isOn(tester, 'Jazz'), isTrue);
      await tester.tap(chip('Jazz'));
      await tester.pump();
      expect(isOn(tester, 'Jazz'), isFalse);
      expect(cubit.calls, ['discover Jazz -', 'discover - -']);
    });

    testWidgets('instruments are the other tab', (tester) async {
      final cubit = await pump(tester, SearchDiscoverLoaded(posts: const []));
      await tester.tap(find.text('Instruments'));
      await tester.pump();
      await tester.tap(chip('Piano'));
      expect(cubit.calls, ['discover - Piano']);
    });

    // Retry used to drop the filter and load everything instead.
    testWidgets('retry keeps the filter', (tester) async {
      final cubit = await pump(tester, SearchDiscoverLoaded(posts: const []));
      await tester.tap(chip('Jazz'));
      cubit.show(SearchError('nope'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      expect(cubit.calls.last, 'discover Jazz -');
    });

    testWidgets('chips follow a reload the cubit started itself', (
      tester,
    ) async {
      final cubit = await pump(tester, SearchDiscoverLoaded(posts: const []));
      await tester.tap(chip('Jazz'));
      cubit.show(SearchDiscoverLoaded(posts: everyKindOfPost()));
      await tester.pumpAndSettle();
      expect(isOn(tester, 'Jazz'), isFalse);
    });

    testWidgets('an empty genre names it and offers to post', (tester) async {
      await pump(
        tester,
        SearchDiscoverLoaded(posts: const [], activeGenre: 'Gospel'),
      );
      await tester.tap(chip('Jazz'));
      await tester.pump();
      expect(find.textContaining('No posts in "Jazz" yet'), findsOneWidget);
      expect(find.widgetWithText(RiffButton, 'Post'), findsOneWidget);
    });
  });

  group('searching', () {
    // Retry after a failed search used to load discover under the typed query.
    testWidgets('retry searches again for the same words', (tester) async {
      final cubit = await pump(tester, SearchInitial());
      await tester.enterText(find.byType(TextField), 'sal');
      cubit.show(SearchError('nope'));
      await tester.pumpAndSettle();
      cubit.calls.clear();
      await tester.tap(find.text('Retry'));
      expect(cubit.calls, ['search sal']);
    });

    testWidgets('hides the filters and shows people, then posts', (
      tester,
    ) async {
      final cubit = await pump(tester, SearchInitial());
      await tester.enterText(find.byType(TextField), 'sal');
      cubit.show(
        SearchResultsLoaded(
          users: _people,
          posts: everyKindOfPost(),
          query: 'sal',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Genres'), findsNothing);
      expect(find.text('Salma Wahba'), findsOneWidget);
      expect(find.text('@salem.oud'), findsOneWidget);
      expect(find.bySemanticsLabel('Private Account'), findsOneWidget);
      expect(find.byType(PostTile), findsWidgets);
    });

    testWidgets('says what it could not find', (tester) async {
      final cubit = await pump(tester, SearchInitial());
      await tester.enterText(find.byType(TextField), 'theremin');
      cubit.show(
        SearchResultsLoaded(users: const [], posts: const [], query: 'theremin'),
      );
      await tester.pumpAndSettle();
      expect(find.text('No results for "theremin"'), findsOneWidget);
    });

    testWidgets('offline has no retry button', (tester) async {
      await pump(tester, SearchOffline('sal'));
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.byType(RiffButton), findsNothing);
    });
  });

  group('saved posts', () {
    testWidgets('stay up while fresh ones load', (tester) async {
      await pump(
        tester,
        SearchDiscoverLoaded(posts: everyKindOfPost(), isLoadingPosts: true),
        cached: true,
      );
      expect(find.text('Offline — saved 8 min ago'), findsOneWidget);
      expect(find.byType(PostTile), findsWidgets);
    });

    // They were saved without a filter, so they are not jazz.
    testWidgets('never stand in for a filter', (tester) async {
      await pump(
        tester,
        SearchDiscoverLoaded(posts: everyKindOfPost()),
        cached: true,
      );
      await tester.tap(chip('Jazz'));
      await tester.pump();
      expect(find.byType(PostTile), findsNothing);
      expect(find.text('Nothing saved here'), findsOneWidget);
    });
  });

  test('view counts are short', () {
    expect(compactCount(980), '980');
    expect(compactCount(9800), '9.8k');
    expect(compactCount(4000), '4k');
    expect(compactCount(1250000), '1.3m');
  });

  for (final (name, state) in [
    ('discover', SearchDiscoverLoaded(posts: everyKindOfPost())),
    ('nothing to discover', SearchDiscoverLoaded(posts: const [])),
    ('loading', SearchLoading()),
    ('error', SearchError('nope')),
    ('offline', SearchOffline('sal')),
    (
      'results',
      SearchResultsLoaded(
        users: _people,
        posts: everyKindOfPost(),
        query: 'sal',
      ),
    ),
  ]) {
    testNothingOverflows(name, (
      tester, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) async {
      await pump(
        tester,
        state,
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      );
    });
  }
}
