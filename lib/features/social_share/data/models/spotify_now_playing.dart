/// The track someone is playing on Spotify.
class SpotifyNowPlaying {
  final String trackName;

  /// Empty when Spotify doesn't know, as for files on the listener's own device.
  final String artistName;
  final String? albumName;
  final String? albumArtUrl;
  final String? trackUrl;
  final bool isPlaying;
  final int? durationMs;
  final int? progressMs;

  const SpotifyNowPlaying({
    required this.trackName,
    required this.artistName,
    this.albumName,
    this.albumArtUrl,
    this.trackUrl,
    required this.isPlaying,
    this.durationMs,
    this.progressMs,
  });

  /// Reads Spotify's own `currently-playing` response, used for your own card.
  ///
  /// Null when it names no track: during an ad or a podcast Spotify answers 200
  /// with a null `item`.
  static SpotifyNowPlaying? fromSpotify(Map<String, dynamic> json) {
    final item = json['item'] as Map<String, dynamic>?;
    final name = item?['name'] as String? ?? '';
    if (item == null || name.isEmpty) return null;

    final album = item['album'] as Map<String, dynamic>?;
    final artists = (item['artists'] as List<dynamic>? ?? const [])
        .map((a) => (a as Map<String, dynamic>)['name'] as String? ?? '')
        .where((n) => n.isNotEmpty);

    // Pick the 300px image (index 1) or fall back to the first.
    final images = album?['images'] as List<dynamic>? ?? const [];
    final image = images.isEmpty
        ? null
        : images[images.length > 1 ? 1 : 0] as Map<String, dynamic>;

    return SpotifyNowPlaying(
      trackName: name,
      artistName: artists.join(', '),
      albumName: album?['name'] as String?,
      albumArtUrl: image?['url'] as String?,
      trackUrl: (item['external_urls'] as Map?)?['spotify'] as String?,
      isPlaying: json['is_playing'] as bool? ?? false,
      durationMs: item['duration_ms'] as int?,
      progressMs: json['progress_ms'] as int?,
    );
  }

  /// Reads the Riff API's response, used for everyone else's card.
  ///
  /// The API has already picked Spotify's answer apart, so this is a flat
  /// object with its own field names. Reading it with [fromSpotify] finds
  /// nothing, which is how every other profile came to show "Unknown Track".
  static SpotifyNowPlaying? fromRiffApi(Map<String, dynamic> json) {
    final name = json['trackName'] as String? ?? '';
    if (name.isEmpty) return null;

    return SpotifyNowPlaying(
      trackName: name,
      artistName: json['artistName'] as String? ?? '',
      albumArtUrl: json['albumArtUrl'] as String?,
      trackUrl: json['trackUrl'] as String?,
      isPlaying: json['isPlaying'] as bool? ?? false,
      durationMs: json['durationMs'] as int?,
      progressMs: json['progressMs'] as int?,
    );
  }
}
