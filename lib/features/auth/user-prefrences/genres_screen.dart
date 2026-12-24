import 'package:flutter/material.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/features/auth/user-prefrences/data/models/genre.dart';
import 'package:riff/features/auth/user-prefrences/data/models/instrument.dart';
import 'package:riff/features/auth/user-prefrences/music_step.dart';
import 'package:riff/generated/l10n.dart';

final List<InstrumentModel> instruments = [
  InstrumentModel(name: 'Guitar', image: 'assets/images/electric-guitar.png'),
  InstrumentModel(name: 'Piano', image: 'assets/images/piano.png'),
  InstrumentModel(name: 'Drums', image: 'assets/images/drum.png'),
  InstrumentModel(name: 'Oud', image: 'assets/images/saz.png'),
  InstrumentModel(name: 'Percussions', image: 'assets/images/dholak.png'),
  InstrumentModel(name: 'Bass', image: 'assets/images/electric-guitar (1).png'),
  InstrumentModel(name: 'Violin', image: 'assets/images/violin.png'),
  InstrumentModel(name: 'Harp', image: 'assets/images/harp.png'),
  InstrumentModel(name: 'Hang', image: 'assets/images/hang.png'),
  InstrumentModel(name: 'Saxophone', image: 'assets/images/saxophone.png'),
  InstrumentModel(name: 'DJ', image: 'assets/images/saxophone.png'),
  InstrumentModel(
    name: 'Sound Engineer',
    image: 'assets/images/sound-mixer.png',
  ),
  InstrumentModel(name: 'Singer', image: 'assets/images/microphone.png'),
  InstrumentModel(name: 'Listener', image: 'assets/images/headphones.png'),
];

final List<GenreModel> genres = [
  GenreModel(name: 'Rock', image: 'assets/images/rock-and-roll.png'),
  GenreModel(name: 'Jazz', image: 'assets/images/jazz.png'),
  GenreModel(name: 'Classical', image: 'assets/images/conductor.png'),
  GenreModel(name: 'Hip-Hop', image: 'assets/images/poster.png'),
  GenreModel(name: 'Electronic', image: 'assets/images/techno.png'),
  GenreModel(name: 'Gospel', image: 'assets/images/choir.png'),
  GenreModel(name: 'Pop', image: 'assets/images/kpop.png'),
  GenreModel(name: 'Metal', image: 'assets/images/rock.png'),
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
      options: [for (final genre in genres) genre.name],
      onDone: (picked) => _complete(context, picked),
    );
  }
}
