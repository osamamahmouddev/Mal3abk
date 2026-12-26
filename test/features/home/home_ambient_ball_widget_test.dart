import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mal3abk/features/home/presentation/widgets/home_ambient_ball_widget.dart';

import '../../helpers/pump_localized.dart';

void main() {
  testWidgets('loads the supplied Lottie ball with reduced motion', (
    tester,
  ) async {
    const ball = HomeAmbientBallWidget(reduceMotion: true);

    await pumpLocalized(tester, ball);

    expect(find.byWidget(ball), findsOneWidget);
    expect(find.byType(Lottie), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
