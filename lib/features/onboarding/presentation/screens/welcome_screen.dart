import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/animated_brand_wordmark_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/onboarding_feature_item_widget.dart';
import '../widgets/welcome_backdrop_widget.dart';
import '../widgets/welcome_language_toggle_widget.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const int _pageCount = 3;

  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  Future<void> _nextPage() async {
    if (_currentPage == _pageCount - 1) {
      _openLogin();
      return;
    }

    HapticFeedback.selectionClick();
    final nextPage = _currentPage + 1;
    await _pageController.animateToPage(
      nextPage,
      duration: AppAnimations.duration(context, AppAnimations.page),
      curve: AppAnimations.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandSurface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const WelcomeBackdropWidget(),
          SafeArea(
            child: Padding(
              padding: EdgeInsetsDirectional.only(top: 12.h, bottom: 18.h),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const WelcomeLanguageToggleWidget(),
                        TextButton(
                          onPressed: _openLogin,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.onNavyMuted,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                          ),
                          child: Text(
                            'onboarding.welcome.skip'.tr(context: context),
                            style: AppTextStyles.font14Medium.copyWith(
                              color: AppColors.onNavyMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  hSpace(14),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: SizedBox(
                      height: 42.h,
                      child: AnimatedBrandWordmarkWidget(
                        isDarkBackground: true,
                        height: 42.h,
                      ),
                    ),
                  ),
                  hSpace(8),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pageCount,
                      onPageChanged: (page) {
                        HapticFeedback.selectionClick();
                        setState(() => _currentPage = page);
                      },
                      itemBuilder: (context, index) =>
                          _WelcomePage(index: index),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: _PageProgressIndicator(
                      count: _pageCount,
                      activeIndex: _currentPage,
                    ),
                  ),
                  hSpace(18),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22.w),
                    child: CustomButton(
                      text: _currentPage == _pageCount - 1
                          ? 'onboarding.welcome.start_phone'.tr(
                              context: context,
                            )
                          : 'onboarding.welcome.next'.tr(context: context),
                      height: 54.h,
                      borderRadius: 16,
                      textStyle: AppTextStyles.font17Bold.copyWith(
                        color: AppColors.white,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.redShadow,
                          offset: Offset(0, 8.h),
                          blurRadius: 18.r,
                          spreadRadius: -10.r,
                        ),
                      ],
                      onTap: _nextPage,
                    ),
                  ),
                  if (_currentPage == _pageCount - 1) ...[
                    hSpace(8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: CustomButton(
                        text: 'onboarding.welcome.explore_first'.tr(
                          context: context,
                        ),
                        type: CustomButtonType.outline,
                        height: 46.h,
                        borderRadius: 14,
                        borderColor: AppColors.white30,
                        textStyle: AppTextStyles.font14SemiBold.copyWith(
                          color: AppColors.white,
                        ),
                        onTap: () => Navigator.of(
                          context,
                        ).pushReplacementNamed(AppRoutes.exploreList),
                      ),
                    ),
                    hSpace(8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Text(
                        'onboarding.welcome.terms_notice'.tr(context: context),
                        style: AppTextStyles.font11Regular.copyWith(
                          color: AppColors.onNavySubtle,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    if (index == 2) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.w),
        child: const _WelcomeSummaryPage(),
      );
    }

    final title = 'onboarding.welcome.feat${index + 1}_title'.tr(
      context: context,
    );
    final subtitle = 'onboarding.welcome.feat${index + 1}_sub'.tr(
      context: context,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationWidth = constraints.maxWidth;
        final illustrationHeight = illustrationWidth * (412 / 375);

        return SingleChildScrollView(
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsetsDirectional.only(bottom: 10.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _FeatureIllustration(
                    index: index,
                    width: illustrationWidth,
                    height: illustrationHeight,
                  ),
                  hSpace(18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.font24Bold.copyWith(
                      color: AppColors.white,
                      height: 1.35,
                    ),
                  ),
                  hSpace(8),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 320.w),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.font14Regular.copyWith(
                        color: AppColors.onNavyMuted,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FeatureIllustration extends StatelessWidget {
  const _FeatureIllustration({
    required this.index,
    required this.width,
    required this.height,
  });

  final int index;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final playerAsset = index == 0
        ? AppAssets.onboardingPlayerDribble
        : AppAssets.onboardingPlayerTeam;

    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        playerAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        alignment: Alignment.center,
      ),
    );
  }
}

class _WelcomeSummaryPage extends StatelessWidget {
  const _WelcomeSummaryPage();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(2.w, 14.h, 2.w, 12.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'onboarding.welcome.headline'.tr(context: context),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font26Bold.copyWith(
                    color: AppColors.white,
                    height: 1.35,
                  ),
                ),
                hSpace(24),
                OnboardingFeatureItemWidget(
                  number: '١',
                  title: 'onboarding.welcome.feat1_title'.tr(context: context),
                  subtitle: 'onboarding.welcome.feat1_sub'.tr(context: context),
                ),
                hSpace(16),
                OnboardingFeatureItemWidget(
                  number: '٢',
                  title: 'onboarding.welcome.feat2_title'.tr(context: context),
                  subtitle: 'onboarding.welcome.feat2_sub'.tr(context: context),
                ),
                hSpace(16),
                OnboardingFeatureItemWidget(
                  number: '٣',
                  title: 'onboarding.welcome.feat3_title'.tr(context: context),
                  subtitle: 'onboarding.welcome.feat3_sub'.tr(context: context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageProgressIndicator extends StatelessWidget {
  const _PageProgressIndicator({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) vSpace(6),
          AnimatedContainer(
            duration: AppAnimations.duration(context, AppAnimations.base),
            curve: AppAnimations.standard,
            width: index == activeIndex ? 26.w : 7.r,
            height: 7.r,
            decoration: BoxDecoration(
              color: index == activeIndex ? AppColors.white : AppColors.white30,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        ],
      ],
    );
  }
}
