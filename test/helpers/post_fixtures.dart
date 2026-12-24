import 'package:riff/features/home/feed/data/models/author.dart';
import 'package:riff/features/home/feed/data/models/post.dart';

Author author([String name = 'Nour Adel', String username = 'nour.tenor']) =>
    Author.fromJson({
      'id': username,
      'full_name': name,
      'username': username,
      'profile_image_url': null,
    });

Post samplePost(
  int id, {
  String content = 'Looking for a cellist in Cairo for two evenings',
  List<String>? media,
  Author? by,
  int views = 0,
  Post? original,
  bool originalDeleted = false,
  String? sourceUrl,
  String? sourcePlatform,
  bool liked = false,
  int likes = 0,
  int comments = 0,
}) => Post(
  id: id,
  author: by ?? author(),
  authorId: (by ?? author()).id,
  content: content,
  media: media,
  createdAt: '2026-08-02T09:30:00.000Z',
  updatedAt: '2026-08-02T09:30:00.000Z',
  isLiked: liked,
  likesCount: '$likes',
  commentsCount: '$comments',
  viewsCount: views,
  originalPost: original,
  originalPostDeleted: originalDeleted,
  sourceUrl: sourceUrl,
  sourcePlatform: sourcePlatform,
);

/// One of each kind a grid can show.
List<Post> everyKindOfPost() => [
  samplePost(1, views: 9800),
  samplePost(2, media: ['https://cdn.test/a.jpg'], views: 1800),
  samplePost(3, media: ['https://cdn.test/b.jpg'], by: author('Omar Khalil')),
  samplePost(
    4,
    content: '',
    original: samplePost(9, media: ['https://cdn.test/c.jpg']),
    views: 1200,
  ),
  samplePost(5, content: '', originalDeleted: true),
  samplePost(
    6,
    content: 'Undertow',
    sourceUrl: 'https://open.spotify.com/track/1',
    sourcePlatform: 'spotify',
  ),
  samplePost(7, content: 'New strings day', by: author('Maya Fahmy')),
];
