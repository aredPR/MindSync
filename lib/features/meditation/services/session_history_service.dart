import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session_history_item.dart';

class SessionHistoryService {
  static const String _historyKey = 'meditation_session_history';

  final SharedPreferencesAsync _preferences =
      SharedPreferencesAsync();

  Future<List<SessionHistoryItem>> getHistory() async {
    try {
      final storedHistory =
          await _preferences.getString(_historyKey);

      if (storedHistory == null || storedHistory.isEmpty) {
        return [];
      }

      final decodedData = jsonDecode(storedHistory);

      if (decodedData is! List) {
        return [];
      }

      final history = decodedData
          .whereType<Map>()
          .map(
            (item) => SessionHistoryItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();

      history.sort(
        (first, second) =>
            second.finishedAt.compareTo(first.finishedAt),
      );

      return history;
    } catch (error) {
      return [];
    }
  }

  Future<void> saveSession(
    SessionHistoryItem session,
  ) async {
    final history = await getHistory();

    history.removeWhere(
      (item) => item.id == session.id,
    );

    history.insert(0, session);

    final encodedHistory = jsonEncode(
      history.map((item) => item.toJson()).toList(),
    );

    await _preferences.setString(
      _historyKey,
      encodedHistory,
    );
  }

  Future<void> deleteSession(String sessionId) async {
    final history = await getHistory();

    history.removeWhere(
      (item) => item.id == sessionId,
    );

    final encodedHistory = jsonEncode(
      history.map((item) => item.toJson()).toList(),
    );

    await _preferences.setString(
      _historyKey,
      encodedHistory,
    );
  }

  Future<void> clearHistory() async {
    await _preferences.remove(_historyKey);
  }
}