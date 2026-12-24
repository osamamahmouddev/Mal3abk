import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../cubit/global_chat_cubit.dart';
import '../cubit/team_chat_cubit.dart';
import '../widgets/chat_loading_skeleton_widget.dart';

class ChatSettingsArgs {
  const ChatSettingsArgs.global() : isGlobal = true, teamId = null;
  const ChatSettingsArgs.team(this.teamId) : isGlobal = false;

  final bool isGlobal;
  final String? teamId;
}

class ChatSettingsScreen extends StatelessWidget {
  const ChatSettingsScreen({required this.args, super.key});

  final ChatSettingsArgs args;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBackground,
    appBar: AppBar(
      title: Text(
        'chat.settings.title'.tr(context: context),
        style: AppTextStyles.font18SemiBold,
      ),
      centerTitle: true,
      backgroundColor: AppColors.pageBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    body: SafeArea(
      child: args.isGlobal
          ? BlocConsumer<GlobalChatCubit, GlobalChatState>(
              listenWhen: (previous, current) =>
                  current.error != null && current.error != previous.error,
              listener: (context, state) => AppTopSnackBar.showError(
                context,
                state.error!.tr(context: context),
              ),
              builder: (context, state) => state.isLoading
                  ? const ChatSettingsLoadingSkeletonWidget()
                  : _SettingsContent(args: args),
            )
          : BlocConsumer<TeamChatCubit, TeamChatState>(
              listenWhen: (previous, current) =>
                  current.error != null && current.error != previous.error,
              listener: (context, state) => AppTopSnackBar.showError(
                context,
                state.error!.tr(context: context),
              ),
              builder: (context, state) => state.isLoading
                  ? const ChatSettingsLoadingSkeletonWidget()
                  : _SettingsContent(args: args),
            ),
    ),
  );
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.args});
  final ChatSettingsArgs args;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
    children: [
      _SectionTitle('chat.settings.notifications'.tr(context: context)),
      _SettingsCard(
        child: args.isGlobal
            ? BlocBuilder<GlobalChatCubit, GlobalChatState>(
                builder: (context, state) => _MuteTile(
                  isMuted: state.isMuted,
                  onChanged: (_) =>
                      context.read<GlobalChatCubit>().toggleMute(),
                  label: 'chat.settings.mute_global'.tr(context: context),
                ),
              )
            : BlocBuilder<TeamChatCubit, TeamChatState>(
                builder: (context, state) => _MuteTile(
                  isMuted: state.isMuted,
                  onChanged: (_) => context.read<TeamChatCubit>().toggleMute(),
                  label: 'chat.settings.mute_team'.tr(context: context),
                ),
              ),
      ),
      SizedBox(height: 28.h),
      _SectionTitle('chat.settings.policies'.tr(context: context)),
      _SettingsCard(
        child: Column(
          children: [
            _PolicyRow(
              icon: Icons.volunteer_activism_outlined,
              text: 'chat.settings.policy_respect'.tr(context: context),
            ),
            _PolicyRow(
              icon: Icons.block_outlined,
              text: 'chat.settings.policy_abuse'.tr(context: context),
            ),
            _PolicyRow(
              icon: Icons.campaign_outlined,
              text: 'chat.settings.policy_spam'.tr(context: context),
            ),
            _PolicyRow(
              icon: Icons.lock_outline,
              text: 'chat.settings.policy_privacy'.tr(context: context),
            ),
            _PolicyRow(
              icon: Icons.flag_outlined,
              text: 'chat.settings.policy_report'.tr(context: context),
            ),
          ],
        ),
      ),
      SizedBox(height: 16.h),
      Text(
        'chat.settings.footer'.tr(context: context),
        textAlign: TextAlign.center,
        style: AppTextStyles.font13Regular.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: 4.w, bottom: 10.h),
    child: Text(text, style: AppTextStyles.font16SemiBold),
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: const [
        BoxShadow(
          color: AppColors.navyShadow12,
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class _MuteTile extends StatelessWidget {
  const _MuteTile({
    required this.isMuted,
    required this.onChanged,
    required this.label,
  });
  final bool isMuted;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    value: isMuted,
    onChanged: onChanged,
    title: Text(label, style: AppTextStyles.font15SemiBold),
    subtitle: Text(
      'chat.settings.mute_hint'.tr(context: context),
      style: AppTextStyles.font13Regular,
    ),
    secondary: Icon(
      isMuted
          ? Icons.notifications_off_outlined
          : Icons.notifications_none_outlined,
      color: AppColors.brandNavy,
    ),
  );
}

class _PolicyRow extends StatelessWidget {
  const _PolicyRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21.w, color: AppColors.brandRed),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.font14Regular,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    ),
  );
}
