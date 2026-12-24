import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:riff/core/themes/riff_palette.dart';

/// A pressing in a person's own colour: what the app shows for anyone, or
/// anything, without a photo. The same seed always gives the same record.
class RiffRecord extends StatelessWidget {
  const RiffRecord({super.key, required this.art, this.seed = '', this.child});

  RiffRecord.of(String seed, {Key? key})
    : this(key: key, art: RiffArt.forPerson(seed), seed: seed);

  final RiffArt art;

  /// Turns the light on the grooves, so two records in one colour still differ.
  final String seed;

  /// Printed on the label in place of the spindle hole.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    var turn = 0;
    for (final unit in seed.codeUnits) {
      turn = (turn * 17 + unit) % 360;
    }
    return RepaintBoundary(
      child: CustomPaint(
        painter: _RecordPainter(
          color: art.color,
          turn: turn * math.pi / 180,
          hole: child == null,
        ),
        child: child == null
            ? const SizedBox.expand()
            : Center(
                child: FractionallySizedBox(
                  widthFactor: .3,
                  heightFactor: .3,
                  child: FittedBox(child: child),
                ),
              ),
      ),
    );
  }
}

class _RecordPainter extends CustomPainter {
  const _RecordPainter({
    required this.color,
    required this.turn,
    required this.hole,
  });

  final Color color;
  final double turn;
  final bool hole;

  static const _black = Color(0xFF0E090D);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final disc = Rect.fromCircle(center: center, radius: radius);
    // Tinted rather than pure black, so it reads as a disc on a dark page.
    final vinyl = Color.lerp(_black, color, .2)!;
    canvas.drawCircle(center, radius, Paint()..color = vinyl);

    // Light raking across the grooves: two opposite wedges.
    final glow = color.withValues(alpha: .5);
    const none = Color(0x00000000);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = SweepGradient(
          transform: GradientRotation(turn),
          colors: [none, glow, none, none, glow, none, none],
          stops: const [0, .09, .2, .5, .59, .7, 1],
        ).createShader(disc),
    );

    // Fewer, wider grooves when small; hairlines would only turn to noise.
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(.6, radius * .012)
      ..color = _black.withValues(alpha: .55);
    final count = radius < 30 ? 3 : (radius < 70 ? 6 : 11);
    for (var i = 1; i <= count; i++) {
      canvas.drawCircle(center, radius * (.5 + .46 * i / (count + 1)), groove);
    }

    canvas.drawCircle(center, radius * .46, Paint()..color = color);
    if (hole) canvas.drawCircle(center, radius * .1, Paint()..color = vinyl);
  }

  @override
  bool shouldRepaint(_RecordPainter old) =>
      old.color != color || old.turn != turn || old.hole != hole;
}
