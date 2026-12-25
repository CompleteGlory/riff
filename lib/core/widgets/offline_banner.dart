import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';

/// App-wide connection status bar.
///
/// Wraps the whole navigator (see `RiffMaterialApp.builder`) so the answer to
/// "is anything I'm looking at real?" is always one glance away, on every
/// screen, without each screen having to ask. A short "back online" bar
/// confirms recovery and then gets out of the way — without it the banner just
/// disappears and the user is left guessing whether it worked.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  /// How long the "back online" confirmation stays up.
  static const Duration recoveryNoticeDuration = Duration(seconds: 2);

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  StreamSubscription<bool>? _sub;
  Timer? _recoveryTimer;
  late bool _offline;
  bool _showRecovered = false;

  @override
  void initState() {
    super.initState();
    _offline = ConnectivityService.instance.isOffline;
    _sub = ConnectivityService.instance.onStatusChanged.listen(_onStatus);
  }

  void _onStatus(bool online) {
    if (!mounted) return;
    setState(() {
      _offline = !online;
      _showRecovered = online;
    });
    _recoveryTimer?.cancel();
    if (!online) return;
    _recoveryTimer = Timer(OfflineBanner.recoveryNoticeDuration, () {
      if (mounted) setState(() => _showRecovered = false);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _recoveryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBar = _offline || _showRecovered;
    // Nothing to say — hand the app straight through, untouched.
    if (!showBar) return widget.child;

    // The bar displaces the app rather than floating over it. Overlaying looked
    // tidier but sat on top of every screen's AppBar, hiding the title and the
    // chat/notification actions exactly when the user most wants to see what
    // still works.
    final topInset = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            // Grow downward from the top edge (vertical axis → x is -1).
            alignment: const Alignment(-1, -1),
            child: child,
          ),
          child: _StatusBar(
            key: ValueKey(_offline),
            offline: _offline,
            topInset: topInset,
          ),
        ),
        // The bar has already consumed the status-bar inset, so the app below
        // must not pad for it a second time.
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({super.key, required this.offline, required this.topInset});

  final bool offline;

  /// Status-bar height, painted in the bar's colour so the notch area doesn't
  /// end up a mismatched strip above it.
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);

    return Material(
      color: p.raised,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, topInset + 10.h, 16.w, 10.h),
          child: Row(
            children: [
              RiffIcon(
                offline ? RiffIcons.cloudOff : RiffIcons.check,
                size: 20.r,
                color: offline ? p.text : p.accentText,
              ),
              SizedBox(width: 10.w),
              Flexible(
                child: Text(
                  offline ? s.offlineBannerTitle : s.offlineBackOnline,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s14.copyWith(color: p.text),
                ),
              ),
              if (offline) ...[
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    s.offlineBannerSubtitle,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: RiffText.s13.copyWith(color: p.muted),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline "this is saved content" strip for a screen that fell back to cache.
///
/// The global banner says the device is offline; this says *this list* is a
/// snapshot rather than the current truth, which is the part that actually
/// changes how the user should read it.
class OfflineCachedNotice extends StatelessWidget {
  const OfflineCachedNotice({super.key, this.savedAt});

  /// When the cached copy was written, if known.
  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          RiffIcon(RiffIcons.info, size: 16.r, color: p.muted),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              label(s, savedAt),
              style: RiffText.s13.copyWith(color: p.muted),
            ),
          ),
        ],
      ),
    );
  }

  static String label(S s, DateTime? savedAt) => savedAt == null
      ? s.offlineCachedNotice
      : s.offlineCachedNoticeWithTime(_relative(s, savedAt));

  static String _relative(S s, DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inMinutes < 1) return s.savedJustNow;
    if (diff.inMinutes < 60) return s.savedMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return s.savedHoursAgo(diff.inHours);
    return s.savedDaysAgo(diff.inDays);
  }
}

/// Full-screen state for "offline, and there is nothing cached to show".
class OfflineEmptyState extends StatelessWidget {
  const OfflineEmptyState({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RiffEmptyState(
      art: RiffArt.headphones,
      title: s.offlineNothingSavedTitle,
      body: s.offlineNothingSaved,
      actionLabel: onRetry == null ? null : s.retryBtn,
      onAction: onRetry,
    );
  }
}
