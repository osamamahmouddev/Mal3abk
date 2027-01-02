import 'package:flutter/material.dart';

import '../styles/app_assets.dart';

class SoccerBallIconWidget extends StatelessWidget {
  const SoccerBallIconWidget({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    AppAssets.soccerBallIcon,
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}
