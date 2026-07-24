import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/breathing_pattern.dart';

class BreathingCircle extends StatefulWidget {
  final BreathingPattern pattern;
  final Color color;
  final bool isPaused;
  final ValueChanged<BreathingStep>? onStepChanged;
  final VoidCallback? onCycleCompleted;

  const BreathingCircle({
    super.key,
    required this.pattern,
    required this.color,
    required this.isPaused,
    this.onStepChanged,
    this.onCycleCompleted,
  });

  @override
  State<BreathingCircle> createState() =>
      _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _scaleAnimation;

  int _stepIndex = 0;

  BreathingStep get _currentStep {
    return widget.pattern.steps[_stepIndex];
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
    );

    _controller.addStatusListener(
      _handleAnimationStatus,
    );

    _configureCurrentStep();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      widget.onStepChanged?.call(_currentStep);
    });

    if (!widget.isPaused) {
      _controller.forward(from: 0);
    }
  }

  void _configureCurrentStep() {
    final step = _currentStep;

    _controller.duration = step.duration;

    _scaleAnimation = Tween<double>(
      begin: step.startScale,
      end: step.endScale,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  void _handleAnimationStatus(
    AnimationStatus status,
  ) {
    if (status != AnimationStatus.completed) return;

    var completedCycle = false;

    setState(() {
      _stepIndex++;

      if (_stepIndex >= widget.pattern.steps.length) {
        _stepIndex = 0;
        completedCycle = true;
      }

      _configureCurrentStep();
    });

    widget.onStepChanged?.call(_currentStep);

    if (completedCycle) {
      widget.onCycleCompleted?.call();
    }

    if (!widget.isPaused) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(
    covariant BreathingCircle oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (widget.pattern.id != oldWidget.pattern.id) {
      _controller.stop();

      setState(() {
        _stepIndex = 0;
        _configureCurrentStep();
      });

      widget.onStepChanged?.call(_currentStep);

      if (!widget.isPaused) {
        _controller.forward(from: 0);
      }

      return;
    }

    if (widget.isPaused != oldWidget.isPaused) {
      if (widget.isPaused) {
        _controller.stop();
      } else {
        _controller.forward();
      }
    }
  }

  IconData _phaseIcon(BreathingPhase phase) {
    switch (phase) {
      case BreathingPhase.inhale:
        return Icons.arrow_upward_rounded;

      case BreathingPhase.secondInhale:
        return Icons.add_rounded;

      case BreathingPhase.hold:
        return Icons.pause_rounded;

      case BreathingPhase.exhale:
        return Icons.arrow_downward_rounded;

      case BreathingPhase.holdEmpty:
        return Icons.hourglass_empty_rounded;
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
        final step = _currentStep;

        final holdPulse = step.isHold
            ? 1 +
                math.sin(
                      _controller.value * math.pi * 2,
                    ) *
                    0.015
            : 1.0;

        final currentScale =
            _scaleAnimation.value * holdPulse;

        final glow = step.isHold
            ? 20 +
                math.sin(
                      _controller.value * math.pi * 2,
                    ) *
                    7
            : 18 + (_controller.value * 18);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 285,
              height: 285,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 275,
                    height: 275,
                    child: CircularProgressIndicator(
                      value: _controller.value,
                      strokeWidth: 3,
                      strokeCap: StrokeCap.round,
                      backgroundColor:
                          widget.color.withValues(
                        alpha: 0.08,
                      ),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(
                        widget.color.withValues(
                          alpha: 0.70,
                        ),
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: currentScale,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            widget.color.withValues(
                              alpha: 0.25,
                            ),
                            widget.color.withValues(
                              alpha: 0.07,
                            ),
                            Colors.transparent,
                          ],
                        ),
                        border: Border.all(
                          color: widget.color,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.color.withValues(
                              alpha: 0.30,
                            ),
                            blurRadius: glow,
                            spreadRadius: glow / 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.isPaused
                                  ? Icons.pause_rounded
                                  : _phaseIcon(step.phase),
                              color: widget.color,
                              size: 44,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.isPaused
                                  ? 'Pausado'
                                  : step.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: widget.color,
                                fontSize: 25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 9),
                            SizedBox(
                              width: 175,
                              child: Text(
                                widget.isPaused
                                    ? 'Continúa cuando estés listo'
                                    : step.instruction,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.pattern.name,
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