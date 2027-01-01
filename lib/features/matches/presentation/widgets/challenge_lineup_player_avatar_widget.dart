import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';

class ChallengeLineupPlayerAvatarWidget extends StatelessWidget {
  const ChallengeLineupPlayerAvatarWidget({
    required this.name,
    required this.avatarUrl,
    required this.isGoalkeeper,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final bool isGoalkeeper;

  @override
  Widget build(BuildContext context) {
    final url = MediaUrl.resolve(avatarUrl);
    final fallback = Center(
      child: Text(
        name.trim().isEmpty ? '؟' : name.trim().substring(0, 1),
        style: AppTextStyles.font11Bold.copyWith(
          color: isGoalkeeper ? AppColors.brandSurface : AppColors.white,
        ),
      ),
    );
    if (url == null) return fallback;
    return CachedNetworkImage(
      imageUrl: url,
      width: 34.r,
      height: 34.r,
      fit: BoxFit.cover,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}
