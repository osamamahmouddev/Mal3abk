import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../data/models/team_story_model.dart';
import '../cubit/team_social_cubit.dart';

class TeamStoriesScreen extends StatefulWidget {
  const TeamStoriesScreen({
    required this.stories,
    required this.initialIndex,
    required this.manageableTeamId,
    super.key,
  });

  final List<TeamStoryModel> stories;
  final int initialIndex;
  final String? manageableTeamId;

  @override
  State<TeamStoriesScreen> createState() => _TeamStoriesScreenState();
}

class _TeamStoriesScreenState extends State<TeamStoriesScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _progressController;
  late int _index;

  TeamStoryModel get _current => widget.stories[_index];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.stories.length - 1);
    _pageController = PageController(initialPage: _index);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..addStatusListener(_onProgressStatus);
    _progressController.forward();
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _next();
  }

  void _next() {
    if (_index >= widget.stories.length - 1) {
      Navigator.of(context).maybePop();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _previous() {
    if (_index == 0) {
      _progressController
        ..reset()
        ..forward();
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _progressController
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _progressController
      ..removeStatusListener(_onProgressStatus)
      ..dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.stories.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final url = MediaUrl.resolve(widget.stories[index].mediaUrl);
              return url == null
                  ? const ColoredBox(color: Colors.black)
                  : CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.contain,
                      placeholder: (_, _) => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      errorWidget: (_, _, _) => const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.white,
                          size: 40,
                        ),
                      ),
                    );
            },
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, _) => Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
                    child: Row(
                      children: [
                        for (
                          var index = 0;
                          index < widget.stories.length;
                          index++
                        )
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(end: 4.w),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4.r),
                                child: LinearProgressIndicator(
                                  value: index < _index
                                      ? 1
                                      : index == _index
                                      ? _progressController.value
                                      : 0,
                                  minHeight: 2.5.h,
                                  backgroundColor: AppColors.white30,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 8.h),
                  child: Row(
                    children: [
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: const BoxDecoration(
                          color: AppColors.white25,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.groups_rounded,
                          color: AppColors.white,
                        ),
                      ),
                      vSpace(9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _current.teamName,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            Text(
                              'teams.profile.story_expiry_hint'.tr(
                                context: context,
                              ),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      if (widget.manageableTeamId == _current.teamId)
                        IconButton(
                          tooltip: 'teams.profile.story_remove'.tr(
                            context: context,
                          ),
                          onPressed: _removeCurrent,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.white,
                          ),
                        ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close, color: AppColors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _previous,
                          onLongPressStart: (_) => _progressController.stop(),
                          onLongPressEnd: (_) => _progressController.forward(),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _next,
                          onLongPressStart: (_) => _progressController.stop(),
                          onLongPressEnd: (_) => _progressController.forward(),
                        ),
                      ),
                    ],
                  ),
                ),
                hSpace(12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _removeCurrent() async {
    final success = await context.read<TeamSocialCubit>().removeStory(
      _current.teamId,
      _current.id,
    );
    if (!mounted) return;
    if (success) {
      AppTopSnackBar.showSuccess(
        context,
        'teams.profile.story_remove'.tr(context: context),
      );
      Navigator.of(context).maybePop();
    } else {
      final message = context.read<TeamSocialCubit>().state.errorMessage;
      if (message != null) AppTopSnackBar.showError(context, message);
    }
  }
}
