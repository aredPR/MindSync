import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/meditation_sessions.dart';
import '../models/meditation_session.dart';

class SessionSelectionScreen extends StatefulWidget {
  const SessionSelectionScreen({super.key});

  @override
  State<SessionSelectionScreen> createState() =>
      _SessionSelectionScreenState();
}

class _SessionSelectionScreenState extends State<SessionSelectionScreen> {
  static const Color primaryColor = Color(0xFF00F5D4);

  MeditationSession _selectedSession = meditationSessions.first;
  int _selectedDuration = 10;

  final List<int> _durations = [5, 10, 15, 20];

  void _selectSession(MeditationSession session) {
    setState(() {
      _selectedSession = session;
      _selectedDuration = session.durationMinutes;
    });
  }

  void _startSession() {
    final configuredSession = _selectedSession.copyWith(
      durationMinutes: _selectedDuration,
    );

    context.push(
      '/session',
      extra: configuredSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar sesión'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Cómo quieres sentirte?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Selecciona una sesión y ajusta su duración.',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: ListView.separated(
                  itemCount: meditationSessions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final session = meditationSessions[index];
                    final isSelected =
                        session.type == _selectedSession.type;

                    return _SessionCard(
                      session: session,
                      isSelected: isSelected,
                      onTap: () => _selectSession(session),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Duración',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: _durations.map((duration) {
                  final selected = duration == _selectedDuration;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: duration == _durations.last ? 0 : 8,
                      ),
                      child: ChoiceChip(
                        selected: selected,
                        label: Text('$duration min'),
                        onSelected: (_) {
                          setState(() {
                            _selectedDuration = duration;
                          });
                        },
                        selectedColor:
                            primaryColor.withValues(alpha: 0.22),
                        backgroundColor: const Color(0xFF151515),
                        side: BorderSide(
                          color: selected
                              ? primaryColor
                              : Colors.white12,
                        ),
                        labelStyle: TextStyle(
                          color: selected
                              ? primaryColor
                              : Colors.white60,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        showCheckmark: false,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 22),

              ElevatedButton.icon(
                onPressed: _startSession,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  'Iniciar ${_selectedSession.name}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final MeditationSession session;
  final bool isSelected;
  final VoidCallback onTap;

  const _SessionCard({
    required this.session,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isSelected
            ? session.color.withValues(alpha: 0.10)
            : const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? session.color
              : Colors.white.withValues(alpha: 0.08),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: session.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    session.icon,
                    color: session.color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        session.description,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isSelected
                      ? Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey('selected'),
                          color: session.color,
                        )
                      : const Icon(
                          Icons.radio_button_unchecked_rounded,
                          key: ValueKey('not-selected'),
                          color: Colors.white24,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}