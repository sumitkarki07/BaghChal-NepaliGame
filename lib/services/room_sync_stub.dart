import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/game_state.dart';

/// Temporary in-memory sync used before Firebase is connected.
/// Works only inside the same running app (simulates online).
class RoomSyncStub {
  static final Map<String, ValueNotifier<GameState>> _rooms = {};

  /// Create a 5-digit numeric room code
  static String createRoom() {
    final rand = Random.secure();
    while (true) {
      final code = List.generate(5, (_) => rand.nextInt(10)).join();
      if (!_rooms.containsKey(code)) {
        _rooms[code] = ValueNotifier<GameState>(GameState.initial());
        return code;
      }
    }
  }

  /// Join existing room
  static ValueNotifier<GameState>? join(String code) {
    return _rooms[code];
  }

  /// Leave (no-op for stub)
  static void leave(String code) {
    // In-memory only, nothing to dispose yet
  }

  /// Push updates
  static void update(String code, GameState newState) {
    final notifier = _rooms[code];
    if (notifier != null) {
      notifier.value = newState;
    }
  }
}
