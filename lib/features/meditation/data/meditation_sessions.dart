import 'package:flutter/material.dart';

import '../models/meditation_session.dart';

const List<MeditationSession> meditationSessions = [
  MeditationSession(
    name: 'Reducir estrés',
    description: 'Respiración guiada para liberar tensión y recuperar la calma.',
    type: MeditationType.stress,
    durationMinutes: 10,
    icon: Icons.spa_rounded,
    color: Color(0xFF00F5D4),
  ),
  MeditationSession(
    name: 'Dormir mejor',
    description: 'Relaja tu cuerpo y prepara tu mente para descansar.',
    type: MeditationType.sleep,
    durationMinutes: 15,
    icon: Icons.nightlight_round,
    color: Color(0xFF8A7DFF),
  ),
  MeditationSession(
    name: 'Respiración',
    description: 'Ejercicio breve para mejorar el ritmo de tu respiración.',
    type: MeditationType.breathing,
    durationMinutes: 5,
    icon: Icons.air_rounded,
    color: Color(0xFF4DD7FA),
  ),
  MeditationSession(
    name: 'Concentración',
    description: 'Reduce las distracciones y mejora tu enfoque.',
    type: MeditationType.concentration,
    durationMinutes: 10,
    icon: Icons.center_focus_strong_rounded,
    color: Color(0xFFFFC857),
  ),
];