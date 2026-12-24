import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/features/social_share/UI/widgets/now_playing_card.dart';
import 'package:riff/features/social_share/data/models/spotify_now_playing.dart';
import 'package:riff/features/social_share/data/repos/spotify_now_playing_repo.dart';
import 'package:riff/features/social_share/services/spotify_auth_service.dart';

import '../../../../helpers/pump_screen.dart';

class _FakeRepo implements SpotifyNowPlayingRepo {
  _FakeRepo(this.track);

  final SpotifyNowPlaying? track;
  @override
  Future<SpotifyNowPlaying?> fetch() async => track;
  @override
  Future<SpotifyNowPlaying?> fetchForUser(String userId) async => track;
}

const _track = SpotifyNowPlaying(
  trackName: 'Undertow',
  artistName: 'Nour Adel',
  trackUrl: 'https://open.spotify.com/track/1',
  isPlaying: true,
  durationMs: 200000,
  progressMs: 90000,
);

/// See now_playing_card_test.md for what this covers and why.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    bool mine = true,
    bool connected = false,
    SpotifyNowPlaying? track,
    SpotifyConnectResult? result,
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) => pumpScreen(
    tester,
    Scaffold(
      body: NowPlayingCard(
        isOwnProfile: mine,
        userId: mine ? null : 'nour',
        repo: _FakeRepo(track),
        isConnected: () async => connected,
        connect: () async => result!,
      ),
    ),
    brightness: brightness,
    language: language,
    textScale: textScale,
    size: size,
  );

  testWidgets('shows the song and artist on someone else', (tester) async {
    await pump(tester, mine: false, track: _track);
    expect(find.text('Undertow · Nour Adel'), findsOneWidget);
    expect(find.text('Listening now on Spotify'), findsOneWidget);
  });

  testWidgets('is not there when someone else plays nothing', (tester) async {
    await pump(tester, mine: false);
    expect(tester.getSize(find.byType(NowPlayingCard)).height, 0);
  });

  testWidgets('an unknown artist is left out', (tester) async {
    await pump(
      tester,
      mine: false,
      track: const SpotifyNowPlaying(
        trackName: 'Demo 3',
        artistName: '',
        isPlaying: true,
      ),
    );
    expect(find.text('Demo 3'), findsOneWidget);
  });

  testWidgets('connected with nothing playing', (tester) async {
    await pump(tester, connected: true);
    expect(find.text('Nothing playing'), findsOneWidget);
  });

  testWidgets('a rejected connection shows why, and a retry', (tester) async {
    await pump(
      tester,
      result: const SpotifyConnectResult(
        SpotifyConnectStatus.failed,
        detail: 'User not registered',
      ),
    );
    await tester.tap(find.text('Connect Spotify'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't connect to Spotify"), findsOneWidget);
    expect(find.text('User not registered'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('backing out of the browser says nothing', (tester) async {
    await pump(
      tester,
      result: const SpotifyConnectResult(SpotifyConnectStatus.cancelled),
    );
    await tester.tap(find.text('Connect Spotify'));
    await tester.pumpAndSettle();
    expect(find.text('Connect Spotify'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (name, track) in [('the prompt', null), ('a song', _track)]) {
    testNothingOverflows(
      name,
      (
        tester, {
        required brightness,
        required language,
        required textScale,
        required size,
      }) => pump(
        tester,
        connected: track != null,
        track: track,
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      ),
    );
  }
}
