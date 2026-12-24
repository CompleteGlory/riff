import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';

/// Stand-in cubits and sample data for tests of the chat screens' appearance.
///
/// The cubits emit exactly the state they are given and answer nothing else, so
/// a screen can be put into any state without a repository or a socket.
class FakeChatCubit extends Cubit<ChatState> implements ChatCubit {
  FakeChatCubit(this.seed) : super(ChatLoading());

  final ChatState seed;
  final calls = <Symbol>[];

  @override
  Future<void> open(Conversation conversation) async => emit(seed);

  void show(ChatState state) => emit(state);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    return Future<void>.value();
  }
}

class FakeChatsListCubit extends Cubit<ChatsListState>
    implements ChatsListCubit {
  FakeChatsListCubit(super.state);

  @override
  bool get isShowingCached => false;

  @override
  DateTime? get cacheSavedAt => null;

  @override
  Future<void> load() async {}

  @override
  Future<void> refresh() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

const me = MessageSender(id: 'me', username: 'omar.lowend');
const nour = MessageSender(id: 'nour', username: 'nour.tenor');
const salma = MessageSender(id: 'salma', username: 'salma.keys');

/// Mid-morning, so a few minutes either way never crosses midnight.
final chatDay = DateTime(2026, 8, 2, 9, 30);

ChatMessage chatMessage(
  String id, {
  MessageSender sender = nour,
  String? text,
  MessageType type = MessageType.text,
  DateTime? at,
  MessageStatus status = MessageStatus.read,
  MessageDelivery delivery = MessageDelivery.complete,
  RepliedMessage? replyTo,
  List<MessageReaction> reactions = const [],
  bool isDeleted = false,
  bool isEdited = false,
  int? duration,
  String? fileName,
}) => ChatMessage(
  id: id,
  conversationId: 'c1',
  type: type,
  content: text,
  mediaUrl: type == MessageType.text ? null : 'https://cdn.example/$id',
  fileName: fileName,
  duration: duration,
  isDeleted: isDeleted,
  createdAt: at ?? chatDay,
  sender: sender,
  status: status,
  editedAt: isEdited ? chatDay : null,
  reactions: reactions,
  replyTo: replyTo,
  clientId: delivery == MessageDelivery.complete ? null : 'client-$id',
  delivery: delivery,
);

Conversation directChat({
  String id = 'c1',
  String name = 'nour.tenor',
  bool isRequest = false,
  bool isOnline = true,
  int unread = 0,
  ChatMessage? latest,
}) => Conversation(
  id: id,
  type: 'direct',
  isRequest: isRequest,
  createdAt: chatDay,
  participants: const [],
  otherUser: ConversationOtherUser(
    id: name,
    username: name,
    fullName: name,
    isOnline: isOnline,
  ),
  latestMessage: latest,
  lastMessageAt: latest?.createdAt,
  unreadCount: unread,
);

Conversation groupChat({String? description}) => Conversation(
  id: 'g1',
  type: 'group',
  name: 'Sunday jam',
  description: description,
  isRequest: false,
  createdAt: chatDay,
  participants: const [
    ChatParticipant(
      userId: 'me',
      role: 'admin',
      isRequest: false,
      username: 'omar.lowend',
      fullName: 'Omar Khalil',
    ),
    ChatParticipant(
      userId: 'salma',
      role: 'member',
      isRequest: false,
      username: 'salma.keys',
      fullName: 'Salma Wahba',
    ),
    ChatParticipant(
      userId: 'nour',
      role: 'member',
      isRequest: false,
      username: 'nour.tenor',
      fullName: 'Nour Adel',
    ),
  ],
);

/// One thread holding every way a message can look. Newest first, as the
/// screen expects.
List<ChatMessage> everyKindOfMessage() {
  var minute = 0;
  DateTime next() => chatDay.add(Duration(minutes: minute++));
  const question = RepliedMessage(
    id: 'q',
    senderId: 'nour',
    senderName: 'nour.tenor',
    content: 'Can you make soundcheck at 6?',
  );
  return [
    chatMessage('a', text: 'You still good for Friday?', at: next()),
    chatMessage(
      'b',
      sender: me,
      text: 'Yes. Learning the bridge now',
      at: next(),
    ),
    chatMessage('v1', type: MessageType.audio, duration: 42, at: next()),
    chatMessage(
      'v2',
      sender: me,
      type: MessageType.audio,
      duration: 24,
      at: next(),
    ),
    chatMessage(
      'q',
      text: question.content,
      at: next(),
      reactions: const [
        MessageReaction(emoji: '🔥', userId: 'me'),
        MessageReaction(emoji: '🔥', userId: 'salma'),
      ],
    ),
    chatMessage(
      'r',
      sender: me,
      text: 'Six works',
      replyTo: question,
      at: next(),
    ),
    chatMessage(
      'r2',
      text: 'Send me a clip when you have it',
      replyTo: const RepliedMessage(
        id: 'b',
        senderId: 'me',
        content: 'Yes. Learning the bridge now',
      ),
      at: next(),
    ),
    chatMessage(
      'f',
      sender: me,
      type: MessageType.file,
      fileName: 'Friday set list.pdf',
      status: MessageStatus.delivered,
      at: next(),
    ),
    chatMessage('d', isDeleted: true, at: next()),
    chatMessage('e', text: 'Moved it up a fourth', isEdited: true, at: next()),
    chatMessage(
      'p',
      sender: me,
      text: 'On my way with the small amp',
      delivery: MessageDelivery.pending,
      at: next(),
    ),
    chatMessage(
      'x',
      sender: me,
      text: 'Need a DI box?',
      delivery: MessageDelivery.failed,
      at: next(),
    ),
  ].reversed.toList();
}
