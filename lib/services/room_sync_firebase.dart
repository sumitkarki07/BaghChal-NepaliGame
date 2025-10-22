import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import '../core/game_state.dart';

/// Firebase-backed room sync using Realtime Database.
/// Each room is stored at `/rooms/<code>` as a map with a single `gameState` map.
class RoomSyncFirebase {
  final DatabaseReference _ref;
  final String code;

  RoomSyncFirebase._(this._ref, this.code);

  static RoomSyncFirebase forCode(String code) {
    final ref = FirebaseDatabase.instance.ref('rooms/$code');
    return RoomSyncFirebase._(ref, code);
  }

  /// Check whether the room exists in database
  Future<bool> exists() async {
    final snap = await _ref.get();
    return snap.exists;
  }

  /// Creates a room with a 5-digit numeric code. Returns the code used.
  /// Note: collision handling is optimistic; callers should handle already-existing codes.
  static Future<String> createRoom() async {
    final rand = DateTime.now().millisecondsSinceEpoch % 100000;
    final code = rand.toString().padLeft(5, '0');
    final ref = FirebaseDatabase.instance.ref('rooms/$code');
    final snapshot = await ref.get();
    if (snapshot.exists) {
      // naive retry
      return createRoom();
    }
    await ref.set({'gameState': GameState.initial().toMap()});
    return code;
  }

  /// Join returns a ValueNotifier that follows the remote game state and exposes updates locally.
  ValueNotifier<GameState> join() {
    final notifier = ValueNotifier<GameState>(GameState.initial());

    StreamSubscription<DatabaseEvent>? sub;
    sub = _ref.onValue.listen((event) {
      final m = event.snapshot.child('gameState').value as Map<dynamic, dynamic>?;
      if (m == null) return;
      // convert dynamic map to String->dynamic
      final map = <String, dynamic>{};
      m.forEach((k, v) => map[k.toString()] = v);
      notifier.value = GameState.fromMap(map);
    }, onError: (e) {
      if (kDebugMode) print('Firebase room listen error: $e');
    });

    // when notifier is disposed, close subscription by attaching a disposer
    void _dispose() async {
      await sub?.cancel();
    }

    // store a cancellation on the notifier so callers can dispose easily
    // using a dynamic property to avoid changing ValueNotifier API
    try {
      // ignore: invalid_use_of_visible_for_testing_member
      (notifier as dynamic)._cancel = _dispose;
    } catch (_) {}

    return notifier;
  }

  /// Push a new state to remote
  Future<void> update(GameState state) async {
    await _ref.child('gameState').set(state.toMap());
  }

  /// Leave (remove listeners) — callers should call dispose on notifier
  static Future<void> leave(ValueNotifier<GameState> notifier) async {
    try {
      final cancel = (notifier as dynamic)._cancel as FutureOr<Function?>?;
      if (cancel is Function) {
        final res = cancel();
        if (res is Future) await res;
      }
    } catch (_) {}
  }
}
