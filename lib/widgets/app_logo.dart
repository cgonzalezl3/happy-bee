import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.width = 88,
    this.height,
    this.isWelcome = false,
  });

  const AppLogo.welcome({super.key, this.width = 280, this.height})
    : isWelcome = true;

  final double width;
  final double? height;
  final bool isWelcome;

  String get assetName => isWelcome
      ? 'assets/brand/logo/happy_bee_logo2.png'
      : 'assets/brand/logo/happ_bee_logo.png';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logotipo de Happy Bee',
      image: true,
      child: Image.asset(
        assetName,
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
