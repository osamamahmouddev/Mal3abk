import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_coupon_surface_widget.dart';

void main() {
  testWidgets('ticket notches are clean cut-outs in the side edges', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              height: 100,
              child: SquadPromoCouponSurfaceWidget(
                colors: [Colors.blue, Colors.indigo],
                borderColor: Colors.white,
                shadowColor: Colors.transparent,
                shadowElevation: 0,
                borderRadius: 24,
                notchRadius: 12,
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );

    final clipPath = tester.widget<ClipPath>(find.byType(ClipPath));
    final ticketPath = clipPath.clipper!.getClip(const Size(300, 100));

    expect(ticketPath.contains(const Offset(2, 50)), isFalse);
    expect(ticketPath.contains(const Offset(298, 50)), isFalse);
    expect(ticketPath.contains(const Offset(20, 50)), isTrue);
    expect(ticketPath.contains(const Offset(150, 50)), isTrue);
    expect(tester.takeException(), isNull);
  });
}
