import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How wide text, forms and posts may get before they stop growing.
const double kRiffColumnWidth = 620;

/// From here on a screen has room to spare: an open iPhone Duo, a tablet, or a
/// phone on its side.
const double kRiffWide = 600;

/// The part of the window's width that content may use. A closed iPhone Duo
/// keeps its camera, clock and signal in a strip down the right side.
double _safeWidth(MediaQueryData media) =>
    media.size.width - media.padding.horizontal;

/// How much bigger than the 375 x 812 drawings things are on [window], across
/// and down. [window] leaves out what the phone keeps for itself at the sides.
///
/// The sizing package multiplies by the full width, which is right between one
/// phone and the next but made everything 78% bigger on an open iPhone Duo.
/// A larger screen should show more, not the same things larger.
@visibleForTesting
({double width, double height}) riffScaleFor(Size window) {
  final across = window.width / 375;
  final down = window.height / 812;
  return (
    width: across <= 1
        ? across
        // Short for its width, like a closed iPhone Duo: grow less.
        : min(
            across,
            down * 1.3,
          ).clamp(1.0, window.width >= kRiffWide ? 1.1 : 1.18),
    height: down.clamp(.7, 1.18),
  );
}

/// Sets up `.w`, `.h` and `.r` for the size of the window, and keeps them right
/// when it changes while the app runs, as it does when an iPhone Duo is opened.
class RiffScale extends StatefulWidget {
  const RiffScale({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<RiffScale> createState() => _RiffScaleState();
}

class _RiffScaleState extends State<RiffScale> with WidgetsBindingObserver {
  (Size, EdgeInsets)? _window;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The window, and what is kept clear at its sides. The top and bottom are
  /// left out: the keyboard changes those, and it must not resize anything.
  (Size, EdgeInsets) _read() {
    final media = MediaQueryData.fromView(View.of(context));
    return (
      media.size,
      EdgeInsets.only(left: media.padding.left, right: media.padding.right),
    );
  }

  @override
  void didChangeMetrics() {
    if (!mounted || _read() == _window) return;
    // ScreenUtilInit rebuilds the tree itself but skips private widgets, which
    // left some of the screen at its old size.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    rebuild(context as Element);
  }

  @override
  Widget build(BuildContext context) {
    final (window, sides) = _window = _read();
    final scale = riffScaleFor(sides.deflateSize(window));
    return ScreenUtilInit(
      designSize: window.isEmpty
          ? const Size(375, 812)
          : Size(window.width / scale.width, window.height / scale.height),
      minTextAdapt: true,
      builder: (context, _) => widget.builder(context),
    );
  }
}

/// Keeps a page's content in a readable column down the middle of a wide
/// screen, and out from under a camera at the side. Does nothing on an ordinary
/// phone held upright.
class RiffColumn extends StatelessWidget {
  const RiffColumn({
    super.key,
    this.maxWidth = kRiffColumnWidth,
    required this.child,
  });

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: LayoutBuilder(
      builder: (_, box) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: max(0, (box.maxWidth - maxWidth) / 2),
        ),
        child: child,
      ),
    ),
  );
}

/// The column for posts. Their pictures are square, so a screen that is short
/// for its width gets a narrower one, or a single post would not fit on it.
double riffPostColumn(BuildContext context) =>
    min(kRiffColumnWidth, MediaQuery.sizeOf(context).height * .85);

/// How many tiles go across a grid that has [onPhone] of them on a phone.
int riffGridColumns(BuildContext context, int onPhone) =>
    switch (_safeWidth(MediaQuery.of(context))) {
      >= 800 => onPhone + 2,
      >= kRiffWide => onPhone + 1,
      _ => onPhone,
    };
