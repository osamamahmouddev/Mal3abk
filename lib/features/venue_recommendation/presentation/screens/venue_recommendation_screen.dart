import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../cubit/venue_recommendation_cubit.dart';

class VenueRecommendationScreen extends StatefulWidget {
  const VenueRecommendationScreen({super.key});

  @override
  State<VenueRecommendationScreen> createState() =>
      _VenueRecommendationScreenState();
}

class _VenueRecommendationScreenState extends State<VenueRecommendationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _venueName = TextEditingController();
  final _ownerName = TextEditingController();
  final _phone = TextEditingController();
  final _locationDescription = TextEditingController();
  final _locationUrl = TextEditingController();

  @override
  void dispose() {
    _venueName.dispose();
    _ownerName.dispose();
    _phone.dispose();
    _locationDescription.dispose();
    _locationUrl.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final sent = await context.read<VenueRecommendationCubit>().submit(
      venueName: _venueName.text.trim(),
      ownerName: _ownerName.text.trim().isEmpty ? null : _ownerName.text.trim(),
      phoneNumber: _phone.text.trim(),
      locationDescription: _locationDescription.text.trim().isEmpty
          ? null
          : _locationDescription.text.trim(),
      locationUrl: _locationUrl.text.trim().isEmpty
          ? null
          : _locationUrl.text.trim(),
    );
    if (sent && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.pitchGreen,
          ),
          title: Text('venue_recommendation.success_title'.tr()),
          content: Text('venue_recommendation.success_body'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('common.got_it'.tr()),
            ),
          ],
        ),
      );
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VenueRecommendationCubit>(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text('venue_recommendation.title'.tr())),
          body: SafeArea(
            child:
                BlocConsumer<
                  VenueRecommendationCubit,
                  VenueRecommendationState
                >(
                  listener: (context, state) {
                    if (state.error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.error!)));
                    }
                  },
                  builder: (context, state) => Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
                      children: [
                        Text(
                          'venue_recommendation.subtitle'.tr(),
                          style: AppTextStyles.font15Regular.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        hSpace(22),
                        _field(
                          controller: _venueName,
                          label: 'venue_recommendation.venue_name'.tr(),
                          icon: Icons.stadium_rounded,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'venue_recommendation.required'.tr()
                              : null,
                        ),
                        hSpace(14),
                        _field(
                          controller: _ownerName,
                          label: 'venue_recommendation.owner_name'.tr(),
                          icon: Icons.person_outline_rounded,
                        ),
                        hSpace(14),
                        _field(
                          controller: _phone,
                          label: 'venue_recommendation.phone'.tr(),
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'venue_recommendation.required'.tr()
                              : null,
                        ),
                        hSpace(18),
                        Text(
                          'venue_recommendation.location_hint'.tr(),
                          style: AppTextStyles.font14Medium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        hSpace(10),
                        _field(
                          controller: _locationDescription,
                          label: 'venue_recommendation.location_description'
                              .tr(),
                          icon: Icons.place_outlined,
                          maxLines: 2,
                        ),
                        hSpace(12),
                        _field(
                          controller: _locationUrl,
                          label: 'venue_recommendation.location_url'.tr(),
                          icon: Icons.link_rounded,
                          keyboardType: TextInputType.url,
                        ),
                        hSpace(8),
                        Builder(
                          builder: (_) => FormField<String>(
                            validator: (_) =>
                                _locationDescription.text.trim().isEmpty &&
                                    _locationUrl.text.trim().isEmpty
                                ? 'venue_recommendation.location_required'.tr()
                                : null,
                            builder: (field) => field.hasError
                                ? Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                        hSpace(26),
                        CustomButton(
                          text: state.isSubmitting
                              ? 'common.sending'.tr()
                              : 'venue_recommendation.submit'.tr(),
                          onTap: state.isSubmitting
                              ? () {}
                              : () => _submit(context),
                          height: 54.h,
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      alignLabelWithHint: maxLines > 1,
    ),
  );
}
