import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/widgets/riff_layout.dart';

import '../../helpers/pump_screen.dart';

/// Private and const on purpose: the sizing package never rebuilds these.
class _Box extends StatelessWidget {
  const _Box();

  @override
  Widget build(BuildContext context) => SizedBox(width: 100.w, height: 100.h);
}

void main() {
  group('riffScaleFor', () {
    test('phones are sized as they always were', () {
      for (final size in const [
        Size(375, 812),
        Size(393, 852),
        Size(320, 640),
      ]) {
        final scale = riffScaleFor(size);
        expect(scale.width, closeTo(size.width / 375, .001));
        expect(scale.height, closeTo(size.height / 812, .001));
      }
    });

    test('a bigger screen shows more, not the same things much bigger', () {
      for (final size in [duoClosed, duoOpen, duoUpright]) {
        final scale = riffScaleFor(size);
        expect(scale.width, inInclusiveRange(1, 1.1));
        expect(scale.height, inInclusiveRange(.7, 1.18));
      }
    });
  });

  const resize = useWindow;
  // What is left beside the Duo's camera, clock and signal.
  Size safe(Size window) => Size(window.width - 84, window.height);

  testWidgets('opening the phone resizes what is already on screen', (
    tester,
  ) async {
    resize(tester, duoClosed);
    await tester.pumpWidget(
      RiffScale(
        builder: (_) => const MaterialApp(home: Center(child: _Box())),
      ),
    );
    Size expected(Size window) => Size(
      100 * riffScaleFor(safe(window)).width,
      100 * riffScaleFor(safe(window)).height,
    );
    Size box() => tester.getSize(find.byType(_Box));
    expect(box().width, closeTo(expected(duoClosed).width, .01));

    for (final size in [duoOpen, duoUpright, duoClosed]) {
      resize(tester, size);
      await tester.pump();
      await tester.pump();
      expect(box().width, closeTo(expected(size).width, .01));
      expect(box().height, closeTo(expected(size).height, .01));
    }
  });

  testWidgets('a page keeps what was typed when the phone is opened', (
    tester,
  ) async {
    resize(tester, duoClosed);
    await tester.pumpWidget(
      RiffScale(
        builder: (_) => const MaterialApp(
          home: Scaffold(body: RiffColumn(child: TextField())),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'half a message');
    resize(tester, duoOpen);
    await tester.pump();
    expect(find.text('half a message'), findsOneWidget);
  });

  testWidgets('the column stops growing, and stays out from under the camera', (
    tester,
  ) async {
    const key = Key('content');
    for (final (size, width) in [
      (const Size(393, 852), 393.0),
      (duoClosed, safe(duoClosed).width),
      (duoUpright, safe(duoUpright).width),
      (duoOpen, kRiffColumnWidth),
    ]) {
      resize(tester, size);
      await tester.pumpWidget(
        const MaterialApp(
          home: RiffColumn(child: SizedBox.expand(key: key)),
        ),
      );
      final rect = tester.getRect(find.byKey(key));
      expect(rect.width, width);
      final room = size.width == 393 ? size.width : safe(size).width;
      expect(rect.center.dx, room / 2);
    }
  });

  testWidgets('a square post fits on the open screen', (tester) async {
    resize(tester, duoOpen);
    late double width;
    late int columns;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            width = riffPostColumn(context);
            columns = riffGridColumns(context, 3);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(width, lessThan(duoOpen.height));
    expect(columns, 5);
  });
}
