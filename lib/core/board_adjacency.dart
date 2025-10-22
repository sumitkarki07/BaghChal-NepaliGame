/// Provides adjacency map (legal moves) for the 5x5 Bagh-Chal board.
class BoardAdjacency {
  static const int boardSize = 5;

  /// Returns map: nodeIndex → list of reachable neighbors
  static Map<int, List<int>> build() {
    final Map<int, List<int>> adj = {};

    for (int i = 0; i < 25; i++) {
      final r = i ~/ boardSize;
      final c = i % boardSize;
      final List<int> nbrs = [];

      final bool allowDiagonal = ((r + c) % 2 == 0);

      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;

          final isDiagonal = (dr.abs() + dc.abs() == 2);
          if (isDiagonal && !allowDiagonal) continue;

          final nr = r + dr;
          final nc = c + dc;
          if (nr < 0 || nr >= boardSize || nc < 0 || nc >= boardSize) continue;

          nbrs.add(nr * boardSize + nc);
        }
      }

      adj[i] = nbrs;
    }

    return adj;
  }
}
