import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/widgets/riff_layout.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/app_theme.dart';
import 'package:riff/features/home/chat/UI/chat_detail_screen.dart';
import 'package:riff/features/home/chat/UI/chats_list_screen.dart';
import 'package:riff/features/home/chat/UI/create_group_screen.dart';
import 'package:riff/features/home/chat/UI/group_details_screen.dart';
import 'package:riff/features/home/chat/UI/widgets/message_bubble.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/user_search_cubit.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/features/home/search/data/repos/search_repo.dart';
import 'package:riff/generated/l10n.dart';

import '../../../../helpers/pump_screen.dart'
    show duoClosed, duoOpen, useWindow;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/chat_fixtures.dart';

class _NoSearch implements SearchRepo {
  @override
  Future<List<SearchUser>> searchUsers(String query) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// See chat_screens_test.md for what this covers and why.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'userId': 'me'});
    // The recorder and the voice note players talk to plugins on creation.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'com.llfbandit.record/messages',
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
    getIt.registerFactory<UserSearchCubit>(() => UserSearchCubit(_NoSearch()));
  });

  tearDown(() => getIt.unregister<UserSearchCubit>());

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    ChatCubit? chat,
    ChatsListState? list,
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    useWindow(tester, size);
    await tester.pumpWidget(
      RiffScale(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<ChatsListCubit>(
              create: (_) => FakeChatsListCubit(
                list ?? ChatsListLoaded(conversations: [], requests: []),
              ),
            ),
            if (chat != null) BlocProvider<ChatCubit>.value(value: chat),
          ],
          child: MaterialApp(
            theme: brightness == Brightness.dark ? darkTheme() : lightTheme(),
            locale: Locale(language),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: child!,
            ),
            home: screen,
          ),
        ),
      ),
    );
    // Not pumpAndSettle: a message being sent shows a spinner, which never
    // settles.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  FakeChatCubit chatWith(
    List<ChatMessage> messages, {
    Conversation? conversation,
    ChatMessage? editing,
    ChatMessage? replyingTo,
  }) => FakeChatCubit(
    ChatLoaded(
      conversation: conversation ?? directChat(),
      messages: messages,
      editingMessage: editing,
      replyingTo: replyingTo,
    ),
  );

  MessageBubble bubble(WidgetTester tester, String id) => tester
      .widgetList<MessageBubble>(find.byType(MessageBubble))
      .firstWhere((b) => b.message.id == id);

  group('runs of messages', () {
    testWidgets('only the last message of a run shows the time', (
      tester,
    ) async {
      final at = chatDay;
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([
          chatMessage('3', text: 'three', sender: me, at: at),
          chatMessage('2', text: 'two', at: at),
          chatMessage('1', text: 'one', at: at),
        ]),
      );

      expect(bubble(tester, '1').startsRun, isTrue);
      expect(bubble(tester, '1').endsRun, isFalse);
      expect(bubble(tester, '2').startsRun, isFalse);
      expect(bubble(tester, '2').endsRun, isTrue);
      expect(bubble(tester, '3').startsRun, isTrue);
      expect(find.text('09:30'), findsNWidgets(2));
    });

    testWidgets('a five minute gap starts a new run', (tester) async {
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([
          chatMessage(
            '2',
            text: 'two',
            at: chatDay.add(const Duration(minutes: 5)),
          ),
          chatMessage('1', text: 'one'),
        ]),
      );

      expect(bubble(tester, '1').endsRun, isTrue);
      expect(bubble(tester, '2').startsRun, isTrue);
    });

    testWidgets('each day is labelled once', (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 0, 1);
      final yesterday = DateTime(now.year, now.month, now.day - 1, 23, 59);
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([
          chatMessage('3', text: 'three', at: today),
          chatMessage('2', text: 'two', at: today),
          chatMessage('1', text: 'one', at: yesterday),
        ]),
      );

      expect(find.text(S.current.chatDayToday), findsOneWidget);
      expect(find.text(S.current.chatDayYesterday), findsOneWidget);
      // Two minutes apart, but not one run: a day label sits between them.
      expect(bubble(tester, '1').endsRun, isTrue);
      expect(bubble(tester, '2').startsRun, isTrue);
    });

    testWidgets('a failed message inside a run still says so', (tester) async {
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([
          chatMessage('2', text: 'two', sender: me),
          chatMessage(
            '1',
            text: 'one',
            sender: me,
            delivery: MessageDelivery.failed,
          ),
        ]),
      );

      expect(bubble(tester, '1').endsRun, isFalse);
      expect(find.text(S.current.messageNotSentTapRetry), findsOneWidget);
    });
  });

  for (final language in ['en', 'ar']) {
    testWidgets('times and retry stay with their bubble ($language)', (
      tester,
    ) async {
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        language: language,
        chat: chatWith([
          chatMessage(
            '3',
            text: 'three',
            sender: me,
            delivery: MessageDelivery.failed,
          ),
          chatMessage('2', text: 'two two two two two', sender: me),
          chatMessage('1', text: 'one one one one one'),
        ]),
      );

      // Mine on the right and theirs on the left, whatever the language.
      final width = tester.getSize(find.byType(ChatDetailScreen)).width;
      expect(tester.getCenter(find.text('09:30')).dx, lessThan(width / 2));
      expect(
        tester.getCenter(find.text('three')).dx,
        greaterThan(width * 3 / 4),
      );
      expect(
        tester.getCenter(find.text(S.current.messageNotSentTapRetry)).dx,
        greaterThan(width / 2),
      );
    });
  }

  group('the composer', () {
    testWidgets('is one line tall until there is more to show', (tester) async {
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([chatMessage('1', text: 'one')]),
      );
      final field = find.byType(TextField);
      final oneLine = tester.getSize(field).height;
      expect(oneLine, lessThan(56));

      await tester.enterText(field, 'a\nb\nc');
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getSize(field).height, greaterThan(oneLine + 20));

      await tester.enterText(field, '');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('offers the mic when empty and send once there is text', (
      tester,
    ) async {
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([chatMessage('1', text: 'one')]),
      );
      expect(find.byKey(const ValueKey('mic')), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'On my way');
      // One frame to start the switcher's fade, one to finish it, and one for
      // it to drop the faded-out mic.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byKey(const ValueKey('send')), findsOneWidget);
      expect(find.byKey(const ValueKey('mic')), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('editing fills the field, hides the camera and can be saved', (
      tester,
    ) async {
      final original = chatMessage('1', text: 'one', sender: me);
      final chat = chatWith([original], editing: original);
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chat,
      );

      expect(find.text(S.current.editingMessageTitle), findsOneWidget);
      expect(find.bySemanticsLabel(S.current.takePhotoOrVideo), findsNothing);
      expect(find.byKey(const ValueKey('saveEdit')), findsOneWidget);
    });

    testWidgets('replying names who is being answered', (tester) async {
      final original = chatMessage('1', text: 'one');
      await pump(
        tester,
        ChatDetailScreen(conversation: directChat()),
        chat: chatWith([original], replyingTo: original),
      );

      expect(
        find.text(S.current.replyingToLabel('nour.tenor')),
        findsOneWidget,
      );
    });
  });

  testWidgets('a request is answered with the buttons, not the composer', (
    tester,
  ) async {
    final request = directChat(isRequest: true);
    final chat = chatWith([
      chatMessage('1', text: 'Do you teach?'),
    ], conversation: request);
    await pump(tester, ChatDetailScreen(conversation: request), chat: chat);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text(S.current.acceptBtn));
    await tester.pump();
    expect(chat.calls, contains(#acceptRequest));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a conversation that will not load can be retried', (
    tester,
  ) async {
    final chat = FakeChatCubit(ChatError('boom'));
    await pump(
      tester,
      ChatDetailScreen(conversation: directChat()),
      chat: chat,
    );

    expect(find.text(S.current.somethingWentWrong), findsOneWidget);
    expect(find.text('boom'), findsNothing);
    expect(find.text(S.current.retryBtn), findsOneWidget);
  });

  // An overflow throws while laying out, so building each screen is the check.
  // The small phone with text at 1.6x is where rows run out of room first.
  group('nothing overflows', () {
    final list = ChatsListLoaded(
      conversations: [
        directChat(
          unread: 120,
          latest: chatMessage('1', text: 'Can you make soundcheck at 6?' * 3),
        ),
        directChat(id: 'c2', name: 'a.very.long.username.for.one.person'),
      ],
      requests: [directChat(id: 'c3', isRequest: true)],
    );
    final screens = <String, (Widget Function(), ChatCubit Function()?)>{
      'conversation': (
        () => ChatDetailScreen(conversation: directChat()),
        () => chatWith(everyKindOfMessage()),
      ),
      'group conversation': (
        () => ChatDetailScreen(conversation: groupChat()),
        () => chatWith(everyKindOfMessage(), conversation: groupChat()),
      ),
      'empty conversation': (
        () => ChatDetailScreen(conversation: directChat()),
        () => chatWith([]),
      ),
      'message request': (
        () => ChatDetailScreen(conversation: directChat(isRequest: true)),
        () => chatWith([
          chatMessage('1', text: 'Do you teach?'),
        ], conversation: directChat(isRequest: true)),
      ),
      'chat list': (() => const ChatsListScreen(), null),
      'new group': (() => const CreateGroupScreen(), null),
      'group info': (() => GroupDetailsScreen(conversation: groupChat()), null),
    };
    const settings = <String, (Brightness, String, double, Size)>{
      'dark': (Brightness.dark, 'en', 1, Size(393, 852)),
      'iPhone Duo closed': (Brightness.dark, 'en', 1.0, duoClosed),
      'iPhone Duo open': (Brightness.dark, 'en', 1.0, duoOpen),
      'light, small phone, large text': (
        Brightness.light,
        'en',
        1.6,
        Size(320, 568),
      ),
      'Arabic': (Brightness.dark, 'ar', 1, Size(393, 852)),
    };

    for (final MapEntry(key: name, value: (build, chat)) in screens.entries) {
      for (final MapEntry(key: setting, value: (theme, language, scale, size))
          in settings.entries) {
        testWidgets('$name, $setting', (tester) async {
          await pump(
            tester,
            build(),
            chat: chat?.call(),
            list: list,
            brightness: theme,
            language: language,
            textScale: scale,
            size: size,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
