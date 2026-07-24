import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/breathing_pattern.dart';
import '../models/meditation_session.dart';
import '../models/session_history_item.dart';
import '../services/session_audio_service.dart';
import '../services/session_history_service.dart';
import '../widgets/breathing_circle.dart';

class SessionScreen extends StatefulWidget {
  final MeditationSession session;

  const SessionScreen({
    super.key,
    required this.session,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final SessionAudioService _audioService = SessionAudioService();

  final SessionHistoryService _historyService =
      SessionHistoryService();

  Timer? _timer;

  late final int _initialSeconds;

  int _remainingSeconds = 0;
  int _completedCycles = 0;

  bool _isPaused = false;
  bool _soundEnabled = true;
  bool _sessionFinished = false;
  bool _audioPrepared = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();

    _initialSeconds = widget.session.plannedSeconds;
    _remainingSeconds = _initialSeconds;

    _startTimer();

    unawaited(_prepareAudio());
  }

  Future<void> _prepareAudio() async {
    try {
      await _audioService.prepare(widget.session);

      _audioPrepared = true;

      if (_isDisposed || _sessionFinished) {
        await _audioService.stop();
        return;
      }

      if (_soundEnabled) {
        await _audioService.start();

        final firstStep = widget.session.pattern.steps.first;

        await _audioService.playCue(
          firstStep.cueAsset,
        );
      } else {
        await _audioService.setMuted(true);
      }
    } catch (error) {
      debugPrint(
        'No se pudo preparar el audio de la sesión: $error',
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_isPaused || _sessionFinished) {
          return;
        }

        if (_remainingSeconds <= 1) {
          setState(() {
            _remainingSeconds = 0;
          });

          unawaited(
            _finishSession(
              forceCompleted: true,
            ),
          );

          return;
        }

        setState(() {
          _remainingSeconds--;
        });
      },
    );
  }

  Future<void> _togglePause() async {
    if (_sessionFinished) return;

    setState(() {
      _isPaused = !_isPaused;
    });

    try {
      if (_isPaused) {
        await _audioService.pause();
      } else if (_soundEnabled && _audioPrepared) {
        await _audioService.resume();
      }
    } catch (error) {
      debugPrint(
        'No se pudo cambiar el estado del audio: $error',
      );
    }
  }

  Future<void> _toggleSound() async {
    setState(() {
      _soundEnabled = !_soundEnabled;
    });

    if (!_audioPrepared) return;

    try {
      await _audioService.setMuted(
        !_soundEnabled,
      );
    } catch (error) {
      debugPrint(
        'No se pudo cambiar el sonido: $error',
      );
    }
  }

  void _handleBreathingStep(
    BreathingStep step,
  ) {
    if (_sessionFinished || !_soundEnabled) {
      return;
    }

    unawaited(
      _audioService.playCue(
        step.cueAsset,
      ),
    );
  }

  void _handleCycleCompleted() {
    if (_sessionFinished) return;

    setState(() {
      _completedCycles++;
    });

    final fixedCycles = widget.session.fixedCycles;

    if (fixedCycles != null &&
        _completedCycles >= fixedCycles) {
      unawaited(
        _finishSession(
          forceCompleted: true,
        ),
      );
    }
  }

  Future<void> _finishSession({
    bool forceCompleted = false,
  }) async {
    if (_sessionFinished) return;

    _sessionFinished = true;
    _timer?.cancel();

    final finishedAt = DateTime.now();

    final elapsedSeconds =
        (_initialSeconds - _remainingSeconds)
            .clamp(0, _initialSeconds)
            .toInt();

    final completedSeconds = forceCompleted
        ? _initialSeconds
        : elapsedSeconds;

    final completed =
        forceCompleted || _remainingSeconds <= 0;

    final result = SessionResult(
      id: finishedAt.microsecondsSinceEpoch.toString(),
      sessionName: widget.session.name,
      plannedSeconds: _initialSeconds,
      completedSeconds: completedSeconds,
      completed: completed,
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
      await _audioService.stop();
    } catch (error) {
      debugPrint(
        'No se pudo detener el audio: $error',
      );
    }

    try {
      await _historyService.saveSession(
        historyItem,
      );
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
    if (_sessionFinished) return;

    final wasAlreadyPaused = _isPaused;

    if (!wasAlreadyPaused) {
      setState(() {
        _isPaused = true;
      });

      try {
        await _audioService.pause();
      } catch (error) {
        debugPrint(
          'No se pudo pausar el audio: $error',
        );
      }
    }

    if (!mounted) return;

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171717),
          title: const Text(
            '¿Salir de la sesión?',
          ),
          content: const Text(
            'El progreso de esta sesión no se guardará.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Continuar',
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Salir',
                style: TextStyle(
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (shouldExit == true) {
      _sessionFinished = true;
      _timer?.cancel();

      try {
        await _audioService.stop();
      } catch (error) {
        debugPrint(
          'No se pudo detener el audio: $error',
        );
      }

      if (!mounted) return;

      context.go('/');
      return;
    }

    if (!wasAlreadyPaused) {
      setState(() {
        _isPaused = false;
      });

      if (_soundEnabled && _audioPrepared) {
        try {
          await _audioService.resume();
        } catch (error) {
          debugPrint(
            'No se pudo reanudar el audio: $error',
          );
        }
      }
    }
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  double get _progress {
    if (_initialSeconds <= 0) {
      return 0;
    }

    return ((_initialSeconds - _remainingSeconds) /
            _initialSeconds)
        .clamp(0.0, 1.0);
  }

  String get _sessionProgressText {
    final fixedCycles = widget.session.fixedCycles;

    if (fixedCycles != null) {
      final displayedCycle =
          _completedCycles >= fixedCycles
              ? fixedCycles
              : _completedCycles + 1;

      return 'Ciclo $displayedCycle de $fixedCycles';
    }

    return '${(_progress * 100).round()}% completado';
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();

    unawaited(
      _audioService.dispose(),
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (
        didPop,
        result,
      ) {
        if (!didPop) {
          unawaited(_confirmExit());
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              10,
              20,
              22,
            ),
            child: Column(
              children: [
                _SessionHeader(
                  title: session.name,
                  subtitle: session.pattern.name,
                  color: session.color,
                  soundEnabled: _soundEnabled,
                  onBackPressed: () {
                    unawaited(_confirmExit());
                  },
                  onToggleSound: () {
                    unawaited(_toggleSound());
                  },
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: SingleChildScrollView(
                    physics:
                        const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),

                        Text(
                          session.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 24),

                        BreathingCircle(
                          pattern: session.pattern,
                          color: session.color,
                          isPaused: _isPaused,
                          onStepChanged:
                              _handleBreathingStep,
                          onCycleCompleted:
                              _handleCycleCompleted,
                        ),

                        const SizedBox(height: 24),

                        Text(
                          _formattedTime,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 54,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Tiempo restante',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 22),

                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 6,
                            backgroundColor:
                                Colors.white12,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              session.color,
                            ),
                          ),
                        ),

                        const SizedBox(height: 9),

                        Text(
                          _sessionProgressText,
                          style: TextStyle(
                            color: session.color
                                .withValues(alpha: 0.75),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 20),

                        _SafetyMessage(
                          color: session.color,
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
                        onPressed: () {
                          unawaited(
                            _finishSession(),
                          );
                        },
                        icon: const Icon(
                          Icons.stop_rounded,
                        ),
                        label: const Text(
                          'Finalizar',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              session.color,
                          minimumSize:
                              const Size.fromHeight(54),
                          side: BorderSide(
                            color: session.color,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          unawaited(
                            _togglePause(),
                          );
                        },
                        icon: Icon(
                          _isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                        ),
                        label: Text(
                          _isPaused
                              ? 'Continuar'
                              : 'Pausar',
                        ),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor:
                              session.color,
                          minimumSize:
                              const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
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
  final String subtitle;
  final Color color;
  final bool soundEnabled;
  final VoidCallback onBackPressed;
  final VoidCallback onToggleSound;

  const _SessionHeader({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.soundEnabled,
    required this.onBackPressed,
    required this.onToggleSound,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBackPressed,
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          color: color,
          tooltip: 'Salir',
        ),

        Expanded(
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: onToggleSound,
          tooltip: soundEnabled
              ? 'Desactivar sonido'
              : 'Activar sonido',
          icon: Icon(
            soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
          ),
          color: color,
        ),
      ],
    );
  }
}

class _SafetyMessage extends StatelessWidget {
  final Color color;

  const _SafetyMessage({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Respira hasta donde te resulte cómodo. '
              'No fuerces las inhalaciones ni las retenciones '
              'y detén la sesión si sientes mareo.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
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