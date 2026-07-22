import 'package:flutter/material.dart';

class BreathingCircle extends StatefulWidget {
  final bool isPaused;

  const BreathingCircle({
    super.key,
    required this.isPaused,
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF00F5D4);

  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _glowAnimation;

  String _breathingText = 'Inhala';
  String _breathingInstruction = 'Respira profundamente por la nariz';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.78,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutSine,
      ),
    );

    _glowAnimation = Tween<double>(
      begin: 12,
      end: 32,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (!mounted) return;

    if (status == AnimationStatus.completed) {
      setState(() {
        _breathingText = 'Exhala';
        _breathingInstruction = 'Suelta el aire lentamente';
      });

      _controller.reverse();
    }

    if (status == AnimationStatus.dismissed) {
      setState(() {
        _breathingText = 'Inhala';
        _breathingInstruction = 'Respira profundamente por la nariz';
      });

      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant BreathingCircle oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isPaused == oldWidget.isPaused) return;

    if (widget.isPaused) {
      _controller.stop();
    } else {
      if (_controller.status == AnimationStatus.reverse) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryColor.withValues(alpha: 0.25),
                      primaryColor.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.7, 1],
                  ),
                  border: Border.all(
                    color: primaryColor,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.35),
                      blurRadius: _glowAnimation.value,
                      spreadRadius: _glowAnimation.value / 4,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _AnimatedRing(
                      size: 215,
                      opacity: 0.18,
                      animationValue: _controller.value,
                    ),
                    _AnimatedRing(
                      size: 185,
                      opacity: 0.25,
                      animationValue: _controller.value,
                    ),
                    _AnimatedRing(
                      size: 155,
                      opacity: 0.32,
                      animationValue: _controller.value,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.air_rounded,
                          color: primaryColor,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.isPaused ? 'Pausado' : _breathingText,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 155,
                          child: Text(
                            widget.isPaused
                                ? 'Continúa cuando estés listo'
                                : _breathingInstruction,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.isPaused
                  ? 'Sesión detenida'
                  : _breathingText == 'Inhala'
                      ? 'El círculo se está expandiendo'
                      : 'El círculo se está contrayendo',
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnimatedRing extends StatelessWidget {
  final double size;
  final double opacity;
  final double animationValue;

  const _AnimatedRing({
    required this.size,
    required this.opacity,
    required this.animationValue,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: animationValue * 0.35,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF00F5D4).withValues(alpha: opacity),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}