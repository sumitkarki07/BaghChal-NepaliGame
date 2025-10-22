import 'package:flutter_test/flutter_test.dart';
import 'package:baghchal/core/game_state.dart';

void main() {
  test('GameState initial and map round-trip', () {
    final s = GameState.initial();
    expect(s.goatsCaptured, 0);
    expect(s.winner, Winner.none);

    final m = s.toMap();
    final s2 = GameState.fromMap(m);
    expect(s2.goatsCaptured, 0);
    expect(s2.winner, Winner.none);
    expect(s2.goats, s.goats);
    expect(s2.tigers, s.tigers);
  });
}
