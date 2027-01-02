import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_text_form_field.dart';

class InternalGameDatetimeFieldWidget extends StatelessWidget {
  const InternalGameDatetimeFieldWidget({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) => CustomTextFormField(
    key: ValueKey(value),
    labelText: label.tr(context: context),
    hintText: 'internal_games.pick_datetime'.tr(context: context),
    initialValue: value == null
        ? ''
        : CairoTime.dayAndTime(value!, context.locale.languageCode),
    readOnly: true,
    onTap: () async {
      final initial = value == null
          ? CairoTime.now()
          : CairoTime.fromUtc(value!);
      final date = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: CairoTime.today().subtract(const Duration(days: 1)),
        lastDate: CairoTime.today().add(const Duration(days: 365)),
      );
      if (date == null || !context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      );
      if (time == null) return;
      onChanged(CairoTime.toUtc(date, time.hour, minute: time.minute));
    },
  );
}
