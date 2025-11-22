import 'package:flutter/material.dart';

class MyGhost extends StatelessWidget {
  late int ghostNo;

  MyGhost({required this.ghostNo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Image.asset('assets/pacman-ghost${ghostNo}.png'),
    );
  }
}
