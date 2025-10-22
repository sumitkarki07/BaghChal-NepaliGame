import 'package:flutter_test/flutter_test.dart';
import 'package:baghchal/core/capture_logic.dart';
import 'package:baghchal/core/board_adjacency.dart';
import 'package:baghchal/core/game_state.dart';

void main() {
  test('simple tiger capture over adjacent goat', () {
    final adj = BoardAdjacency.build();
    // place tiger at (0,0) index 0, goat at (0,1) index 1, empty at (0,2) index 2
    final s = GameState.initial().copyWith(
      tigers: {0},
      goats: {1},
      goatsPlaced: 1,
    );

    final mid = CaptureLogic.captureMiddle(adj, s, 0, 2);
    expect(mid, 1);

    final s2 = CaptureLogic.applyTigerJump(s, 0, mid!, 2);
    expect(s2.tigers.contains(2), isTrue);
    expect(s2.goats.contains(1), isFalse);
    expect(s2.goatsCaptured, 1);
  });
}
