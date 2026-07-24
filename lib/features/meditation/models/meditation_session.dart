import 'package:flutter/material.dart';

import 'breathing_pattern.dart';

enum MeditationType {
  stress,
  sleep,
  breathing,
  concentration,
}

class MeditationSession {
  final String id;
  final String name;
  final String description;
  final MeditationType type;
  final int durationMinutes;
  final IconData icon;
  final Color color;

  final BreathingPattern pattern;
  final String ambientAudioAsset;
  final double ambientVolume;

  final bool allowDurationSelection;
  final int? fixedCycles;

  const MeditationSession({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.durationMinutes,
    required this.icon,
    required this.color,
    required this.pattern,
    required this.ambientAudioAsset,
    this.ambientVolume = 0.25,
    this.allowDurationSelection = true,
    this.fixedCycles,
  });

  int get plannedSeconds {
    if (fixedCycles != null) {
      return pattern.cycleDuration.inSeconds * fixedCycles!;
    }

    return durationMinutes * 60;
  }

  MeditationSession copyWith({
    String? id,
    String? name,
    String? description,
    MeditationType? type,
    int? durationMinutes,
    IconData? icon,
    Color? color,
    BreathingPattern? pattern,
    String? ambientAudioAsset,
    double? ambientVolume,
    bool? allowDurationSelection,
    int? fixedCycles,
  }) {
    return MeditationSession(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      durationMinutes:
          durationMinutes ?? this.durationMinutes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      pattern: pattern ?? this.pattern,
      ambientAudioAsset:
          ambientAudioAsset ?? this.ambientAudioAsset,
      ambientVolume:
          ambientVolume ?? this.ambientVolume,
      allowDurationSelection:
          allowDurationSelection ??
              this.allowDurationSelection,
      fixedCycles: fixedCycles ?? this.fixedCycles,
    );
  }
}