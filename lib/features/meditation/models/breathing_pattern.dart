enum BreathingPhase {
  inhale,
  secondInhale,
  hold,
  exhale,
  holdEmpty,
}

class BreathingStep {
  final BreathingPhase phase;
  final Duration duration;
  final String title;
  final String instruction;
  final double startScale;
  final double endScale;
  final String? cueAsset;

  const BreathingStep({
    required this.phase,
    required this.duration,
    required this.title,
    required this.instruction,
    required this.startScale,
    required this.endScale,
    this.cueAsset,
  });

  bool get isHold {
    return phase == BreathingPhase.hold ||
        phase == BreathingPhase.holdEmpty;
  }
}

class BreathingPattern {
  final String id;
  final String name;
  final List<BreathingStep> steps;

  const BreathingPattern({
    required this.id,
    required this.name,
    required this.steps,
  });

  Duration get cycleDuration {
    return steps.fold(
      Duration.zero,
      (total, step) => total + step.duration,
    );
  }
}