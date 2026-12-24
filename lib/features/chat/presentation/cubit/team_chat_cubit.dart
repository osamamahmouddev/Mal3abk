import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_message_page_model.dart';
import '../../data/models/send_chat_message_request.dart';
import '../../../teams/data/apis/teams_api_service.dart';
import '../../../teams/data/models/team_member_model.dart';
import '../../../teams/data/models/team_profile_model.dart';

class TeamChatState {
  const TeamChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isMuted = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.replyTo,
    this.typingUserName,
    this.teamName,
    this.members = const [],
    this.error,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatMessageModel? replyTo;
  final String? typingUserName;
  final String? teamName;
  final List<TeamMemberModel> members;
  final String? error;

  TeamChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    bool? isLoadingMore,
    bool? hasMore,
    ChatMessageModel? replyTo,
    bool clearReply = false,
    String? typingUserName,
    bool clearTypingUser = false,
    String? teamName,
    List<TeamMemberModel>? members,
    String? error,
    bool clearError = false,
  }) => TeamChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    replyTo: clearReply ? null : replyTo ?? this.replyTo,
    typingUserName: clearTypingUser
        ? null
        : typingUserName ?? this.typingUserName,
    teamName: teamName ?? this.teamName,
    members: members ?? this.members,
    error: clearError ? null : error ?? this.error,
  );
}

class TeamChatCubit extends Cubit<TeamChatState>
    with SafeEmitCubitMixin<TeamChatState> {
  /// The error the screen answers with a full retry view.
  static const loadFailed = 'chat.errors.load';

  TeamChatCubit({
    required this.api,
    required this.realtime,
    required this.teamsApi,
  }) : super(const TeamChatState()) {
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
  final TeamsApiService teamsApi;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;
  late final StreamSubscription<ChatReactionUpdate> _reactionSubscription;
  late final StreamSubscription<ChatTypingUpdate> _typingSubscription;
  String? _teamId;
  DateTime? _nextBeforeUtc;
  String? _nextBeforeId;

  Future<void> load(String teamId) async {
    _teamId = teamId;
    emitIfOpen(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        api.getTeamMessages(teamId, pageSize: 20),
        api.getTeamMute(teamId),
        teamsApi.getTeamProfile(teamId),
      ]);
      final page = results[0] as ChatMessagePageModel;
      final mute = results[1] as ChatMuteModel;
      final profile = results[2] as TeamProfileModel;
      emitIfOpen(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
          teamName: profile.name,
          members: profile.roster,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
      await api.markTeamRead(teamId);
      await realtime.joinTeamChat(teamId);
    } catch (_) {
      emitIfOpen(state.copyWith(isLoading: false, error: loadFailed));
    }
  }

  Future<void> loadOlder() async {
    final teamId = _teamId;
    if (teamId == null ||
        state.isLoadingMore ||
        !state.hasMore ||
        _nextBeforeUtc == null ||
        _nextBeforeId == null) {
      return;
    }
    emitIfOpen(state.copyWith(isLoadingMore: true));
    try {
      final page = await api.getTeamMessages(
        teamId,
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

  /// True once the message went out; the screen keeps the text otherwise.
  Future<bool> send(
    String body, {
    List<String> mentionedUserIds = const [],
    List<String> mentionedTeamIds = const [],
  }) async {
    final teamId = _teamId;
    final text = body.trim();
    if (teamId == null || text.isEmpty || state.isSending) return false;
    emitIfOpen(state.copyWith(isSending: true, clearError: true));
    try {
      final message = await api.sendTeamMessage(
        teamId,
        SendChatMessageRequest(
          body: text,
          replyToMessageId: state.replyTo?.id,
          mentionedUserIds: mentionedUserIds,
          mentionedTeamIds: mentionedTeamIds,
        ),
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
          isGlobal: false,
          teamId: teamId,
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
      emitIfOpen(state.copyWith(isSending: false, clearReply: true));
      return true;
    } catch (_) {
      emitIfOpen(state.copyWith(isSending: false, error: 'chat.errors.send'));
      return false;
    }
  }

  Future<void> toggleMute() async {
    final teamId = _teamId;
    if (teamId == null) return;
    emitIfOpen(state.copyWith(clearError: true));
    try {
      if (state.isMuted) {
        await api.clearTeamMute(teamId);
        emitIfOpen(state.copyWith(isMuted: false));
      } else {
        final mute = await api.setTeamMute(teamId);
        emitIfOpen(state.copyWith(isMuted: mute.isMuted));
      }
    } catch (_) {
      emitIfOpen(state.copyWith(error: 'chat.errors.action'));
    }
  }

  void replyTo(ChatMessageModel message) =>
      emitIfOpen(state.copyWith(replyTo: message));
  void clearReply() => emitIfOpen(state.copyWith(clearReply: true));

  Future<void> toggleReaction(ChatMessageModel message, String reaction) async {
    final current = message.reactions
        .where((item) => item.reactedByMe)
        .firstOrNull;
    emitIfOpen(state.copyWith(clearError: true));
    try {
      final result = current?.reaction == reaction
          ? await api.clearReaction(message.id)
          : await api.setReaction(message.id, reaction);
      _replaceReactions(message.id, result.items);
    } catch (_) {
      emitIfOpen(state.copyWith(error: 'chat.errors.action'));
    }
  }

  void setTyping(bool value) => realtime.sendTeamTyping(_teamId ?? '', value);

  void _replaceReactions(String messageId, List<ChatReactionModel> reactions) {
    emitIfOpen(
      state.copyWith(
        messages: [
          for (final message in state.messages)
            if (message.id == messageId)
              message.copyWithReactions(reactions)
            else
              message,
        ],
      ),
    );
  }

  void _onReaction(ChatReactionUpdate update) {
    if (!update.isGlobal && update.teamId == _teamId) {
      _replaceReactions(update.messageId, [
        for (final item in update.items)
          ChatReactionModel(
            reaction: item.reaction,
            count: item.count,
            reactedByMe: item.reactedByMe,
          ),
      ]);
    }
  }

  void _onTyping(ChatTypingUpdate update) {
    if (!update.isGlobal && update.teamId == _teamId) {
      emitIfOpen(
        state.copyWith(
          typingUserName: update.isTyping ? update.displayName : null,
          clearTypingUser: !update.isTyping,
        ),
      );
    }
  }

  void _onCreated(ChatMessageUpdate update) {
    if (_teamId == null ||
        update.isGlobal ||
        update.teamId != _teamId ||
        state.messages.any((message) => message.id == update.id)) {
      return;
    }
    final message = ChatMessageModel(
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
    );
    emitIfOpen(state.copyWith(messages: [...state.messages, message]));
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
    if (update.roomId == null ||
        state.messages.any((message) => message.roomId == update.roomId)) {
      emitIfOpen(state.copyWith(error: 'chat.errors.banned'));
    } else {
      return;
    }
  }

  @override
  Future<void> close() async {
    final teamId = _teamId;
    if (teamId != null) await realtime.leaveTeamChat(teamId);
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    await _reactionSubscription.cancel();
    await _typingSubscription.cancel();
    return super.close();
  }
}
