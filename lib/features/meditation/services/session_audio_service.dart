import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../models/meditation_session.dart';

class SessionAudioService {
  final AudioPlayer _ambientPlayer = AudioPlayer();

  final Map<String, AudioPlayer> _cuePlayers = {};

  bool _prepared = false;
  bool _muted = false;

  Future<void> prepare(
    MeditationSession session,
  ) async {
    await stop();

    await _ambientPlayer.setAsset(
      session.ambientAudioAsset,
    );

    await _ambientPlayer.setLoopMode(
      LoopMode.one,
    );

    await _ambientPlayer.setVolume(
      session.ambientVolume,
    );

    final cueAssets = session.pattern.steps
        .map((step) => step.cueAsset)
        .whereType<String>()
        .toSet();

    for (final asset in cueAssets) {
      final cuePlayer = AudioPlayer();

      await cuePlayer.setAsset(asset);
      await cuePlayer.setVolume(0.60);

      _cuePlayers[asset] = cuePlayer;
    }

    _prepared = true;
  }

  Future<void> start() async {
    if (!_prepared || _muted) return;

    unawaited(_ambientPlayer.play());
  }

  Future<void> playCue(String? asset) async {
    if (_muted || asset == null) return;

    final cuePlayer = _cuePlayers[asset];

    if (cuePlayer == null) return;

    await cuePlayer.seek(Duration.zero);

    unawaited(cuePlayer.play());
  }

  Future<void> pause() async {
    await _ambientPlayer.pause();

    for (final player in _cuePlayers.values) {
      await player.pause();
    }
  }

  Future<void> resume() async {
    if (!_prepared || _muted) return;

    unawaited(_ambientPlayer.play());
  }

  Future<void> setMuted(bool muted) async {
    _muted = muted;

    if (_muted) {
      await pause();
    } else {
      await resume();
    }
  }

  Future<void> stop() async {
    await _ambientPlayer.stop();

    for (final player in _cuePlayers.values) {
      await player.dispose();
    }

    _cuePlayers.clear();
    _prepared = false;
  }

  Future<void> dispose() async {
    await stop();
    await _ambientPlayer.dispose();
  }
}