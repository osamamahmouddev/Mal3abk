import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../teams/data/models/team_profile_model.dart';

class ChallengeTeamProfileIdentityWidget extends StatelessWidget {
  const ChallengeTeamProfileIdentityWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final logoUrl = MediaUrl.resolve(profile.logoUrl);
    return Column(
      children: [
        Container(
          width: 54.r,
          height: 54.r,
          decoration: BoxDecoration(
            color: AppColors.teamColorFromHex(profile.teamColor),
            border: Border.all(color: AppColors.white25, width: 2),
            shape: BoxShape.circle,
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: logoUrl == null
              ? Text(
                  profile.name.initials,
                  style: AppTextStyles.font16Bold.copyWith(
                    color: AppColors.white,
                  ),
                )
              : CachedNetworkImage(
                  imageUrl: logoUrl,
                  fit: BoxFit.cover,
                  width: 54.r,
                  height: 54.r,
                  placeholder: (_, _) => Text(
                    profile.name.initials,
                    style: AppTextStyles.font16Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  errorWidget: (_, _, _) => Text(
                    profile.name.initials,
                    style: AppTextStyles.font16Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
        ),
        hSpace(7),
        Text(
          profile.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTextStyles.font13Bold.copyWith(color: AppColors.white),
        ),
      ],
    );
  }
}
