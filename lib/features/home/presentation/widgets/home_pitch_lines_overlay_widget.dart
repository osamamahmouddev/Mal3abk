import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

/// A quiet pitch-line motif layered over a venue photo.
///
/// This is intentionally static. The photo already has a subtle parallax
/// effect; attaching a second scroll listener to every card made the whole
/// horizontal list rebuild twice per scroll tick for a purely decorative
/// overlay.
class HomePitchLinesOverlayWidget extends StatelessWidget {
  const HomePitchLinesOverlayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.2,
          child: Padding(
            padding: EdgeInsets.all(10.r),
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.white, width: 1),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 30.w,
                    height: 50.h,
                    decoration: const BoxDecoration(
                      border: BorderDirectional(
                        top: BorderSide(color: AppColors.white, width: 1),
                        bottom: BorderSide(color: AppColors.white, width: 1),
                        end: BorderSide(color: AppColors.white, width: 1),
                      ),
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
