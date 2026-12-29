import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_text_styles.dart';

class AgeRangePickerSheetWidget extends StatelessWidget {
  const AgeRangePickerSheetWidget({this.selectedIndex, super.key});

  static const ranges = <(int, int)>[
    (15, 20),
    (20, 25),
    (25, 30),
    (30, 40),
    (40, 60),
  ];

  final int? selectedIndex;

  static Future<int?> show(BuildContext context, {int? selectedIndex}) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.46),
      builder: (_) => AgeRangePickerSheetWidget(selectedIndex: selectedIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.groups_rounded,
                      color: colorScheme.primary,
                      size: 21.r,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'teams.create.age_range_sheet_title'.tr(
                            context: context,
                          ),
                          style: AppTextStyles.font17Bold.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'teams.create.age_range_sheet_subtitle'.tr(
                            context: context,
                          ),
                          style: AppTextStyles.font12Regular.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              for (var index = 0; index < ranges.length; index++) ...[
                AgeRangeOptionWidget(
                  index: index,
                  range: ranges[index],
                  selected: index == selectedIndex,
                  isDark: isDark,
                ),
                if (index != ranges.length - 1) SizedBox(height: 8.h),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AgeRangeOptionWidget extends StatelessWidget {
  const AgeRangeOptionWidget({
    required this.index,
    required this.range,
    required this.selected,
    required this.isDark,
    super.key,
  });

  final int index;
  final (int, int) range;
  final bool selected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = selected
        ? colorScheme.primary
        : (isDark
              ? colorScheme.surfaceContainerHighest
              : colorScheme.surfaceContainerLow);
    final foreground = selected ? colorScheme.onPrimary : colorScheme.onSurface;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 180 + (index * 45)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 10.h),
          child: child,
        ),
      ),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => Navigator.of(context).pop(index),
          child: Container(
            constraints: BoxConstraints(minHeight: 54.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_left_rounded,
                  size: 22.r,
                  color: selected ? colorScheme.onPrimary : foreground,
                ),
                Expanded(
                  child: Text(
                    '${range.$1} - ${range.$2}',
                    textDirection: ui.TextDirection.ltr,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.font15SemiBold.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
