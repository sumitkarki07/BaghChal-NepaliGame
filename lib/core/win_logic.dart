import 'game_state.dart';

/// Win logic for Bagh-Chal.
class WinLogic {
  /// Returns Winner.goats if all tigers have no legal moves (including captures), Winner.tigers if goatsCaptured >=5,
  /// otherwise Winner.none.
  static Winner evaluate(GameState s, Map<int, List<int>> adjacency) {
    if (s.goatsCaptured >= 5) return Winner.tigers;

    // For each tiger, check if it has any adjacent empty or any capture available.
    for (final t in s.tigers) {
      // adjacent simple moves
      for (final n in adjacency[t]!) {
        if (!_occupied(s, n)) return Winner.none; // tiger can move
      }

      // capture checks: any mid between t->to where mid has a goat and to is empty
      for (final mid in adjacency[t]!) {
        for (final to in adjacency[mid]!) {
          if (to == t) continue;
          if (s.goats.contains(mid) && !_occupied(s, to)) return Winner.none;
        }
      }
    }

    return Winner.goats;
  }

  static bool _occupied(GameState s, int idx) => s.goats.contains(idx) || s.tigers.contains(idx);
}
