import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatMessageBodyWidget extends StatefulWidget {
  const ChatMessageBodyWidget({
    required this.body,
    required this.textColor,
    required this.mentionColor,
    super.key,
  });

  final String body;
  final Color textColor;
  final Color mentionColor;

  @override
  State<ChatMessageBodyWidget> createState() => _ChatMessageBodyWidgetState();
}

class _ChatMessageBodyWidgetState extends State<ChatMessageBodyWidget> {
  static final RegExp _partsPattern = RegExp(
    r'(@[^\s@]+)|(?<![@\w])(?:https?://[^\s<>]+|www\.[a-z0-9][a-z0-9.-]*\.[a-z]{2,63}(?:/[^\s<>]*)?|(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}(?::\d{2,5})?(?:/[^\s<>]*)?)',
    caseSensitive: false,
  );
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _openExternal(String value) async {
    final cleanValue = value.replaceFirst(RegExp(r'[.,!?،؛؟)\]}]+$'), '');
    final parsed = Uri.tryParse(cleanValue);
    final uri = parsed?.hasScheme == true
        ? parsed
        : Uri.tryParse('https://$cleanValue');
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // A failed OS handoff should not interrupt chat reading.
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = widget.body.toDisplaySafeString();
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
    final children = <TextSpan>[];
    var cursor = 0;
    for (final match in _partsPattern.allMatches(body)) {
      if (match.start > cursor) {
        children.add(
          TextSpan(
            text: body.substring(cursor, match.start),
            style: AppTextStyles.font15Regular.copyWith(
              color: widget.textColor,
            ),
          ),
        );
      }
      final value = match.group(0)!;
      final isMention = value.startsWith('@');
      final isLink = !isMention;
      final style =
          (isMention
                  ? AppTextStyles.font15SemiBold
                  : AppTextStyles.font15Regular)
              .copyWith(
                color: isMention || isLink
                    ? widget.mentionColor
                    : widget.textColor,
              );
      final recognizer = isLink
          ? (TapGestureRecognizer()..onTap = () => _openExternal(value))
          : null;
      if (recognizer != null) _recognizers.add(recognizer);
      children.add(TextSpan(text: value, style: style, recognizer: recognizer));
      cursor = match.end;
    }
    if (cursor < body.length || children.isEmpty) {
      children.add(
        TextSpan(
          text: body.substring(cursor),
          style: AppTextStyles.font15Regular.copyWith(color: widget.textColor),
        ),
      );
    }
    return Text.rich(TextSpan(children: children), textAlign: TextAlign.start);
  }
}
