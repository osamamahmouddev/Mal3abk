// ScreenUtil values are runtime-dependent in this composer.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/styles/app_icons.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.onSend,
    this.isSending = false,
    this.onTextChanged,
    this.onAction,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isSending;
  final ValueChanged<String>? onTextChanged;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (onAction != null) ...[
          IconButton(
            tooltip: 'chat.send_action'.tr(context: context),
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.surfaceContainerHighest,
              foregroundColor: colorScheme.primary,
              minimumSize: Size(48.w, 48.h),
            ),
            icon: const Icon(AppIcons.addCircleOutline),
            onPressed: isSending ? null : onAction,
          ),
          SizedBox(width: 8.w),
        ],
        Expanded(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: TextField(
              controller: controller,
              onChanged: onTextChanged,
              minLines: 1,
              maxLines: 5,
              maxLength: 500,
              textInputAction: TextInputAction.newline,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: 'chat.composer_placeholder'.tr(context: context),
                counterText: '',
                filled: true,
                fillColor: colorScheme.surface,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 13.h,
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: colorScheme.secondary,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Padding(
          padding: EdgeInsets.only(bottom: 1.h),
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.secondary,
              foregroundColor: colorScheme.onSecondary,
              minimumSize: Size(48.w, 48.h),
            ),
            icon: const Icon(AppIcons.arrowUpwardRounded),
            onPressed: isSending ? null : onSend,
          ),
        ),
      ],
    );
  }
}
