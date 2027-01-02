import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/offline/network_status.dart';
import 'package:mal3abk/core/widgets/offline_banner_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => taps++),
    child: Text('taps $taps'),
  );
}

void main() {
  late NetworkStatus status;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  setUp(() => status = NetworkStatus());
  tearDown(() => status.dispose());

  // One test: the localization helper loads translations once per file.
  testWidgets('the bar follows the network and keeps the screen under it', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      OfflineBannerWidget(status: status.state, child: const _Counter()),
    );
    expect(find.textContaining('مفيش إنترنت'), findsNothing);
    await tester.tap(find.text('taps 0'));
    await tester.pump();

    status.onConnectivityChanged([ConnectivityResult.none]);
    await tester.pump();
    expect(find.textContaining('هنكمّل أول ما النت يرجع'), findsOneWidget);

    status.reportShowingCached(
      DateTime.now().subtract(const Duration(minutes: 5)),
    );
    await tester.pump();
    expect(find.textContaining('آخر تحديث'), findsOneWidget);

    status.reportReachable();
    await tester.pump();
    expect(find.textContaining('مفيش إنترنت'), findsNothing);
    // The screen was not rebuilt from scratch.
    expect(find.text('taps 1'), findsOneWidget);
  });
}
