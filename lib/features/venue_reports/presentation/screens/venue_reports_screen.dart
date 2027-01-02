import '../../../../core/animations/ball_refresh_indicator.dart';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';

import '../../../../core/widgets/app_badge_widget.dart';
import '../../../../core/widgets/custom_dropdown_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/alert_banner_widget.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/shimmer_list_skeleton_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../../venue_shell/data/models/venue_model.dart';
import '../../../venue_shell/presentation/cubit/venue_session_cubit.dart';
import '../../../venue_shell/presentation/cubit/venue_session_state.dart';
import '../../../venue_shell/presentation/venue_format.dart';
import '../../../venue_shell/presentation/widgets/venue_section_card_widget.dart';
import '../../domain/repos/venue_reports_repo.dart';
import '../cubit/venue_reports_cubit.dart';
import '../../../../core/styles/app_icons.dart';

/// Bookings, revenue, occupancy per pitch, peak hours and status split for
/// a period, with the bookings CSV, like the web reports page.
class VenueReportsScreen extends StatelessWidget {
  const VenueReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<VenueSessionCubit>().state;
    if (session is! VenueSessionReady) return const SizedBox.shrink();
    String t(String key) => 'venue.reports.$key'.tr(context: context);
    return BlocProvider<VenueReportsCubit>(
      create: (_) => VenueReportsCubit(
        venueReportsRepo: sl<VenueReportsRepo>(),
        venueId: session.venue.id,
      )..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<VenueReportsCubit>();
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: CustomAppBarWidget(
              title: t('title'),
              actions: [
                BlocBuilder<VenueReportsCubit, VenueReportsState>(
                  buildWhen: (a, b) => a.exporting != b.exporting,
                  builder: (context, state) => IconButton(
                    tooltip: t('export'),
                    onPressed: state.exporting
                        ? null
                        : () async {
                            final (bytes, name, error) = await cubit
                                .exportCsv();
                            if (!context.mounted) return;
                            if (bytes == null) {
                              AppTopSnackBar.showError(
                                context,
                                (error ?? 'common.unexpected_error').tr(
                                  context: context,
                                ),
                              );
                              return;
                            }
                            await SharePlus.instance.share(
                              ShareParams(
                                files: [
                                  XFile.fromData(
                                    Uint8List.fromList(bytes),
                                    mimeType: 'text/csv',
                                    name: name,
                                  ),
                                ],
                                fileNameOverrides: [name],
                              ),
                            );
                          },
                    icon: state.exporting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: Mal3abakLoadingWidget(),
                          )
                        : const Icon(AppIcons.iosShareRounded),
                  ),
                ),
              ],
            ),
            body: _Body(venue: session.venue),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.venue});

  final VenueModel venue;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VenueReportsCubit>();
    final lang = context.locale.languageCode;
    String t(String key) => 'venue.reports.$key'.tr(context: context);
    String m(num v, String c) => VenueFormat.money(context, v, c);
    String digits(String s) => lang == 'ar' ? s.toArabicDigits() : s;

    String period(String start, int groupBy) {
      final d = DateTime.parse(start);
      return switch (groupBy) {
        2 => intl.DateFormat('MMMM', lang).format(d),
        1 => 'venue.reports.week_of'.tr(
          context: context,
          args: [digits(intl.DateFormat('d MMM', lang).format(d))],
        ),
        _ => digits(intl.DateFormat('EEE d', lang).format(d)),
      };
    }

    Future<void> pick(bool from) async {
      final s = cubit.state;
      final picked = await showDatePicker(
        context: context,
        initialDate: from ? s.customFrom : s.customTo,
        firstDate: DateTime(2024),
        lastDate: DateTime(s.customTo.year + 1, 12, 31),
      );
      if (picked == null) return;
      final date = DateTime(picked.year, picked.month, picked.day);
      from ? cubit.setCustom(from: date) : cubit.setCustom(to: date);
    }

    return BlocBuilder<VenueReportsCubit, VenueReportsState>(
      builder: (context, state) {
        final r = state.report;
        return BallRefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
            children: [
              Text(
                t('intro'),
                style: AppTextStyles.font12Regular.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              hSpace(8),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  for (final p in ReportPreset.values)
                    ChoiceChip(
                      label: Text(t('preset_${p.name}')),
                      selected: state.preset == p,
                      onSelected: (_) => cubit.setPreset(p),
                    ),
                ],
              ),
              if (state.preset == ReportPreset.custom) ...[
                hSpace(8),
                Row(
                  spacing: 8.w,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => pick(true),
                        child: Text(
                          '${t('from')} ${VenueFormat.calendarDate(context, VenueFormat.apiDate(state.customFrom))}',
                        ),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => pick(false),
                        child: Text(
                          '${t('to')} ${VenueFormat.calendarDate(context, VenueFormat.apiDate(state.customTo))}',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              hSpace(10),
              CustomDropdownWidget<String?>(
                value: state.pitchId,
                items: [
                  (null, t('all_pitches')),
                  for (final p in venue.pitches) (p.id, p.name),
                ],
                onChanged: cubit.setPitch,
              ),
              hSpace(12),
              if (state.error case final e?)
                AlertBannerWidget(
                  type: AlertBannerType.error,
                  message: e.tr(context: context),
                  actionText: 'common.retry'.tr(context: context),
                  onActionTap: cubit.load,
                ),
              if (state.loading && r == null)
                const ShimmerListSkeletonWidget(
                  itemHeight: 90,
                  itemCount: 4,
                  padding: EdgeInsets.zero,
                ),
              if (r != null) ...[
                if (state.loading) const Mal3abakLoadingWidget(),
                VenueSectionCardWidget(
                  title: t('money_title'),
                  child: Column(
                    children: [
                      for (final (label, value, hint) in [
                        (t('booked'), r.revenue.booked, t('booked_hint')),
                        (
                          t('deposits'),
                          r.revenue.depositsReceived,
                          t('deposits_hint'),
                        ),
                        (
                          t('outstanding'),
                          r.revenue.outstanding,
                          t('outstanding_hint'),
                        ),
                        (
                          t('recognized'),
                          r.revenue.recognized,
                          t('recognized_hint'),
                        ),
                        (
                          t('commission'),
                          r.revenue.platformCommission,
                          t('commission_hint'),
                        ),
                        (t('net'), r.revenue.venueNetRevenue, t('net_hint')),
                      ])
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            label,
                            style: AppTextStyles.font13SemiBold,
                          ),
                          subtitle: Text(
                            hint,
                            style: AppTextStyles.font12Regular.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: Text(
                            m(value, r.revenue.currency),
                            style: AppTextStyles.font14Bold,
                          ),
                        ),
                      if (r.revenue.pending > 0)
                        Text(
                          'venue.reports.pending_note'.tr(
                            context: context,
                            args: [m(r.revenue.pending, r.revenue.currency)],
                          ),
                          style: AppTextStyles.font12Regular.copyWith(
                            color: AppColors.goldText,
                          ),
                        ),
                    ],
                  ),
                ),
                hSpace(12),
                VenueSectionCardWidget(
                  title: t('trend_title'),
                  trailing: Text(
                    'venue.reports.bookings_count'.tr(
                      context: context,
                      args: [VenueFormat.number(context, r.totalBookings)],
                    ),
                    style: AppTextStyles.font12Regular,
                  ),
                  child: _Bars(
                    items: [
                      for (final b in r.revenueSeries)
                        (
                          period(b.periodStart, r.groupBy),
                          b.booked,
                          b.recognized,
                        ),
                    ],
                  ),
                ),
                hSpace(12),
                VenueSectionCardWidget(
                  title: t('utilization_title'),
                  child: Column(
                    children: [
                      if (r.pitchUtilization.isEmpty)
                        VenueEmptyLineWidget(
                          icon: AppIcons.stadiumOutlined,
                          text: t('no_pitches'),
                        ),
                      for (final p in r.pitchUtilization)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 90.w,
                                child: Text(
                                  p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.font13Regular,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: LinearProgressIndicator(
                                  borderRadius: BorderRadius.circular(4.r),
                                  value: (p.percent / 100)
                                      .clamp(0, 1)
                                      .toDouble(),
                                  minHeight: 8.h,
                                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                                  color: AppColors.pitchGreen,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              SizedBox(
                                width: 40.w,
                                child: Text(
                                  VenueFormat.percent(context, p.percent),
                                  textAlign: TextAlign.end,
                                  style: AppTextStyles.font13SemiBold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                hSpace(12),
                VenueSectionCardWidget(
                  title: t('peak_title'),
                  child: Builder(
                    builder: (context) {
                      final hours = [...r.peakHours]
                        ..sort((a, b) => b.bookings.compareTo(a.bookings));
                      if (hours.isEmpty) {
                        return VenueEmptyLineWidget(
                          icon: AppIcons.scheduleRounded,
                          text: t('no_bookings'),
                        );
                      }
                      return Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          for (final h in hours.take(8))
                            AppBadgeWidget(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              text:
                                  '${intl.DateFormat('EEE', lang).format(DateTime(2026, 1, 4 + h.dayOfWeek))} ${digits(intl.DateFormat('h a', lang).format(DateTime(2000, 1, 1, h.hour)))} · ${VenueFormat.number(context, h.bookings)}',
                            ),
                        ],
                      );
                    },
                  ),
                ),
                hSpace(12),
                VenueSectionCardWidget(
                  title: t('status_title'),
                  child: r.statusDistribution.isEmpty
                      ? VenueEmptyLineWidget(
                          icon: AppIcons.pieChartOutlineRounded,
                          text: t('no_bookings'),
                        )
                      : Column(
                          children: [
                            for (final e in r.statusDistribution.entries)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 5.h),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        VenueBookingStatus.keyOfName(e.key) ==
                                                null
                                            ? e.key
                                            : 'venue.status.${VenueBookingStatus.keyOfName(e.key)}'
                                                  .tr(context: context),
                                        style: AppTextStyles.font13Regular,
                                      ),
                                    ),
                                    Text(
                                      VenueFormat.number(context, e.value),
                                      style: AppTextStyles.font13SemiBold,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                hSpace(12),
                VenueSectionCardWidget(
                  title: t('periods_title'),
                  child: Column(
                    children: [
                      if (r.bookings.isEmpty)
                        VenueEmptyLineWidget(
                          icon: Icons.event_note_outlined,
                          text: t('no_bookings'),
                        ),
                      for (final b in r.bookings)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 92.w,
                                child: Text(
                                  period(b.periodStart, r.groupBy),
                                  style: AppTextStyles.font13SemiBold,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'venue.reports.period_line'.tr(
                                    context: context,
                                    args: [
                                      VenueFormat.number(context, b.total),
                                      VenueFormat.number(
                                        context,
                                        b.confirmed + b.completed,
                                      ),
                                      VenueFormat.number(context, b.cancelled),
                                      VenueFormat.number(context, b.noShows),
                                    ],
                                  ),
                                  textAlign: TextAlign.end,
                                  style: AppTextStyles.font12Regular,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.items});

  /// (label, booked, recognized).
  final List<(String, double, double)> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return VenueEmptyLineWidget(
        icon: Icons.bar_chart_rounded,
        text: 'venue.reports.no_bookings'.tr(context: context),
      );
    }
    final max = items.fold<double>(
      1,
      (m, i) => math.max(m, math.max(i.$2, i.$3)),
    );
    String t(String key) => 'venue.reports.$key'.tr(context: context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 14.w,
          runSpacing: 4.h,
          children: [
            _Legend(color: AppColors.chartMuted, text: t('booked')),
            _Legend(color: AppColors.pitchGreenLight, text: t('recognized')),
          ],
        ),
        hSpace(10),
        LayoutBuilder(
          builder: (context, constraints) {
            // Few periods share the card's width; many scroll.
            final width = math.max(40.w, constraints.maxWidth / items.length);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (label, booked, recognized) in items)
                    SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Bar(
                                fraction: booked / max,
                                color: AppColors.chartMuted,
                              ),
                              SizedBox(width: 2.w),
                              _Bar(
                                fraction: recognized / max,
                                color: AppColors.pitchGreenLight,
                              ),
                            ],
                          ),
                          hSpace(4),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: AppTextStyles.font10Regular,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12.w,
      height: math.max(2, fraction * 100.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.vertical(top: Radius.circular(3.r)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.r,
          height: 10.r,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(width: 6.w),
        Flexible(child: Text(text, style: AppTextStyles.font12Regular)),
      ],
    );
  }
}
