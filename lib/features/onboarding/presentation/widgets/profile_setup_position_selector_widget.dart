import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../profile/data/models/player_attributes.dart';
import 'profile_position_option_widget.dart';

class ProfileSetupPositionSelectorWidget extends StatelessWidget {
  const ProfileSetupPositionSelectorWidget({
    required this.selectedPositions,
    required this.onToggle,
    super.key,
  });

  static String labelKey(PlayerPosition position) => switch (position) {
    PlayerPosition.goalkeeper => 'onboarding.profile_setup.pos_gk',
    PlayerPosition.defender => 'onboarding.profile_setup.pos_def',
    PlayerPosition.midfielder => 'onboarding.profile_setup.pos_mid',
    PlayerPosition.forward => 'onboarding.profile_setup.pos_fwd',
  };

  final Set<PlayerPosition> selectedPositions;
  final ValueChanged<PlayerPosition> onToggle;

  @override
  Widget build(BuildContext context) {
    const positions = PlayerPosition.values;
    return Column(
      children: [
        for (var rowIndex = 0; rowIndex < 2; rowIndex++) ...[
          if (rowIndex > 0) hSpace(12),
          Row(
            children: [
              for (var columnIndex = 0; columnIndex < 2; columnIndex++) ...[
                if (columnIndex > 0) vSpace(12),
                Expanded(
                  child: ProfilePositionOptionWidget(
                    position: positions[rowIndex * 2 + columnIndex],
                    label: labelKey(
                      positions[rowIndex * 2 + columnIndex],
                    ).tr(context: context),
                    isSelected: selectedPositions.contains(
                      positions[rowIndex * 2 + columnIndex],
                    ),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onToggle(positions[rowIndex * 2 + columnIndex]);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
