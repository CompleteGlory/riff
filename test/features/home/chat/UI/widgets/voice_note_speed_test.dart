import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/features/home/chat/UI/widgets/message_bubble.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/voice_note_playback.dart';
import 'package:riff/generated/l10n.dart';

/// See voice_note_speed_test.md for what this covers and why.
void main() {
  const channel = MethodChannel('xyz.luan/audioplayers');
  const global = MethodChannel('xyz.luan/audioplayers.global');
  const codec = StandardMethodCodec();

  /// Every rate the plugin was asked for, in order.
  late List<double> rates;

  setUp(() async {
    VoiceNotePlayback.resetInstanceForTest();
    rates = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    void mockEvents(String name) => messenger.setMockMethodCallHandler(
        MethodChannel(name), (_) async => null);

    mockEvents('xyz.luan/audioplayers.global/events');
    messenger.setMockMethodCallHandler(global, (_) async => null);
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      final events = 'xyz.luan/audioplayers/events/${args['playerId']}';
      if (call.method == 'create') mockEvents(events);
      if (call.method == 'setPlaybackRate') {
        rates.add(args['playbackRate'] as double);
      }
      if (call.method.startsWith('setSource')) {
        // play() waits for this event before starting.
        messenger.handlePlatformMessage(
          events,
          codec.encodeSuccessEnvelope(
              {'event': 'audio.onPrepared', 'value': true}),
          (_) {},
        );
      }
      return null;
    });

    // The plugin initialises itself once per process; doing it here keeps that
    // off the fake clock of whichever test runs first.
    await AudioPlayer.global.ensureInitialized();
  });

  ChatMessage note(String id) => ChatMessage(
        id: id,
        conversationId: 'c1',
        type: MessageType.audio,
        mediaUrl: 'https://cdn.example/$id.m4a',
        duration: 24,
        isDeleted: false,
        createdAt: DateTime(2026, 8, 2, 12),
        sender: const MessageSender(id: 'u1'),
      );

  Future<void> pumpNotes(WidgetTester tester, List<ChatMessage> notes) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: Column(children: [
              for (final n in notes) MessageBubble(message: n, isMe: true),
            ]),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Lets the player catch up. Its shared setup finishes on the real event
  /// loop, which pumping alone never turns.
  Future<void> settlePlayer(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Finder speedButton() => find.byKey(MessageBubble.speedTapKey);

  testWidgets('tapping steps the label through 1x, 1.5x and 2x',
      (tester) async {
    await pumpNotes(tester, [note('a')]);
    expect(find.text('1×'), findsOneWidget);

    await tester.tap(speedButton());
    await tester.pump();
    expect(find.text('1.5×'), findsOneWidget);

    await tester.tap(speedButton());
    await tester.pump();
    expect(find.text('2×'), findsOneWidget);
    expect(rates, isEmpty, reason: 'nothing is playing yet');
  });

  testWidgets('every note on screen shows the same speed', (tester) async {
    await pumpNotes(tester, [note('a'), note('b')]);

    await tester.tap(speedButton().first);
    await tester.pump();

    expect(find.text('1.5×'), findsNWidgets(2));
  });

  testWidgets('a note starts at the chosen speed and follows a change',
      (tester) async {
    await pumpNotes(tester, [note('a')]);
    await tester.tap(speedButton());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await settlePlayer(tester);
    expect(rates, [1.5]);

    await tester.tap(speedButton());
    await settlePlayer(tester);
    expect(rates, [1.5, 2.0]);

    await tester.pumpWidget(const SizedBox());
  });
}
