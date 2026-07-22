import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/breathing_circle.dart';
import '../models/meditation_session.dart';

import '../models/session_history_item.dart';
import '../services/session_history_service.dart';

class SessionScreen extends StatefulWidget {
  final MeditationSession session;

  const SessionScreen({super.key, required this.session});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  static const Color primaryColor = Color(0xFF00F5D4);

  // Para probar rápidamente puedes cambiarlo a:
  // static const int _initialSeconds = 20;
  // static const int _initialSeconds = 10 * 60;
  late final int _initialSeconds;

  final SessionHistoryService _historyService =
    SessionHistoryService();

  Timer? _timer;

  int _remainingSeconds = 0;
  bool _isPaused = false;
  bool _sessionFinished = false;

  @override
  void initState() {
    super.initState();

    _initialSeconds = widget.session.durationMinutes * 60;
    _remainingSeconds = _initialSeconds;

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused || _sessionFinished) return;

      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _finishSession();
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  Future<void> _finishSession() async {
    if (_sessionFinished) return;

    _sessionFinished = true;
    _timer?.cancel();

    final finishedAt = DateTime.now();
    final completedSeconds =
        _initialSeconds - _remainingSeconds;

    final result = SessionResult(
      id: finishedAt.microsecondsSinceEpoch.toString(),
      sessionName: widget.session.name,
      plannedSeconds: _initialSeconds,
      completedSeconds: completedSeconds,
      completed: _remainingSeconds == 0,
      finishedAt: finishedAt,
    );

    final historyItem = SessionHistoryItem(
      id: result.id,
      sessionName: result.sessionName,
      plannedSeconds: result.plannedSeconds,
      completedSeconds: result.completedSeconds,
      completed: result.completed,
      finishedAt: result.finishedAt,
    );

    try {
      await _historyService.saveSession(historyItem);
    } catch (error) {
      debugPrint(
        'No se pudo guardar la sesión: $error',
      );
    }

    if (!mounted) return;

    context.go(
      '/result',
      extra: result,
    );
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171717),
          title: const Text('¿Salir de la sesión?'),
          content: const Text('El progreso de esta sesión no se guardará.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Continuar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Salir',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (shouldExit == true && mounted) {
      _timer?.cancel();
      context.go('/');
    }
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  double get _progress {
    return (_initialSeconds - _remainingSeconds) / _initialSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmExit();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              children: [
                _SessionHeader(
                  title: widget.session.name,
                  onBackPressed: _confirmExit,),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        BreathingCircle(isPaused: _isPaused),
                        const SizedBox(height: 26),
                        Text(
                          _formattedTime,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 58,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                          ),
                        ),
                        const Text(
                          'Tiempo restante',
                          style: TextStyle(color: Colors.white54, fontSize: 15),
                        ),
                        const SizedBox(height: 26),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 6,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(_progress * 100).round()}% completado',
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _finishSession,
                        icon: const Icon(Icons.skip_next_rounded),
                        label: const Text('Saltar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryColor,
                          minimumSize: const Size.fromHeight(54),
                          side: const BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _togglePause,
                        icon: Icon(
                          _isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                        ),
                        label: Text(_isPaused ? 'Continuar' : 'Pausar'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBackPressed;

  const _SessionHeader({
    required this.title,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBackPressed,
          icon: const Icon(Icons.arrow_back_rounded),
          color: const Color(0xFF00F5D4),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Respiración guiada',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.music_note_rounded),
          color: Color(0xFF00F5D4),
        ),
      ],
    );
  }
}

class SessionResult {
  final String id;
  final String sessionName;
  final int plannedSeconds;
  final int completedSeconds;
  final bool completed;
  final DateTime finishedAt;

  const SessionResult({
    required this.id,
    required this.sessionName,
    required this.plannedSeconds,
    required this.completedSeconds,
    required this.completed,
    required this.finishedAt,
  });
}
