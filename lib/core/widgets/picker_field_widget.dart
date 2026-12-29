import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_text_styles.dart';
import 'press_scale_widget.dart';
import '../styles/app_icons.dart';

/// A form field that opens a picker: the chosen value (or a hint) with a
/// chevron, in the same shape as the text fields around it.
class PickerFieldWidget extends StatelessWidget {
  const PickerFieldWidget({
    required this.hint,
    required this.onTap,
    this.value,
    this.icon,
    this.emphasized = true,
    super.key,
  });

  final String hint;
  final String? value;
  final IconData? icon;
  final VoidCallback onTap;

  /// Navy border once a value is chosen. Off next to dropdowns, which keep
  /// the plain border.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: hasValue ? value : hint,
      child: PressScaleWidget(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 52.h,
            padding: EdgeInsetsDirectional.only(start: 14.w, end: 10.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: hasValue && emphasized
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18.r,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  vSpace(8),
                ],
                Expanded(
                  child: Text(
                    hasValue ? value! : hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hasValue
                        ? AppTextStyles.font15SemiBold.copyWith(
                            color: colorScheme.onSurface,
                          )
                        : AppTextStyles.font15Regular.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                  ),
                ),
                Icon(
                  AppIcons.keyboardArrowDownRounded,
                  size: 22.r,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
