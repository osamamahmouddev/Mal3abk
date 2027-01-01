import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/local_storage/auth_token_storage.dart';
import '../../../../core/routes/app_navigator.dart';

/// A guest explores with no home behind this page. Once they sign in from a
/// page above it and come back here, they get the signed-in home.
class OpenShellAfterSignInWidget extends StatefulWidget {
  const OpenShellAfterSignInWidget({required this.child, super.key});

  final Widget child;

  @override
  State<OpenShellAfterSignInWidget> createState() =>
      _OpenShellAfterSignInWidgetState();
}

class _OpenShellAfterSignInWidgetState
    extends State<OpenShellAfterSignInWidget> {
  /// Runs again each time this page is covered or shown.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || !route.isFirst || !route.isCurrent) return;
    final isInsideShell =
        Navigator.of(context) != Navigator.of(context, rootNavigator: true);
    if (!isInsideShell) _openShellIfSignedIn();
  }

  Future<void> _openShellIfSignedIn() async {
    if (!await sl<AuthTokenStorage>().hasSession()) return;
    if (!mounted || AppNavigator.shellShown.value) return;
    context.openMainShell();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
