import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';

/// Six digit boxes backed by one invisible field, so paste and SMS autofill
/// work. Calls [onCompleted] once all digits are entered.
class OtpCodeFieldWidget extends HookWidget {
  const OtpCodeFieldWidget({
    required this.controller,
    super.key,
    this.length = 6,
    this.onCompleted,
    this.hasError = false,
    this.autofocus = true,
    this.enableAutofill = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool autofocus;
  final bool enableAutofill;

  @override
  Widget build(BuildContext context) {
    final focusNode = useFocusNode();
    final value = useValueListenable(controller).text;
    final focused = useListenableSelector(focusNode, () => focusNode.hasFocus);
    final activeIndex = value.length.clamp(0, length);

    return GestureDetector(
      onTap: focusNode.requestFocus,
      child: LayoutBuilder(
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  for (var i = 0; i < length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: AnimatedScale(
                          scale:
                              focused &&
                                  i == activeIndex &&
                                  activeIndex < length
                              ? 1.06
                              : 1,
                          duration: AppAnimations.duration(
                            context,
                            AppAnimations.fast,
                          ),
                          curve: AppAnimations.spring,
                          child: AnimatedContainer(
                            duration: AppAnimations.duration(
                              context,
                              AppAnimations.base,
                            ),
                            curve: AppAnimations.standard,
                            height: 56.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i < value.length
                                  ? AppColors.infoLight
                                  : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                width: 1.5,
                                color: hasError
                                    ? AppColors.brandRed
                                    : focused &&
                                          i == activeIndex &&
                                          activeIndex < length
                                    ? AppColors.navyText
                                    : AppColors.borderInput,
                              ),
                              boxShadow:
                                  focused &&
                                      i == activeIndex &&
                                      activeIndex < length
                                  ? [
                                      BoxShadow(
                                        color: AppColors.navyShadow12,
                                        blurRadius: 12.r,
                                        offset: Offset(0, 4.h),
                                      ),
                                    ]
                                  : const [],
                            ),
                            child: AnimatedSwitcher(
                              duration: AppAnimations.duration(
                                context,
                                AppAnimations.fast,
                              ),
                              switchInCurve: AppAnimations.spring,
                              switchOutCurve:
                                  AppAnimations.emphasizedAccelerate,
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  ),
                              child: Text(
                                i < value.length ? value[i] : '',
                                key: ValueKey<String>(
                                  'otp-digit-$i-${i < value.length ? value[i] : 'empty'}',
                                ),
                                style: AppTextStyles.font20Bold.copyWith(
                                  color: hasError
                                      ? AppColors.redAccentText
                                      : AppColors.navyText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                autofocus: autofocus,
                keyboardType: TextInputType.number,
                autofillHints: enableAutofill
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                showCursor: false,
                enableInteractiveSelection: false,
                maxLength: length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: ''),
                onChanged: (text) {
                  HapticFeedback.selectionClick();
                  if (text.length == length) onCompleted?.call(text);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
