// The chat composer contains runtime styling values from ScreenUtil/theme.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../cubit/global_chat_cubit.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_loading_skeleton_widget.dart';
import 'team_chat_screen.dart';
import 'chat_settings_screen.dart';
import '../widgets/chat_reaction_picker_widget.dart';
import '../widgets/chat_typing_indicator_widget.dart';
import '../../../../core/routes/routes.dart';

class GlobalChatScreen extends StatefulWidget {
  const GlobalChatScreen({super.key});

  @override
  State<GlobalChatScreen> createState() => _GlobalChatScreenState();
}

class _GlobalChatScreenState extends State<GlobalChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final GlobalChatCubit _chatCubit;
  Timer? _typingTimer;
  bool _loadingOlderRequest = false;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<GlobalChatCubit>();
    _scrollController.addListener(() {
      // The list is reversed: older messages are at its far end.
      if (_scrollController.position.extentAfter <= 80 &&
          !_loadingOlderRequest) {
        _loadingOlderRequest = true;
        _chatCubit.loadOlder().whenComplete(() {
          _loadingOlderRequest = false;
        });
      }
    });
  }

  /// Sends [text]; it comes back to the field if it did not go out.
  Future<void> _send(String text) async {
    final sent = await _chatCubit.send(text);
    if (sent || !mounted || _controller.text.isNotEmpty) return;
    _controller.text = text;
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _chatCubit.setTyping(false);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(
      title: Text(
        'chat.global_title'.tr(context: context),
        style: AppTextStyles.font18SemiBold,
      ),
      centerTitle: true,
      backgroundColor: AppColors.pageBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: [
        IconButton(
          tooltip: 'chat.settings.title'.tr(context: context),
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.chatSettings,
            arguments: const ChatSettingsArgs.global(),
          ),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.goldDark,
                  size: 20.w,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'chat.global_rules'.tr(context: context),
                    style: AppTextStyles.font13Regular,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: BlocConsumer<GlobalChatCubit, GlobalChatState>(
            listenWhen: (previous, current) =>
                current.error != null &&
                current.error != previous.error &&
                current.error != GlobalChatCubit.loadFailed,
            listener: (context, state) => AppTopSnackBar.showError(
              context,
              state.error!.tr(context: context),
            ),
            builder: (context, state) {
              if (state.isLoading) {
                return const ChatLoadingSkeletonWidget();
              }
              if (state.messages.isEmpty &&
                  state.error == GlobalChatCubit.loadFailed) {
                return CustomStateWidget(
                  icon: const Icon(Icons.wifi_off_rounded, size: 48),
                  title: state.error!.tr(context: context),
                  description: '',
                  actionText: 'common.retry'.tr(context: context),
                  onActionTap: () => _chatCubit.load(),
                );
              }
              if (state.messages.isEmpty) {
                return ChatEmptyState(
                  title: 'chat.global_empty_title'.tr(context: context),
                  subtitle: 'chat.global_empty_desc'.tr(context: context),
                );
              }
              return ListView.builder(
                controller: _scrollController,
                // Opens on the newest message and stays there as more arrive.
                reverse: true,
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 18.h),
                itemCount:
                    state.messages.length + (state.isLoadingMore ? 1 : 0),
                itemBuilder: (messageContext, index) {
                  if (index == state.messages.length) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Center(
                        child: SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    );
                  }
                  final message =
                      state.messages[state.messages.length - 1 - index];
                  return TweenAnimationBuilder<double>(
                    key: ValueKey(message.id),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 12.h),
                        child: child,
                      ),
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onLongPress: () async {
                        final reaction = await ChatReactionPickerWidget.show(
                          context,
                        );
                        if (reaction != null && context.mounted) {
                          await context.read<GlobalChatCubit>().toggleReaction(
                            message,
                            reaction,
                          );
                        }
                      },
                      child: Align(
                        alignment: message.isMine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: 300.w),
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: message.isMine
                                ? AppColors.brandNavy
                                : AppColors.white,
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: Radius.circular(18.r),
                              topEnd: Radius.circular(18.r),
                              bottomEnd: Radius.circular(
                                message.isMine ? 5.r : 18.r,
                              ),
                              bottomStart: Radius.circular(
                                message.isMine ? 18.r : 5.r,
                              ),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.navyShadow12,
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.senderName ??
                                    'chat.player'.tr(context: context),
                                style: AppTextStyles.font12SemiBold.copyWith(
                                  color: message.isMine
                                      ? AppColors.white60
                                      : AppColors.brandNavy,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                message.body,
                                style: AppTextStyles.font15Regular.copyWith(
                                  color: message.isMine
                                      ? AppColors.textWhite
                                      : AppColors.textPrimary,
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  CairoTime.dayAndTime(
                                    message.createdAtUtc,
                                    context.locale.languageCode,
                                  ),
                                  style: AppTextStyles.font11Regular.copyWith(
                                    color: message.isMine
                                        ? AppColors.onNavyMuted
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              ChatReactionsRow(
                                reactions: [
                                  for (final item in message.reactions)
                                    (
                                      reaction: item.reaction,
                                      count: item.count,
                                      reactedByMe: item.reactedByMe,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        BlocBuilder<GlobalChatCubit, GlobalChatState>(
          buildWhen: (previous, current) =>
              previous.typingUserName != current.typingUserName,
          builder: (context, state) => state.typingUserName == null
              ? const SizedBox.shrink()
              : ChatTypingIndicatorWidget(displayName: state.typingUserName!),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 14.h),
            child: ChatComposer(
              controller: _controller,
              onTextChanged: (value) {
                _typingTimer?.cancel();
                _typingTimer = Timer(const Duration(milliseconds: 250), () {
                  if (mounted) {
                    context.read<GlobalChatCubit>().setTyping(
                      value.trim().isNotEmpty,
                    );
                  }
                });
              },
              onSend: () {
                final text = _controller.text;
                _controller.clear();
                _typingTimer?.cancel();
                context.read<GlobalChatCubit>().setTyping(false);
                _send(text);
              },
            ),
          ),
        ),
      ],
    ),
  );
}
