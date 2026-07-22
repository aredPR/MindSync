import 'package:flutter/material.dart';

enum MeditationType {
  stress,
  sleep,
  breathing,
  concentration,
}

class MeditationSession {
  final String name;
  final String description;
  final MeditationType type;
  final int durationMinutes;
  final IconData icon;
  final Color color;

  const MeditationSession({
    required this.name,
    required this.description,
    required this.type,
    required this.durationMinutes,
    required this.icon,
    required this.color,
  });

  MeditationSession copyWith({
    String? name,
    String? description,
    MeditationType? type,
    int? durationMinutes,
    IconData? icon,
    Color? color,
  }) {
    return MeditationSession(
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}