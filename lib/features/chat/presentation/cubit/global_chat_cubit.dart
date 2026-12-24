import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/send_chat_message_request.dart';

class GlobalChatState {
  const GlobalChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isMuted = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.error,
    this.typingUserName,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final String? typingUserName;

  GlobalChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    bool clearError = false,
    String? typingUserName,
    bool clearTypingUser = false,
  }) => GlobalChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    error: clearError ? null : error ?? this.error,
    typingUserName: clearTypingUser
        ? null
        : typingUserName ?? this.typingUserName,
  );
}

class GlobalChatCubit extends Cubit<GlobalChatState>
    with SafeEmitCubitMixin<GlobalChatState> {
  /// The error the screen answers with a full retry view.
  static const loadFailed = 'chat.errors.load';

  GlobalChatCubit({required this.api, required this.realtime})
    : super(const GlobalChatState()) {
    _messageSubscription = realtime.chatMessageUpdates.listen(_onCreated);
    _deletedSubscription = realtime.chatMessageDeletedUpdates.listen(
      _onDeleted,
    );
    _bannedSubscription = realtime.chatUserBannedUpdates.listen(_onBanned);
    _reactionSubscription = realtime.chatReactionUpdates.listen(_onReaction);
    _typingSubscription = realtime.chatTypingUpdates.listen(_onTyping);
  }

  final ChatApiService api;
  final RealtimeService realtime;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;
  late final StreamSubscription<ChatReactionUpdate> _reactionSubscription;
  late final StreamSubscription<ChatTypingUpdate> _typingSubscription;
  DateTime? _nextBeforeUtc;
  String? _nextBeforeId;

  Future<void> load() async {
    emitIfOpen(state.copyWith(isLoading: true, clearError: true));
    try {
      final page = await api.getGlobalMessages(pageSize: 20);
      final mute = await api.getGlobalMute();
      emitIfOpen(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
      await api.markGlobalRead();
      await realtime.joinGlobalChat();
    } catch (_) {
      emitIfOpen(state.copyWith(isLoading: false, error: loadFailed));
    }
  }

  Future<void> loadOlder() async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        _nextBeforeUtc == null ||
        _nextBeforeId == null) {
      return;
    }
    emitIfOpen(state.copyWith(isLoadingMore: true));
    try {
      final page = await api.getGlobalMessages(
        beforeUtc: _nextBeforeUtc!.toIso8601String(),
        beforeId: _nextBeforeId,
        pageSize: 20,
      );
      final older = page.items.reversed.toList();
      emitIfOpen(
        state.copyWith(
          messages: [...older, ...state.messages],
          isLoadingMore: false,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
    } catch (_) {
      emitIfOpen(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> toggleReaction(ChatMessageModel message, String reaction) async {
    final current = message.reactions
        .where((item) => item.reactedByMe)
        .firstOrNull;
    emitIfOpen(state.copyWith(clearError: true));
    try {
      final result = current?.reaction == reaction
          ? await api.clearReaction(message.id)
          : await api.setReaction(message.id, reaction);
      emitIfOpen(
        state.copyWith(
          messages: [
            for (final item in state.messages)
              if (item.id == message.id)
                item.copyWithReactions(result.items)
              else
                item,
          ],
        ),
      );
    } catch (_) {
      emitIfOpen(state.copyWith(error: 'chat.errors.action'));
    }
  }

  void setTyping(bool value) => realtime.sendGlobalTyping(value);

  void _onReaction(ChatReactionUpdate update) {
    if (update.isGlobal) {
      emitIfOpen(
        state.copyWith(
          messages: [
            for (final message in state.messages)
              if (message.id == update.messageId)
                message.copyWithReactions([
                  for (final item in update.items)
                    ChatReactionModel(
                      reaction: item.reaction,
                      count: item.count,
                      reactedByMe: item.reactedByMe,
                    ),
                ])
              else
                message,
          ],
        ),
      );
    }
  }

  void _onTyping(ChatTypingUpdate update) {
    if (update.isGlobal) {
      emitIfOpen(
        state.copyWith(
          typingUserName: update.isTyping ? update.displayName : null,
          clearTypingUser: !update.isTyping,
        ),
      );
    }
  }

  Future<void> toggleMute() async {
    emitIfOpen(state.copyWith(clearError: true));
    try {
      if (state.isMuted) {
        await api.clearGlobalMute();
        emitIfOpen(state.copyWith(isMuted: false));
      } else {
        final mute = await api.setGlobalMute();
        emitIfOpen(state.copyWith(isMuted: mute.isMuted));
      }
    } catch (_) {
      emitIfOpen(state.copyWith(error: 'chat.errors.action'));
    }
  }

  /// True once the message went out; the screen keeps the text otherwise.
  Future<bool> send(String body) async {
    final text = body.trim();
    if (text.isEmpty || state.isSending) return false;
    emitIfOpen(state.copyWith(isSending: true, clearError: true));
    try {
      final message = await api.sendGlobalMessage(
        SendChatMessageRequest(body: text),
      );
      _onCreated(
        ChatMessageUpdate(
          id: message.id,
          roomId: message.roomId,
          senderUserId: message.senderUserId,
          senderName: message.senderName,
          isMine: true,
          body: message.body,
          createdAtUtc: message.createdAtUtc,
          isGlobal: true,
          replyToMessageId: message.replyToMessageId,
          mentions: message.mentions
              .map(
                (mention) => ChatMentionUpdate(
                  targetId: mention.targetId,
                  type: mention.type,
                ),
              )
              .toList(growable: false),
        ),
      );
      emitIfOpen(state.copyWith(isSending: false));
      return true;
    } catch (_) {
      emitIfOpen(state.copyWith(isSending: false, error: 'chat.errors.send'));
      return false;
    }
  }

  void _onCreated(ChatMessageUpdate update) {
    if (!update.isGlobal ||
        state.messages.any((message) => message.id == update.id)) {
      return;
    }
    emitIfOpen(
      state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            id: update.id,
            roomId: update.roomId,
            senderUserId: update.senderUserId,
            senderName: update.senderName,
            isMine: update.isMine,
            body: update.body,
            createdAtUtc: update.createdAtUtc,
            isDeleted: false,
            replyToMessageId: update.replyToMessageId,
            mentions: update.mentions
                .map(
                  (mention) => ChatMentionModel(
                    targetId: mention.targetId,
                    type: mention.type,
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  void _onDeleted(ChatMessageDeletedUpdate update) {
    final messages = state.messages
        .where((message) => message.id != update.messageId)
        .toList();
    if (messages.length != state.messages.length) {
      emitIfOpen(state.copyWith(messages: messages));
    }
  }

  void _onBanned(ChatUserBannedUpdate update) {
    if (update.roomId == null) {
      emitIfOpen(state.copyWith(error: 'chat.errors.banned'));
    }
  }

  @override
  Future<void> close() async {
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    await _reactionSubscription.cancel();
    await _typingSubscription.cancel();
    return super.close();
  }
}
