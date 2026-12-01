import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({required this.width, required this.height, super.key});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/soft_tennis_mongolia_logo.png',
    width: width,
    height: height,
    fit: BoxFit.contain,
    semanticLabel: 'Soft Tennis Mongolia',
  );
}
