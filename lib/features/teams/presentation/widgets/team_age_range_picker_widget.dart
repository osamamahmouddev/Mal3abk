import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/age_range_picker_sheet_widget.dart';
import '../../../../core/widgets/picker_field_widget.dart';
import '../../../../core/styles/app_icons.dart';

class TeamAgeRangePickerWidget extends StatelessWidget {
  const TeamAgeRangePickerWidget({
    required this.minAge,
    required this.maxAge,
    super.key,
  });

  final ValueNotifier<int?> minAge;
  final ValueNotifier<int?> maxAge;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: minAge,
      builder: (context, min, _) => ValueListenableBuilder<int?>(
        valueListenable: maxAge,
        builder: (context, max, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'teams.create.age_range'.tr(context: context),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            hSpace(8),
            PickerFieldWidget(
              hint: 'teams.create.age_range_hint'.tr(context: context),
              icon: AppIcons.groups2Outlined,
              value: min == null || max == null ? null : '$min - $max',
              onTap: () async {
                final selected = await AgeRangePickerSheetWidget.show(
                  context,
                  selectedIndex: _selectedIndex(min, max),
                );
                if (selected == null) return;
                minAge.value = AgeRangePickerSheetWidget.ranges[selected].$1;
                maxAge.value = AgeRangePickerSheetWidget.ranges[selected].$2;
              },
            ),
          ],
        ),
      ),
    );
  }

  int? _selectedIndex(int? min, int? max) {
    if (min == null || max == null) return null;
    for (
      var index = 0;
      index < AgeRangePickerSheetWidget.ranges.length;
      index++
    ) {
      final range = AgeRangePickerSheetWidget.ranges[index];
      if (range.$1 == min && range.$2 == max) return index;
    }
    return null;
  }
}
