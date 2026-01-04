import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class GlitchEffect extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const GlitchEffect({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 3000),
  });

  @override
  State<GlitchEffect> createState() => _GlitchEffectState();
}

class _GlitchEffectState extends State<GlitchEffect> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Timer _timer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    // Trigger random glitches
    _timer = Timer.periodic(widget.duration, (timer) {
      if (_random.nextDouble() > 0.7) { // 30% chance to glitch
        _controller.forward().then((_) => _controller.reverse());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (!_controller.isAnimating) {
          return widget.child;
        }
        
        // Simple RGB split or shake effect
        final offset = sin(_controller.value * pi * 10) * 5;
        
        return Stack(
          children: [
            // Cyan Channel
            Transform.translate(
              offset: Offset(offset, 0),
              child: Opacity(
                opacity: 0.7,
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.cyan,
                    BlendMode.modulate,
                  ),
                  child: widget.child,
                ),
              ),
            ),
            // Red Channel
            Transform.translate(
              offset: Offset(-offset, 0),
              child: Opacity(
                opacity: 0.7,
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.red,
                    BlendMode.modulate,
                  ),
                  child: widget.child,
                ),
              ),
            ),
            // Original
            widget.child,
          ],
        );
      },
      child: widget.child,
    );
  }
}
