# `chat_screens_test.dart`

## What it covers

The redesigned chat and group screens, in every state a user can meet them in.

| Group | What must hold |
| --- | --- |
| runs of messages | name on the first of a run, time on the last; five minutes or a new day starts another run; each day is labelled once; a failed message says so even mid-run |
| times and retry stay with their bubble | yours on the right and theirs on the left, in English **and** Arabic |
| the composer | one line tall when empty, grows with the text; mic or send, never both; edit and reply banners |
| request, error | Accept reaches the cubit; an error offers Retry and never shows the raw message |
| nothing overflows | seven screens, each in dark, in light on a 320 pt phone with 1.6x text, and in Arabic |

## What's mocked

`test/helpers/chat_fixtures.dart` has `FakeChatCubit` and `FakeChatsListCubit`,
which emit exactly the state they are given, and `everyKindOfMessage()`, one
thread holding every way a message can look. Add new message states there and
the overflow tests pick them up.

The recorder and audio player channels answer null; both plugins are called as
soon as the screen is built.

## Two bugs these exist for

Both were only found by looking at a rendered screen. Nothing threw.

- **The empty compose box was four lines tall.** A `Container` with an
  `alignment` expands to its `maxHeight`.
- **In Arabic, times sat under the wrong end of the bubble.** Bubbles are
  placed with the physical `Alignment.centerRight`, but the `Row` and `Column`
  around them follow the language. They now say `TextDirection.ltr`; what is
  inside a bubble still follows the language.

## Gotchas

- Not `pumpAndSettle`: a message being sent shows a spinner, which never settles.
- Swapping the mic for the send button takes three pumps: start the fade, finish
  it, drop the old button.
- Clear the field and pump four seconds before a test that typed ends, or the
  "stopped typing" timer is still pending.
