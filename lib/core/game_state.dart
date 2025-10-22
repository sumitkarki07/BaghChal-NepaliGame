enum Turn { goat, tiger }
enum Phase { placement, movement }

enum Winner { none, goats, tigers }

/// Immutable container for full game state
class GameState {
  final Turn turn;
  final Phase phase;
  final int goatsPlaced;
  final Set<int> goats;
  final Set<int> tigers;
  final int goatsCaptured;
  final Winner winner;

  const GameState({
    required this.turn,
    required this.phase,
    required this.goatsPlaced,
    required this.goats,
    required this.tigers,
    required this.goatsCaptured,
    required this.winner,
  });

  GameState copyWith({
    Turn? turn,
    Phase? phase,
    int? goatsPlaced,
    Set<int>? goats,
    Set<int>? tigers,
    int? goatsCaptured,
    Winner? winner,
  }) {
    return GameState(
      turn: turn ?? this.turn,
      phase: phase ?? this.phase,
      goatsPlaced: goatsPlaced ?? this.goatsPlaced,
      goats: goats ?? this.goats,
      tigers: tigers ?? this.tigers,
      goatsCaptured: goatsCaptured ?? this.goatsCaptured,
      winner: winner ?? this.winner,
    );
  }

  /// Convert for sync (local or Firebase)
  Map<String, dynamic> toMap() {
    return {
      'turn': turn.index,
      'phase': phase.index,
      'goatsPlaced': goatsPlaced,
      'goats': goats.toList(),
      'tigers': tigers.toList(),
      'goatsCaptured': goatsCaptured,
      'winner': winner.index,
    };
  }

  /// Restore from map (for Firebase)
  factory GameState.fromMap(Map<String, dynamic> m) {
    return GameState(
      turn: Turn.values[m['turn'] as int],
      phase: Phase.values[m['phase'] as int],
      goatsPlaced: (m['goatsPlaced'] is int) ? m['goatsPlaced'] as int : int.parse((m['goatsPlaced'] ?? '0').toString()),
      goats: {...(m['goats'] as List).map((e) => e as int)},
      tigers: {...(m['tigers'] as List).map((e) => e as int)},
      goatsCaptured: (m['goatsCaptured'] is int) ? m['goatsCaptured'] as int : int.parse((m['goatsCaptured'] ?? '0').toString()),
      winner: m.containsKey('winner') ? Winner.values[(m['winner'] as int)] : Winner.none,
    );
  }

  /// Starting game state
  factory GameState.initial() {
    return const GameState(
      turn: Turn.goat,
      phase: Phase.placement,
      goatsPlaced: 0,
      goats: <int>{},
      tigers: {0, 4, 20, 24},
      goatsCaptured: 0,
      winner: Winner.none,
    );
  }
}
