import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:riff/core/networks/api_constants.dart';
import 'package:riff/core/services/session_manager.dart';
import 'package:riff/features/social_share/data/models/spotify_now_playing.dart';
import 'package:riff/features/social_share/services/spotify_auth_service.dart';

/// Fetches the currently playing track from the Spotify Web API.
class SpotifyNowPlayingRepo {
  SpotifyNowPlayingRepo({
    http.Client? client,
    Future<String?> Function()? spotifyToken,
    Future<String?> Function()? riffToken,
  }) : _client = client ?? http.Client(),
       _spotifyToken =
           spotifyToken ?? SpotifyAuthService.instance.getAccessToken,
       _riffToken = riffToken ?? SessionManager.instance.validAccessToken;

  final http.Client _client;
  final Future<String?> Function() _spotifyToken;

  /// A Riff token that is valid now. The stored one lives 15 minutes, and this
  /// request doesn't go through Dio, so nothing would refresh it on a 401.
  final Future<String?> Function() _riffToken;

  static const _spotifyEndpoint =
      'https://api.spotify.com/v1/me/player/currently-playing';

  /// Fetch the CURRENT user's now-playing directly from Spotify.
  /// Returns null if not connected, nothing playing, or an error occurred.
  Future<SpotifyNowPlaying?> fetch() async {
    try {
      final token = await _spotifyToken();
      if (token == null) return null;

      final res = await _client.get(
        Uri.parse(_spotifyEndpoint),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 204 || res.body.isEmpty) return null;
      if (res.statusCode != 200) return null;

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return SpotifyNowPlaying.fromSpotify(json);
    } catch (_) {
      return null;
    }
  }

  /// Fetch ANOTHER user's now-playing via the Riff backend.
  /// The backend uses that user's stored Spotify token to call the Spotify API.
  /// Returns null if the user hasn't connected Spotify or nothing is playing.
  Future<SpotifyNowPlaying?> fetchForUser(String userId) async {
    try {
      final jwt = await _riffToken();
      if (jwt == null || jwt.isEmpty) return null;

      final url = Uri.parse(
        '${ApiConstants.apiBASEURL}${ApiConstants.spotifyNowPlayingForUser(userId)}',
      );
      final res = await _client.get(
        url,
        headers: {'Authorization': 'Bearer $jwt'},
      );

      if (res.statusCode == 204 || res.body.isEmpty) return null;
      if (res.statusCode != 200) return null;

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return SpotifyNowPlaying.fromRiffApi(json);
    } catch (_) {
      return null;
    }
  }
}
