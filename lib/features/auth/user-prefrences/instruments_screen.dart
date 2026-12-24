import 'package:flutter/material.dart';
import 'package:riff/features/auth/user-prefrences/genres_screen.dart';
import 'package:riff/features/auth/user-prefrences/music_step.dart';
import 'package:riff/generated/l10n.dart';

class InstrumentsScreen extends StatelessWidget {
  /// When provided, forwarded to GenresScreen so the two-step picker
  /// returns to the caller instead of pushing to signup.
  final void Function(List<String> instruments, List<String> genres)? onFinish;

  const InstrumentsScreen({super.key, this.onFinish});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return MusicStep(
      step: 1,
      title: s.whatDoYouPlay,
      subtitle: s.selectInstruments,
      options: [for (final instrument in instruments) instrument.name],
      onDone: (picked) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GenresScreen(instruments: picked, onFinish: onFinish),
        ),
      ),
    );
  }
}
