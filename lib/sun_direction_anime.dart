import 'dart:math' as math;
import 'package:flutter/cupertino.dart';

class SunDirectionWidget extends StatefulWidget {
  final bool northernHemisphere;
  const SunDirectionWidget({Key? key, this.northernHemisphere = true}) : super(key: key);

  @override
  State<SunDirectionWidget> createState() => _SunDirectionWidgetState();
}

class _SunDirectionWidgetState extends State<SunDirectionWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this
    )..repeat();
    super.initState();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        double angle = (_controller.value) * 2 * math.pi;
        if (!widget.northernHemisphere) angle = -angle;
        return Transform.rotate(
          angle: angle,
          child: const Text('☀️', style: TextStyle(fontSize: 38)),
        );
      },
    );
  }
}
