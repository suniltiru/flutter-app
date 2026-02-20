import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SuccessAnimation extends StatelessWidget {
  const SuccessAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      child: Lottie.asset(
        'assets/animations/success.json',
        fit: BoxFit.contain,
        repeat: false,
      ),
    );
  }
}

class LoadingAnimation extends StatelessWidget {
  const LoadingAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      child: Lottie.asset(
        'assets/animations/loading.json',
        fit: BoxFit.contain,
        repeat: true,
      ),
    );
  }
}
