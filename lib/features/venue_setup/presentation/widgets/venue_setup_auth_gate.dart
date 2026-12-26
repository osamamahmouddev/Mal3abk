import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/local_storage/auth_token_storage.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/login_required_bottom_sheet.dart';

/// Prevents guests and player accounts from opening the owner-only venue form.
/// The route remains alive under login so a successful owner sign-in resumes it.
class VenueSetupAuthGate extends StatefulWidget {
  const VenueSetupAuthGate({required this.builder, super.key});

  final WidgetBuilder builder;

  @override
  State<VenueSetupAuthGate> createState() => _VenueSetupAuthGateState();
}

class _VenueSetupAuthGateState extends State<VenueSetupAuthGate> {
  bool _authorized = false;
  bool _prompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveAccess());
  }

  Future<void> _resolveAccess() async {
    if (_prompted || !mounted) return;
    _prompted = true;
    final storage = sl<AuthTokenStorage>();
    final hasVenueSession =
        await storage.hasSession() && await storage.isVenueSession();
    if (!mounted) return;
    if (hasVenueSession) {
      setState(() {
        _authorized = true;
      });
      return;
    }

    final action = await LoginRequiredBottomSheet.show(
      context,
      descriptionKey: 'auth.login_required.venue_description',
    );
    if (!mounted) return;
    if (action != LoginRequiredAction.signIn) {
      Navigator.of(context).maybePop();
      return;
    }

    await Navigator.of(context).pushNamed<bool>(
      AppRoutes.login,
      arguments: const LoginRouteArguments(
        resumeCurrentRoute: true,
        isVenueLogin: true,
      ),
    );
    if (!mounted) return;
    final resumedVenueSession =
        await storage.hasSession() && await storage.isVenueSession();
    if (!mounted) return;
    if (resumedVenueSession) {
      setState(() {
        _authorized = true;
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_authorized) return widget.builder(context);
    return const Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
