import 'package:flutter/material.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/features/auth/user-prefrences/music_step.dart';
import 'package:riff/generated/l10n.dart';

/// The names the API knows them by, in the order they are offered. Each has a
/// drawing in [MusicIcons].
const instruments = [
  'Guitar',
  'Piano',
  'Drums',
  'Oud',
  'Percussions',
  'Bass',
  'Violin',
  'Harp',
  'Hang',
  'Saxophone',
  'DJ',
  'Sound Engineer',
  'Singer',
  'Listener',
];

const genres = [
  'Rock',
  'Jazz',
  'Classical',
  'Hip-Hop',
  'Electronic',
  'Gospel',
  'Pop',
  'Metal',
];

class GenresScreen extends StatelessWidget {
  final List<String> instruments;

  /// When provided, called with (instruments, genres) and the screen pops
  /// instead of pushing to signup. Use this when arriving from a post-auth
  /// context (e.g. profile settings, notifications).
  final void Function(List<String> instruments, List<String> genres)? onFinish;

  const GenresScreen({super.key, required this.instruments, this.onFinish});

  void _complete(BuildContext context, List<String> genres) {
    if (onFinish != null) {
      onFinish!(instruments, genres);
      return;
    }
    Navigator.pushNamed(
      context,
      Routes.signup,
      arguments: {'instruments': instruments, 'genres': genres},
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return MusicStep(
      step: 2,
      title: s.whatDoYouListenTo,
      subtitle: s.selectGenres,
      options: genres,
      onDone: (picked) => _complete(context, picked),
    );
  }
}
