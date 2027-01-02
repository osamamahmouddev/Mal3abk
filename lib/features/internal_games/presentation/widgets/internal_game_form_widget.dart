import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../data/models/internal_game_form_route_model.dart';
import '../cubit/internal_game_form_cubit.dart';
import 'internal_game_datetime_field_widget.dart';
import 'internal_game_form_submit_bloc_builder.dart';
import 'internal_game_options_widget.dart';

class InternalGameFormWidget extends StatefulWidget {
  const InternalGameFormWidget({required this.args, super.key});
  final InternalGameFormRouteModel args;
  @override
  State<InternalGameFormWidget> createState() => InternalGameFormWidgetState();
}

class InternalGameFormWidgetState extends State<InternalGameFormWidget> {
  late final TextEditingController title;
  late final TextEditingController location;
  DateTime? start;
  DateTime? deadline;
  int size = 5;
  int duration = 60;
  bool pinStartTime = false;
  @override
  void initState() {
    super.initState();
    final game = widget.args.game;
    title = TextEditingController(text: game?.title);
    location = TextEditingController(text: game?.location);
    start = game?.startsAtUtc;
    deadline = game?.responseDeadlineUtc;
    size = game?.playersPerSide ?? 5;
    duration = game?.durationMinutes ?? 60;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final preferences = await context
          .read<InternalGameFormCubit>()
          .loadPreferences();
      if (!mounted || preferences == null) return;
      setState(() {
        if (location.text.trim().isEmpty) {
          location.text = preferences.lastLocation ?? '';
        }
        pinStartTime = preferences.pinnedStartMinute != null;
        if (game == null && preferences.pinnedStartMinute != null) {
          final now = DateTime.now();
          final hour = preferences.pinnedStartMinute! ~/ 60;
          final minute = preferences.pinnedStartMinute! % 60;
          var nextStart = DateTime(now.year, now.month, now.day, hour, minute);
          if (!nextStart.isAfter(now)) {
            nextStart = nextStart.add(const Duration(days: 1));
          }
          start = nextStart;
          deadline ??= nextStart;
        }
      });
    });
  }

  @override
  void dispose() {
    title.dispose();
    location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
          children: [
            CustomTextFormField(
              controller: title,
              hintText: 'internal_games.name'.tr(context: context),
              labelText: 'internal_games.name'.tr(context: context),
            ),
            hSpace(12),
            CustomTextFormField(
              controller: location,
              hintText: 'internal_games.location'.tr(context: context),
              labelText: 'internal_games.location'.tr(context: context),
            ),
            hSpace(12),
            InternalGameDatetimeFieldWidget(
              label: 'internal_games.starts_at',
              value: start,
              onChanged: (value) => setState(() {
                start = value;
                deadline ??= value;
              }),
            ),
            hSpace(12),
            InternalGameDatetimeFieldWidget(
              label: 'internal_games.deadline',
              value: deadline,
              onChanged: (value) => setState(() => deadline = value),
            ),
            hSpace(12),
            InternalGameOptionsWidget(
              size: size,
              duration: duration,
              onSize: (value) => setState(() => size = value),
              onDuration: (value) => setState(() => duration = value),
            ),
            hSpace(8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: pinStartTime,
              title: Text(
                'internal_games.pin_start_time'.tr(context: context),
                style: AppTextStyles.font13SemiBold,
              ),
              activeColor: Theme.of(context).colorScheme.secondary,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) =>
                  setState(() => pinStartTime = value ?? false),
            ),
            hSpace(16),
            Text(
              'internal_games.form_hint'.tr(context: context),
              style: AppTextStyles.font12Regular,
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
        child: InternalGameFormSubmitBlocBuilder(
          onSubmit: () => context.read<InternalGameFormCubit>().submit(
            teamId: widget.args.teamId,
            title: title.text,
            location: location.text,
            start: start,
            deadline: deadline,
            duration: duration,
            size: size,
            original: widget.args.game,
            pinStartTime: pinStartTime,
          ),
        ),
      ),
    ],
  );
}
