import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../shared/widgets/devsee_wordmark.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _hold = Duration(milliseconds: 740);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _timer?.cancel();
      _timer = _scheduleExit(Duration.zero);
    } else {
      _timer ??= _scheduleExit(_hold);
    }
  }

  Timer _scheduleExit(Duration delay) => Timer(delay, () {
    if (mounted) widget.onFinished();
  });

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: DevSeeColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(DevSeeSpace.xxl),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: reduceMotion ? 1.0 : 0.94, end: 1.0),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: const DevSeeWordmark(fontSize: 64),
            ),
          ),
        ),
      ),
    );
  }
}
