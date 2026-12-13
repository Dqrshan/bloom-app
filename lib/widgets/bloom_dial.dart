import 'package:flutter/material.dart';

class BloomMark extends StatelessWidget {
  final double size;
  const BloomMark({super.key, this.size = 128});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/mark.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}
