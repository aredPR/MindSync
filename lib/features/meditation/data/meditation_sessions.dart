import 'package:flutter/material.dart';

import '../models/breathing_pattern.dart';
import '../models/meditation_session.dart';

const cyclicSighingPattern = BreathingPattern(
  id: 'cyclic_sighing',
  name: 'Suspiro cíclico',
  steps: [
    BreathingStep(
      phase: BreathingPhase.inhale,
      duration: Duration(milliseconds: 2500),
      title: 'Inhala',
      instruction: 'Inhala suavemente por la nariz',
      startScale: 0.72,
      endScale: 0.95,
      cueAsset: 'assets/audio/cues/stress_inhale.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.secondInhale,
      duration: Duration(milliseconds: 1000),
      title: 'Inhala otra vez',
      instruction: 'Toma una pequeña inhalación adicional',
      startScale: 0.95,
      endScale: 1.05,
      cueAsset: 'assets/audio/cues/stress_top_up.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.exhale,
      duration: Duration(milliseconds: 6500),
      title: 'Exhala',
      instruction: 'Suelta el aire lenta y completamente',
      startScale: 1.05,
      endScale: 0.72,
      cueAsset: 'assets/audio/cues/stress_exhale.wav',
    ),
  ],
);

const sleep478Pattern = BreathingPattern(
  id: 'sleep_478',
  name: 'Respiración 4-7-8',
  steps: [
    BreathingStep(
      phase: BreathingPhase.inhale,
      duration: Duration(seconds: 4),
      title: 'Inhala',
      instruction: 'Inhala suavemente por la nariz',
      startScale: 0.72,
      endScale: 1,
      cueAsset: 'assets/audio/cues/sleep_inhale.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.hold,
      duration: Duration(seconds: 7),
      title: 'Mantén',
      instruction: 'Mantén el aire sin hacer fuerza',
      startScale: 1,
      endScale: 1,
    ),
    BreathingStep(
      phase: BreathingPhase.exhale,
      duration: Duration(seconds: 8),
      title: 'Exhala',
      instruction: 'Exhala lentamente por la boca',
      startScale: 1,
      endScale: 0.72,
      cueAsset: 'assets/audio/cues/sleep_exhale.wav',
    ),
  ],
);

const coherentBreathingPattern = BreathingPattern(
  id: 'coherent_55',
  name: 'Respiración coherente',
  steps: [
    BreathingStep(
      phase: BreathingPhase.inhale,
      duration: Duration(seconds: 5),
      title: 'Inhala',
      instruction: 'Deja que el abdomen se expanda',
      startScale: 0.72,
      endScale: 1,
      cueAsset: 'assets/audio/cues/water_rise.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.exhale,
      duration: Duration(seconds: 5),
      title: 'Exhala',
      instruction: 'Suelta el aire suavemente',
      startScale: 1,
      endScale: 0.72,
      cueAsset: 'assets/audio/cues/water_fall.wav',
    ),
  ],
);

const boxBreathingPattern = BreathingPattern(
  id: 'box_4444',
  name: 'Respiración cuadrada',
  steps: [
    BreathingStep(
      phase: BreathingPhase.inhale,
      duration: Duration(seconds: 4),
      title: 'Inhala',
      instruction: 'Inhala durante cuatro segundos',
      startScale: 0.72,
      endScale: 1,
      cueAsset: 'assets/audio/cues/focus_tick.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.hold,
      duration: Duration(seconds: 4),
      title: 'Mantén',
      instruction: 'Mantén el aire suavemente',
      startScale: 1,
      endScale: 1,
      cueAsset: 'assets/audio/cues/focus_tick.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.exhale,
      duration: Duration(seconds: 4),
      title: 'Exhala',
      instruction: 'Exhala de forma controlada',
      startScale: 1,
      endScale: 0.72,
      cueAsset: 'assets/audio/cues/focus_tick.wav',
    ),
    BreathingStep(
      phase: BreathingPhase.holdEmpty,
      duration: Duration(seconds: 4),
      title: 'Espera',
      instruction: 'Permanece sin aire, sin hacer fuerza',
      startScale: 0.72,
      endScale: 0.72,
      cueAsset: 'assets/audio/cues/focus_tick.wav',
    ),
  ],
);

const List<MeditationSession> meditationSessions = [
  MeditationSession(
    id: 'stress_relief',
    name: 'Calma inmediata',
    description:
        'Suspiros cíclicos con una exhalación larga para liberar tensión.',
    type: MeditationType.stress,
    durationMinutes: 5,
    icon: Icons.spa_rounded,
    color: Color(0xFF00F5D4),
    pattern: cyclicSighingPattern,
    ambientAudioAsset:
        'assets/audio/ambient/ocean_soft_loop.mp3',
    ambientVolume: 0.25,
  ),
  MeditationSession(
    id: 'sleep_deep',
    name: 'Sueño profundo',
    description:
        'Cuatro ciclos de respiración 4-7-8 antes de dormir.',
    type: MeditationType.sleep,
    durationMinutes: 2,
    icon: Icons.nightlight_round,
    color: Color(0xFF8A7DFF),
    pattern: sleep478Pattern,
    ambientAudioAsset:
        'assets/audio/ambient/rain_brown_loop.mp3',
    ambientVolume: 0.18,
    allowDurationSelection: false,
    fixedCycles: 4,
  ),
  MeditationSession(
    id: 'coherence',
    name: 'Coherencia',
    description:
        'Respiración continua de cinco segundos al inhalar y exhalar.',
    type: MeditationType.breathing,
    durationMinutes: 5,
    icon: Icons.air_rounded,
    color: Color(0xFF4DD7FA),
    pattern: coherentBreathingPattern,
    ambientAudioAsset:
        'assets/audio/ambient/forest_air_loop.mp3',
    ambientVolume: 0.22,
  ),
  MeditationSession(
    id: 'focus_box',
    name: 'Enfoque',
    description:
        'Respiración cuadrada para seguir un ritmo estable y estructurado.',
    type: MeditationType.concentration,
    durationMinutes: 5,
    icon: Icons.center_focus_strong_rounded,
    color: Color(0xFFFFC857),
    pattern: boxBreathingPattern,
    ambientAudioAsset:
        'assets/audio/ambient/focus_drone_loop.mp3',
    ambientVolume: 0.16,
  ),
];