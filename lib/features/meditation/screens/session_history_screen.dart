import 'package:flutter/material.dart';

import '../models/session_history_item.dart';
import '../services/session_history_service.dart';

class SessionHistoryScreen extends StatefulWidget {
  const SessionHistoryScreen({super.key});

  @override
  State<SessionHistoryScreen> createState() =>
      _SessionHistoryScreenState();
}

class _SessionHistoryScreenState
    extends State<SessionHistoryScreen> {
  static const Color primaryColor = Color(0xFF00F5D4);

  final SessionHistoryService _historyService =
      SessionHistoryService();

  late Future<List<SessionHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _historyFuture = _historyService.getHistory();
  }

  Future<void> _refreshHistory() async {
    setState(_loadHistory);

    await _historyFuture;
  }

  Future<void> _deleteSession(
    SessionHistoryItem session,
  ) async {
    await _historyService.deleteSession(session.id);

    if (!mounted) return;

    setState(_loadHistory);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesión eliminada'),
      ),
    );
  }

  Future<void> _confirmClearHistory() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171717),
          title: const Text('Borrar historial'),
          content: const Text(
            'Se eliminarán todas las sesiones guardadas. '
            'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Borrar',
                style: TextStyle(
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) return;

    await _historyService.clearHistory();

    if (!mounted) return;

    setState(_loadHistory);
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes == 0) {
      return '$seconds s';
    }

    if (seconds == 0) {
      return '$minutes min';
    }

    return '$minutes min $seconds s';
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final sessionDay = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    );

    final difference = today.difference(sessionDay).inDays;

    final hour =
        localDate.hour.toString().padLeft(2, '0');
    final minute =
        localDate.minute.toString().padLeft(2, '0');

    if (difference == 0) {
      return 'Hoy, $hour:$minute';
    }

    if (difference == 1) {
      return 'Ayer, $hour:$minute';
    }

    final day =
        localDate.day.toString().padLeft(2, '0');
    final month =
        localDate.month.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          IconButton(
            onPressed: _confirmClearHistory,
            tooltip: 'Borrar historial',
            icon: const Icon(
              Icons.delete_sweep_outlined,
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<SessionHistoryItem>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (snapshot.hasError) {
            return _HistoryMessage(
              icon: Icons.error_outline_rounded,
              title: 'No se pudo cargar el historial',
              description:
                  'Intenta actualizar la pantalla.',
              actionLabel: 'Reintentar',
              onPressed: () {
                setState(_loadHistory);
              },
            );
          }

          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return _HistoryMessage(
              icon: Icons.history_rounded,
              title: 'Aún no hay sesiones',
              description:
                  'Completa una meditación para comenzar '
                  'a registrar tu progreso.',
              actionLabel: 'Actualizar',
              onPressed: () {
                setState(_loadHistory);
              },
            );
          }

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: _refreshHistory,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                16,
                20,
                30,
              ),
              children: [
                _HistorySummary(
                  history: history,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Sesiones recientes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...history.map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: Dismissible(
                      key: ValueKey(session.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) {
                                return AlertDialog(
                                  backgroundColor:
                                      const Color(0xFF171717),
                                  title: const Text(
                                    'Eliminar sesión',
                                  ),
                                  content: Text(
                                    '¿Quieres eliminar '
                                    '"${session.sessionName}"?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(
                                          dialogContext,
                                          false,
                                        );
                                      },
                                      child:
                                          const Text('Cancelar'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(
                                          dialogContext,
                                          true,
                                        );
                                      },
                                      child: const Text(
                                        'Eliminar',
                                        style: TextStyle(
                                          color:
                                              Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ) ??
                            false;
                      },
                      onDismissed: (_) {
                        _deleteSession(session);
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding:
                            const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(
                            alpha: 0.18,
                          ),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.redAccent,
                        ),
                      ),
                      child: _HistoryCard(
                        session: session,
                        formattedDuration:
                            _formatDuration(
                          session.completedSeconds,
                        ),
                        formattedDate:
                            _formatDate(session.finishedAt),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HistorySummary extends StatelessWidget {
  final List<SessionHistoryItem> history;

  const _HistorySummary({
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final totalSeconds = history.fold<int>(
      0,
      (total, session) =>
          total + session.completedSeconds,
    );

    final completedSessions = history
        .where((session) => session.completed)
        .length;

    final totalMinutes = totalSeconds ~/ 60;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryValue(
              icon: Icons.spa_outlined,
              value: '${history.length}',
              label: 'Sesiones',
            ),
          ),
          Container(
            width: 1,
            height: 52,
            color: Colors.white10,
          ),
          Expanded(
            child: _SummaryValue(
              icon: Icons.timer_outlined,
              value: '$totalMinutes',
              label: 'Minutos',
            ),
          ),
          Container(
            width: 1,
            height: 52,
            color: Colors.white10,
          ),
          Expanded(
            child: _SummaryValue(
              icon: Icons.check_circle_outline_rounded,
              value: '$completedSessions',
              label: 'Completadas',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SummaryValue({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xFF00F5D4),
          size: 22,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final SessionHistoryItem session;
  final String formattedDuration;
  final String formattedDate;

  const _HistoryCard({
    required this.session,
    required this.formattedDuration,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    final percentage =
        (session.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: session.progress,
                  strokeWidth: 5,
                  backgroundColor: Colors.white10,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(
                    session.completed
                        ? const Color(0xFF00F5D4)
                        : Colors.orangeAccent,
                  ),
                ),
                Icon(
                  session.completed
                      ? Icons.check_rounded
                      : Icons.pause_rounded,
                  color: session.completed
                      ? const Color(0xFF00F5D4)
                      : Colors.orangeAccent,
                  size: 22,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  session.sessionName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Colors.white38,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      formattedDuration,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        color: session.completed
                            ? const Color(0xFF00F5D4)
                            : Colors.orangeAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white24,
          ),
        ],
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onPressed;

  const _HistoryMessage({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: const Color(0xFF00F5D4),
              size: 78,
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    const Color(0xFF00F5D4),
                side: const BorderSide(
                  color: Color(0xFF00F5D4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}