import 'game_state.dart';

/// Capture logic for Bagh-Chal.
/// Detects single-step captures where a tiger jumps over an adjacent goat into an empty node two steps away.
class CaptureLogic {
  /// Returns the index of the goat captured if the tiger moves from [from] to [to], otherwise null.
  /// [adjacency] is the board adjacency map (neighbors). To capture, the 'to' must be two-step away in a straight line
  /// and the intermediate node must contain a goat.
  static int? captureMiddle(Map<int, List<int>> adjacency, GameState state, int from, int to) {
    // First, `to` must be reachable by a two-step path: there must be an intermediate node `mid` such that
    // mid is neighbor of from and to is neighbor of mid, and 'to' is empty, 'mid' contains a goat and 'from' contains a tiger.
    if (!state.tigers.contains(from)) return null;
    if (!state.goats.contains(from) && state.goats.contains(to)) return null; // quick check; just ensure to isn't occupied

    for (final mid in adjacency[from]!) {
      if (!adjacency[mid]!.contains(to)) continue;
      // found a two-step path from->mid->to
      if (state.goats.contains(mid) && !_occupied(state, to)) {
        return mid;
      }
    }

    return null;
  }

  static bool _occupied(GameState s, int idx) => s.goats.contains(idx) || s.tigers.contains(idx);

  /// Apply a tiger jump: remove goat at [mid], move tiger from [from] to [to], increment goatsCaptured
  /// Returns a new GameState with changes applied; does not validate the move.
  static GameState applyTigerJump(GameState s, int from, int mid, int to) {
    final newTigers = {...s.tigers}..remove(from)..add(to);
    final newGoats = {...s.goats}..remove(mid);

    final newGoatsCaptured = s.goatsCaptured + 1;
    Winner winner = s.winner;
    if (newGoatsCaptured >= 5) winner = Winner.tigers;

    return s.copyWith(
      goats: newGoats,
      tigers: newTigers,
      goatsCaptured: newGoatsCaptured,
      winner: winner,
      turn: Turn.goat,
    );
  }
}
