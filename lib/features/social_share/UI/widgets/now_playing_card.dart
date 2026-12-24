import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/social_share/data/models/spotify_now_playing.dart';
import 'package:riff/features/social_share/data/repos/spotify_now_playing_repo.dart';
import 'package:riff/features/social_share/services/platform_share_service.dart';
import 'package:riff/features/social_share/services/spotify_auth_service.dart';
import 'package:riff/generated/l10n.dart';

/// The strip under a profile's name: what they are playing on Spotify.
///
/// On your own profile it also covers connecting, a failed connection and
/// nothing playing. On anyone else's it is only there when there is a song.
class NowPlayingCard extends StatefulWidget {
  final bool isOwnProfile;

  /// When viewing another user's profile, pass their userId so the card
  /// fetches their now-playing via the backend instead of the current user's.
  final String? userId;

  /// Replace the real Spotify calls in tests.
  final SpotifyNowPlayingRepo? repo;
  final Future<bool> Function()? isConnected;
  final Future<SpotifyConnectResult> Function()? connect;

  const NowPlayingCard({
    super.key,
    this.isOwnProfile = false,
    this.userId,
    this.repo,
    this.isConnected,
    this.connect,
  });

  @override
  State<NowPlayingCard> createState() => _NowPlayingCardState();
}

class _NowPlayingCardState extends State<NowPlayingCard> {
  late final _repo = widget.repo ?? SpotifyNowPlayingRepo();

  bool _connected = false;
  bool _loading = true;
  bool _connecting = false; // true only while OAuth is in flight

  /// Why the last attempt to connect failed; empty when Spotify gave no reason.
  String? _failure;
  SpotifyNowPlaying? _track;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (widget.isOwnProfile) {
      _connected = widget.isConnected != null
          ? await widget.isConnected!()
          : await SpotifyAuthService.instance.isConnected;
      if (_connected) _track = await _repo.fetch();
    } else if (widget.userId != null) {
      // Fetch the other user's now-playing from the backend.
      _track = await _repo.fetchForUser(widget.userId!);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _connect() async {
    setState(() {
      _connecting = true;
      _failure = null;
    });
    final result =
        await (widget.connect ?? SpotifyAuthService.instance.connect)();
    if (result.isConnected) {
      _connected = true;
      _track = await _repo.fetch();
    }
    if (!mounted) return;
    setState(() => _connecting = false);
    _reportConnectResult(result);
  }

  /// Says something when a connect attempt doesn't land. Every failure used to
  /// drop the user back on the "Connect Spotify" card with no message at all,
  /// which is why the feature was reported as "doesn't work" with nothing to go
  /// on — a cancelled browser and a Spotify-side rejection looked identical.
  void _reportConnectResult(SpotifyConnectResult result) {
    final s = S.of(context);
    switch (result.status) {
      case SpotifyConnectStatus.connected:
      case SpotifyConnectStatus.cancelled:
        return; // Nothing to say: it worked, or the user backed out on purpose.
      case SpotifyConnectStatus.connectedLocalOnly:
        showRiffSnack(context, s.spotifyConnectedNotShared);
      case SpotifyConnectStatus.notConfigured:
        showRiffSnack(context, s.spotifyConnectUnavailable);
      case SpotifyConnectStatus.failed:
        // Spotify's own wording when there is any — an app still in
        // Development Mode on the Spotify dashboard rejects accounts that
        // aren't on its allowlist, and only says so here.
        setState(() => _failure = result.detail ?? '');
    }
  }

  Future<void> _disconnect() async {
    await SpotifyAuthService.instance.disconnect();
    if (mounted) {
      setState(() {
        _connected = false;
        _track = null;
      });
    }
  }

  void _showOptions() {
    final s = S.of(context);
    final track = _track;
    showRiffSheet<void>(
      context,
      children: (sheet) => [
        if (track?.trackUrl != null)
          RiffSheetOption(
            icon: RiffIcons.share,
            label: s.shareSong,
            onTap: () {
              Navigator.pop(sheet);
              PlatformShareService.shareSpotifyLink(
                track!.trackUrl!,
                title: [
                  track.trackName,
                  track.artistName,
                ].where((part) => part.isNotEmpty).join(' – '),
              );
            },
          ),
        if (widget.isOwnProfile)
          RiffSheetOption(
            icon: RiffIcons.close,
            label: s.disconnectSpotify,
            destructive: true,
            onTap: () {
              Navigator.pop(sheet);
              _disconnect();
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);

    if (!widget.isOwnProfile) {
      return _track == null ? const SizedBox.shrink() : _playing(_track!);
    }
    if (_loading) {
      return const _Strip(
        leading: RiffSkeleton(width: 22, height: 22, radius: 11),
        content: RiffSkeleton(width: 150, height: 14),
      );
    }
    if (_connecting) {
      return _Strip(
        leading: RiffSpinner(size: 22, color: p.accentText),
        content: _Lines(s.spotifyConnecting, s.spotifyApprove),
      );
    }
    if (_failure != null) {
      return _Strip(
        leading: RiffIcon(RiffIcons.warn, size: 22.r, color: p.error),
        content: _Lines(s.spotifyConnectFailed, _failure!),
        trailing: RiffButton(
          label: s.spotifyConnectRetry,
          kind: RiffButtonKind.quiet,
          small: true,
          onPressed: _connect,
        ),
      );
    }
    if (!_connected) {
      return _Strip(
        leading: RiffIcon(RiffIcons.note, size: 22.r, color: p.text),
        content: _Lines(s.spotifyPromptTitle, s.spotifyPromptBody),
        trailing: RiffButton(
          label: s.connectSpotifyBtn,
          small: true,
          onPressed: _connect,
        ),
      );
    }
    if (_track == null) {
      return _Strip(
        leading: RiffIcon(RiffIcons.pause, size: 22.r, color: p.muted),
        content: _Lines(s.spotifyNothingPlaying, s.spotifyConnected),
        trailing: _more(p.text),
      );
    }
    return _playing(_track!);
  }

  Widget _more(Color color) => IconButton(
    tooltip: S.of(context).moreOptions,
    onPressed: _showOptions,
    visualDensity: VisualDensity.compact,
    icon: RiffIcon(RiffIcons.more, size: 22.r, color: color),
  );

  Widget _playing(SpotifyNowPlaying track) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final live = track.isPlaying;
    final color = live ? RiffPalette.ink : p.text;
    final duration = track.durationMs ?? 0;
    final art = track.albumArtUrl;
    return _Strip(
      live: live,
      onTap: track.trackUrl == null
          ? null
          : () => PlatformShareService.openSpotify(track.trackUrl!),
      leading: art == null
          ? RiffIcon(RiffIcons.note, size: 22.r, color: color)
          : ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: art,
                width: 46.r,
                height: 46.r,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => SizedBox.square(
                  dimension: 46.r,
                  child: Center(
                    child: RiffIcon(RiffIcons.note, size: 22.r, color: color),
                  ),
                ),
              ),
            ),
      content: _Lines(
        track.artistName.isEmpty
            ? track.trackName
            : '${track.trackName} · ${track.artistName}',
        live ? s.listeningNow : s.lastPlayed,
        color: live ? RiffPalette.ink : null,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live)
            _Bars(
              progress: duration > 0
                  ? ((track.progressMs ?? 0) / duration).clamp(0.0, 1.0)
                  : 1,
            ),
          _more(color),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({
    required this.leading,
    required this.content,
    this.trailing,
    this.live = false,
    this.onTap,
  });

  final Widget leading;
  final Widget content;
  final Widget? trailing;
  final bool live;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 0),
    child: Material(
      color: live ? RiffPalette.accent : RiffPalette.of(context).surface,
      borderRadius: BorderRadius.circular(24.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 66.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          child: Row(
            children: [
              leading,
              SizedBox(width: 12.w),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: content,
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 10.w),
                // Leaves room for the words when the system text is large.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 150.w),
                  child: trailing,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _Lines extends StatelessWidget {
  const _Lines(this.title, this.subtitle, {this.color});

  final String title;
  final String subtitle;

  /// Both lines, on the accent strip. Otherwise the usual text colours.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: RiffText.s14.strong.copyWith(color: color ?? p.text),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: RiffText.s12.copyWith(color: color ?? p.muted),
          ),
      ],
    );
  }
}

/// How far into the song they are, drawn as a sound wave.
class _Bars extends StatelessWidget {
  const _Bars({required this.progress});

  final double progress;

  static const _heights = [6, 12, 18, 10, 22, 14, 20, 8, 16, 11, 19, 9, 14, 6];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, height) in _heights.indexed)
          Container(
            width: 2.w,
            height: height.r,
            margin: EdgeInsets.symmetric(horizontal: 1.w),
            decoration: BoxDecoration(
              color: i / _heights.length <= progress
                  ? RiffPalette.ink
                  : RiffPalette.ink.withValues(alpha: .25),
              borderRadius: BorderRadius.circular(1.r),
            ),
          ),
      ],
    ),
  );
}
