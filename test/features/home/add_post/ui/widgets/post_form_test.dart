import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/add_post/data/models/create_post_request_model.dart';
import 'package:riff/features/home/add_post/data/repos/create_post_repo.dart';
import 'package:riff/features/home/add_post/data/repos/update_post_repo.dart';
import 'package:riff/features/home/add_post/logic/cubit/create_post_cubit.dart';
import 'package:riff/features/home/add_post/logic/cubit/update_post_cubit.dart';
import 'package:riff/features/home/add_post/ui/widgets/create_post_screen.dart';
import 'package:riff/features/home/add_post/ui/widgets/post_form.dart';
import 'package:riff/features/home/add_post/ui/widgets/update_post_screen.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/shared_post_card.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/fake_device_media.dart';
import '../../../../../helpers/post_fixtures.dart';
import '../../../../../helpers/pump_screen.dart';

class _CreateRepo implements CreatePostRepo {
  // Made when asked for, inside the test's clock: one made in setUp completes
  // outside it and never arrives.
  late final answer = Completer<ApiResult<Post>>();
  CreatePostRequestModel? sent;
  List<File>? files;

  @override
  Future<ApiResult<Post>> createPost(
    CreatePostRequestModel model, {
    List<File>? mediaFiles,
    void Function(double)? onProgress,
  }) {
    sent = model;
    files = mediaFiles;
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _UpdateRepo implements UpdatePostRepo {
  ApiResult<Post> answer = ApiResult.success(samplePost(1));
  Map<Symbol, dynamic>? sent;

  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.memberName != #updatePost) return super.noSuchMethod(i);
    sent = i.namedArguments;
    return Future<ApiResult<Post>>.value(answer);
  }
}

/// See post_form_test.md.
void main() {
  late _CreateRepo creates;
  late _UpdateRepo updates;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    creates = _CreateRepo();
    updates = _UpdateRepo();
    fakeDeviceMedia();
  });

  Widget newPost({
    String? caption,
    String? platform,
    String? url,
    List<String>? media,
  }) => BlocProvider(
    create: (_) => CreatePostCubit(creates),
    child: CreatePostScreen(
      popOnSubmit: false,
      initialCaption: caption,
      sourcePlatform: platform,
      sourceUrl: url,
      initialMediaPaths: media,
    ),
  );

  Widget editPost(Post post) => BlocProvider(
    create: (_) => UpdatePostCubit(updates),
    child: UpdatePostScreen(post: post),
  );

  Finder button(String label) => find.widgetWithText(RiffButton, label);
  bool isOn(WidgetTester t, String label) =>
      t.widget<RiffButton>(button(label)).onPressed != null;

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Post stays off until there is something to post', (t) async {
    await pumpScreen(t, newPost());
    expect(isOn(t, 'Post'), isFalse);
    await t.enterText(find.byType(TextField), 'New strings day');
    await t.pump();
    expect(isOn(t, 'Post'), isTrue);
  });

  testWidgets('photos without words ask for words instead of uploading', (
    t,
  ) async {
    await pumpScreen(t, newPost(media: ['/tmp/a.jpg']));
    await t.tap(button('Post'));
    await t.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(creates.sent, isNull);
  });

  testWidgets('a post that went out clears the page', (t) async {
    await pumpScreen(t, newPost(media: ['/tmp/a.jpg']));
    await t.enterText(find.byType(TextField), 'New strings day');
    await t.pump();
    await t.tap(button('Post'));
    await t.pump();
    expect(creates.files, hasLength(1));
    creates.answer.complete(ApiResult.success(samplePost(1)));
    await settle(t);
    expect(find.text('New strings day'), findsNothing);
    expect(isOn(t, 'Post'), isFalse);
  });

  testWidgets('a post that failed keeps what was written', (t) async {
    await pumpScreen(t, newPost());
    await t.enterText(find.byType(TextField), 'New strings day');
    await t.pump();
    await t.tap(button('Post'));
    creates.answer.complete(ApiResult.failure(ApiErrorModel(message: 'no')));
    await settle(t);
    expect(find.text('New strings day'), findsOneWidget);
    expect(isOn(t, 'Post'), isTrue);
  });

  testWidgets('a shared song is named above the caption, not in it', (t) async {
    await pumpScreen(
      t,
      newPost(caption: 'Undertow', platform: 'spotify', url: 'https://x.test'),
    );
    expect(find.text('Undertow'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '');
    await t.enterText(find.byType(TextField), 'This one');
    await t.pump();
    await t.tap(button('Post'));
    expect(creates.sent!.sourceUrl, 'https://x.test');
  });

  testWidgets('removing a photo in an edit drops it from what is kept', (
    t,
  ) async {
    await pumpScreen(
      t,
      editPost(
        samplePost(
          1,
          media: ['https://cdn.test/a.jpg', 'https://cdn.test/b.jpg'],
        ),
      ),
    );
    await t.tap(
      find
          .byWidgetPredicate((w) => w is RiffIcon && w.icon == RiffIcons.close)
          .first,
    );
    await t.pump();
    await t.tap(button('Update'));
    await settle(t);
    expect(updates.sent![#keepMedia], ['https://cdn.test/b.jpg']);
  });

  testWidgets('an edit that fails stays open and says so, even when the '
      'server gives no reason', (t) async {
    updates.answer = ApiResult.failure(ApiErrorModel(errors: []));
    await pumpScreen(t, editPost(samplePost(1)));
    await t.tap(button('Update'));
    await settle(t);
    expect(find.text('Failed to update post.'), findsOneWidget);
    expect(find.byType(UpdatePostScreen), findsOneWidget);
  });

  testWidgets('a share can only have its caption edited', (t) async {
    await pumpScreen(t, editPost(samplePost(1, original: samplePost(9))));
    expect(find.byType(SharedPostCard), findsOneWidget);
    expect(find.bySemanticsLabel('Open camera'), findsNothing);

    await pumpScreen(t, editPost(samplePost(2, originalDeleted: true)));
    expect(find.bySemanticsLabel('Open camera'), findsNothing);
  });

  testNothingOverflows(
    'a new post with photos and a song',
    (
      t, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) => pumpScreen(
      t,
      newPost(
        caption: 'Undertow',
        platform: 'spotify',
        url: 'https://x.test',
        media: [for (var i = 0; i < kMaxPostMedia - 1; i++) '/tmp/$i.jpg'],
      ),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    ),
  );
}
