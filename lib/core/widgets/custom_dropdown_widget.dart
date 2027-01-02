import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_text_styles.dart';

/// A short list of choices in the same box as the text fields. Long lists
/// use the searchable picker sheet instead.
class CustomDropdownWidget<T> extends StatelessWidget {
  const CustomDropdownWidget({
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.semanticLabel,
    super.key,
  });

  final T? value;

  /// (value, label) of each choice.
  final List<(T, String)> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textStyle = AppTextStyles.font14Medium.copyWith(
      color: colorScheme.onSurface,
    );
    return Semantics(
      label: semanticLabel,
      child: Container(
        constraints: BoxConstraints(minHeight: 48.h),
        padding: EdgeInsetsDirectional.only(start: 12.w, end: 6.w),
        decoration: BoxDecoration(
          color: isDark
              ? colorScheme.surfaceContainerHighest
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: colorScheme.outline),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            isExpanded: true,
            value: value,
            hint: hint == null
                ? null
                : Text(
                    hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
            borderRadius: BorderRadius.circular(12.r),
            dropdownColor: colorScheme.surface,
            style: textStyle,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20.r,
              color: colorScheme.onSurfaceVariant,
            ),
            items: [
              for (final (itemValue, label) in items)
                DropdownMenuItem<T>(
                  value: itemValue,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
