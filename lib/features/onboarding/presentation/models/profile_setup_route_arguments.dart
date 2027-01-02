import '../../../profile/data/models/my_profile_model.dart';

class ProfileSetupRouteArguments {
  const ProfileSetupRouteArguments({
    this.profile,
    this.resumeCurrentRoute = false,
  });

  final MyProfileModel? profile;
  final bool resumeCurrentRoute;
}
