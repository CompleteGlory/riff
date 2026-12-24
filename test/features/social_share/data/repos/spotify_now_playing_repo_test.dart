import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riff/features/social_share/data/repos/spotify_now_playing_repo.dart';

/// See spotify_now_playing_repo_test.md for what this covers and why.
void main() {
  late List<http.Request> requests;

  setUp(() => requests = []);

  SpotifyNowPlayingRepo repoAnswering(
    Object? body, {
    int status = 200,
    String? riffToken = 'riff-token',
  }) => SpotifyNowPlayingRepo(
    client: MockClient((request) async {
      requests.add(request);
      return http.Response.bytes(
        body == null ? const [] : utf8.encode(jsonEncode(body)),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
    spotifyToken: () async => 'spotify-token',
    riffToken: () async => riffToken,
  );

  /// Field for field what `SpotifyService.getNowPlaying` in the API returns.
  Map<String, dynamic> apiBody({
    String? trackName = 'So What',
    String artistName = 'Miles Davis',
  }) => {
    'isPlaying': true,
    'trackName': trackName,
    'artistName': artistName,
    'albumArtUrl': 'https://i.scdn.co/image/1',
    'trackUrl': 'https://open.spotify.com/track/1',
    'progressMs': 1000,
    'durationMs': 545000,
  };

  group("someone else's track, from the Riff API", () {
    test('shows the real song', () async {
      final track = await repoAnswering(apiBody()).fetchForUser('u1');

      expect(track!.trackName, 'So What');
      expect(track.artistName, 'Miles Davis');
      expect(track.albumArtUrl, 'https://i.scdn.co/image/1');
      expect(track.trackUrl, 'https://open.spotify.com/track/1');
      expect(track.isPlaying, isTrue);
      expect(track.progressMs, 1000);
      expect(track.durationMs, 545000);
    });

    test('asks for that user with a freshly checked token', () async {
      await repoAnswering(apiBody()).fetchForUser('u1');

      expect(requests.single.url.path, '/api/users/u1/spotify/now-playing');
      expect(requests.single.headers['Authorization'], 'Bearer riff-token');
    });

    test('is nothing when no track is named', () async {
      expect(
        await repoAnswering(apiBody(trackName: null)).fetchForUser('u1'),
        isNull,
      );
      expect(
        await repoAnswering(<String, dynamic>{}).fetchForUser('u1'),
        isNull,
      );
    });

    test('leaves a missing artist empty rather than inventing one', () async {
      final track = await repoAnswering(
        apiBody(artistName: ''),
      ).fetchForUser('u1');

      expect(track!.artistName, isEmpty);
    });

    test('is nothing when idle, failing or signed out', () async {
      expect(await repoAnswering(null, status: 204).fetchForUser('u1'), isNull);
      expect(
        await repoAnswering({'message': 'x'}, status: 500).fetchForUser('u1'),
        isNull,
      );

      requests.clear();
      expect(
        await repoAnswering(apiBody(), riffToken: null).fetchForUser('u1'),
        isNull,
      );
      expect(requests, isEmpty);
    });
  });

  group('your own track, from Spotify', () {
    test('shows the real song', () async {
      final track = await repoAnswering({
        'is_playing': true,
        'progress_ms': 1000,
        'item': {
          'name': 'So What',
          'duration_ms': 545000,
          'artists': [
            {'name': 'Miles Davis'},
            {'name': 'Bill Evans'},
          ],
          'album': {
            'name': 'Kind of Blue',
            'images': [
              {'url': 'large'},
              {'url': 'medium'},
            ],
          },
          'external_urls': {'spotify': 'https://open.spotify.com/track/1'},
        },
      }).fetch();

      expect(track!.trackName, 'So What');
      expect(track.artistName, 'Miles Davis, Bill Evans');
      expect(track.albumName, 'Kind of Blue');
      expect(track.albumArtUrl, 'medium');
    });

    test('is nothing during an ad or a podcast', () async {
      final track = await repoAnswering({
        'is_playing': true,
        'item': null,
      }).fetch();

      expect(track, isNull);
    });
  });
}
