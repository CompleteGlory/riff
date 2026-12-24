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

  /// Every call the player got, with where a seek went to.
  late List<String> calls;

  /// Sends the plugin's events for the one player on screen.
  late void Function(String event, [Object? value]) emit;

  setUp(() async {
    VoiceNotePlayback.resetInstanceForTest();
    rates = [];
    calls = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    void mockEvents(String name) => messenger.setMockMethodCallHandler(
        MethodChannel(name), (_) async => null);

    mockEvents('xyz.luan/audioplayers.global/events');
    messenger.setMockMethodCallHandler(global, (_) async => null);
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      final events = 'xyz.luan/audioplayers/events/${args['playerId']}';
      void send(String event, [Object? value]) =>
          messenger.handlePlatformMessage(
            events,
            codec.encodeSuccessEnvelope({'event': event, 'value': value}),
            (_) {},
          );
      emit = send;
      calls.add(
        call.method == 'seek' ? 'seek ${args['position']}' : call.method,
      );
      if (call.method == 'create') mockEvents(events);
      if (call.method == 'seek') send('audio.onSeekComplete');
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

    await tester.tap(find.byKey(MessageBubble.playTapKey));
    await settlePlayer(tester);
    expect(rates, [1.5]);

    await tester.tap(speedButton());
    await settlePlayer(tester);
    expect(rates, [1.5, 2.0]);

    await tester.pumpWidget(const SizedBox());
  });

  group('playing from the start again', () {
    // The player lets go of the file at the end, and a seek with no file never
    // returns, so rewinding before playing left the button dead.
    testWidgets('a finished note plays again without seeking first',
        (tester) async {
      await pumpNotes(tester, [note('a')]);
      await tester.tap(find.byKey(MessageBubble.playTapKey));
      await settlePlayer(tester);
      emit('audio.onComplete');
      await settlePlayer(tester);
      calls.clear();

      await tester.tap(find.byKey(MessageBubble.playTapKey));
      await settlePlayer(tester);

      expect(calls, contains('resume'));
      expect(calls.where((c) => c.startsWith('seek')), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('dragging before playing starts from there', (tester) async {
      await pumpNotes(tester, [note('a')]);
      calls.clear();

      await tester.tapAt(
        tester.getCenter(find.bySemanticsLabel('Voice note')),
      );
      await tester.pump();
      expect(calls.where((c) => c.startsWith('seek')), isEmpty);

      await tester.tap(find.byKey(MessageBubble.playTapKey));
      await settlePlayer(tester);

      final seek = calls.singleWhere((c) => c.startsWith('seek'));
      expect(int.parse(seek.split(' ').last), closeTo(12000, 1500));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
