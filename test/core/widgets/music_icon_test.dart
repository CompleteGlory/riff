import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_record.dart';
import 'package:riff/features/auth/user-prefrences/genres_screen.dart';

/// See music_icon_test.md for what this covers and why.
void main() {
  test('every instrument and genre on offer has its own drawing', () {
    final names = [...instruments, ...genres];
    final found = names.map(MusicIcons.byName).toList();
    for (final (i, name) in names.indexed) {
      expect(found[i], isNotNull, reason: name);
    }
    expect(found.toSet(), hasLength(names.length));
  });

  test('a name nobody drew has none', () {
    expect(MusicIcons.byName('Kazoo'), isNull);
  });

  for (final icon in MusicIcons.values) {
    testWidgets('${icon.name} draws', (tester) async {
      await tester.pumpWidget(Center(child: MusicIcon(icon, size: 48)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(MusicIcon)), const Size(48, 48));
    });
  }

  testWidgets('a record paints, and the same id keeps the same one', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(child: SizedBox.square(dimension: 80, child: _Record())),
    );
    expect(tester.takeException(), isNull);
    expect(RiffRecord.of('nour').art, RiffRecord.of('nour').art);
  });
}

class _Record extends StatelessWidget {
  const _Record();
  @override
  Widget build(BuildContext context) => RiffRecord.of('nour');
}
