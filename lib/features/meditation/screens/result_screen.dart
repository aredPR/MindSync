import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'session_screen.dart';

class ResultScreen extends StatelessWidget {
  final SessionResult? result;

  const ResultScreen({
    super.key,
    this.result,
  });

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes == 0) {
      return '$seconds segundos';
    }

    if (seconds == 0) {
      return '$minutes min';
    }

    return '$minutes min $seconds s';
  }

  double _calculateProgress() {
    if (result == null || result!.plannedSeconds <= 0) {
      return 0;
    }

    final progress =
        result!.completedSeconds / result!.plannedSeconds;

    return progress.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final completedSeconds = result?.completedSeconds ?? 0;
    final completedSession = result?.completed ?? false;
    final sessionName = result?.sessionName ?? 'Sesión de meditación';
    final progress = _calculateProgress();
    final progressPercentage = (progress * 100).round();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    context.go('/');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white70,
                  ),
                ),
              ),

              const Spacer(),

              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00F5D4).withValues(
                    alpha: 0.10,
                  ),
                  border: Border.all(
                    color: const Color(0xFF00F5D4),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F5D4).withValues(
                        alpha: 0.25,
                      ),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  completedSession
                      ? Icons.check_rounded
                      : Icons.self_improvement_rounded,
                  color: const Color(0xFF00F5D4),
                  size: 62,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                completedSession
                    ? 'Excelente trabajo'
                    : 'Buen progreso',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 10),

              Text(
                sessionName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF00F5D4),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                completedSession
                    ? 'Completaste tu sesión de meditación.'
                    : 'Cada minuto dedicado a respirar cuenta.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 36),

              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white12,
                    width: 10,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.transparent,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          Color(0xFF00F5D4),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$progressPercentage%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'completado',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.timer_outlined,
                          color: Color(0xFF00F5D4),
                        ),
                        title: const Text('Tiempo meditado'),
                        trailing: Text(
                          _formatDuration(completedSeconds),
                          style: const TextStyle(
                            color: Color(0xFF00F5D4),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const Divider(
                        height: 1,
                        color: Colors.white10,
                      ),

                      const ListTile(
                        leading: Icon(
                          Icons.favorite_border_rounded,
                          color: Color(0xFF00F5D4),
                        ),
                        title: Text('Frecuencia cardíaca'),
                        trailing: Text(
                          'Próximamente',
                          style: TextStyle(
                            color: Colors.white38,
                          ),
                        ),
                      ),

                      const Divider(
                        height: 1,
                        color: Colors.white10,
                      ),

                      ListTile(
                        leading: const Icon(
                          Icons.spa_outlined,
                          color: Color(0xFF00F5D4),
                        ),
                        title: const Text('Estado'),
                        trailing: Text(
                          completedSession
                              ? 'Completada'
                              : 'Interrumpida',
                          style: const TextStyle(
                            color: Color(0xFF00F5D4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              ElevatedButton.icon(
                onPressed: () {
                  context.go('/sessions');
                },
                icon: const Icon(
                  Icons.replay_rounded,
                ),
                label: const Text(
                  'Elegir otra sesión',
                ),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () {
                  context.go('/');
                },
                child: const Text(
                  'Volver al inicio',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}