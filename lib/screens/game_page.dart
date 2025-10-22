import 'dart:math';
import 'package:flutter/material.dart';
import '../core/game_state.dart';
import '../core/board_adjacency.dart';
import '../widgets/board_painter.dart';
import '../services/room_sync_stub.dart';
import '../services/room_sync_firebase.dart';
import '../core/capture_logic.dart';
import '../core/win_logic.dart';

class GamePage extends StatefulWidget {
  final String? roomCode; // null -> offline

  const GamePage._({this.roomCode, super.key});
  const GamePage.offline({Key? key}) : this._(key: key);
  const GamePage.online({required String code, Key? key}) : this._(roomCode: code, key: key);

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameState state;
  late final Map<int, List<int>> adjacency;
  late final ValueNotifier<GameState>? remoteSync;
  RoomSyncFirebase? _firebase;

  // drag data
  int? draggingIndex;
  Offset? dragPos;
  List<Offset> nodes = const [];
  bool draggingTiger = false;

  @override
  void initState() {
    super.initState();
    adjacency = BoardAdjacency.build();
    state = GameState.initial();
    if (widget.roomCode != null) {
      _initRemote();
    } else {
      remoteSync = null;
    }
  }

  Future<void> _initRemote() async {
    ValueNotifier<GameState>? notifier;
    try {
      final rf = RoomSyncFirebase.forCode(widget.roomCode!);
      final exists = await rf.exists();
      if (exists) {
        notifier = rf.join();
        _firebase = rf;
      }
    } catch (_) {}

    notifier ??= RoomSyncStub.join(widget.roomCode!);
    remoteSync = notifier;
    remoteSync!.addListener(_syncListener);
    setState(() => state = remoteSync!.value);
  }

  void _syncListener() {
    setState(() => state = remoteSync!.value);
  }

  @override
  void dispose() {
    remoteSync?.removeListener(_syncListener);
    if (_firebase != null && remoteSync != null) {
      // attempt to cancel firebase listener; fire-and-forget
      RoomSyncFirebase.leave(remoteSync!);
    }
    super.dispose();
  }

  bool _isEmpty(int idx) => !state.goats.contains(idx) && !state.tigers.contains(idx);

  void _placeGoat(int idx) {
    if (state.phase != Phase.placement) return;
    if (state.turn != Turn.goat) return;
    if (!_isEmpty(idx)) return;
    if (state.goatsPlaced >= 20) return;

    final newGoats = {...state.goats}..add(idx);

    state = state.copyWith(
      goats: newGoats,
      goatsPlaced: state.goatsPlaced + 1,
      turn: Turn.tiger,
      phase: state.goatsPlaced + 1 == 20 ? Phase.movement : state.phase,
    );
    _pushUpdate();
  }

  // drag begin
  void _onPanStart(Offset pos, Size size) {
    final hit = _hitNode(pos, size);
    if (hit == null) return;

    if (state.phase == Phase.placement && state.turn == Turn.goat) return;

    final isGoat = state.goats.contains(hit);
    final isTiger = state.tigers.contains(hit);

    if (state.turn == Turn.goat && isGoat) {
      setState(() {
        draggingIndex = hit;
        draggingTiger = false;
        dragPos = pos;
      });
    } else if (state.turn == Turn.tiger && isTiger) {
      setState(() {
        draggingIndex = hit;
        draggingTiger = true;
        dragPos = pos;
      });
    }
  }

  void _onPanUpdate(Offset pos) {
    if (draggingIndex == null) return;
    setState(() => dragPos = pos);
  }

  void _onPanEnd(Size size) {
    if (draggingIndex == null) return;

    final from = draggingIndex!;
    final to = _nearestLegal(from, size);

    if (to != null && _isEmpty(to)) {
      // normal adjacent move
      if (adjacency[from]!.contains(to)) {
        if (draggingTiger) {
          final newTigers = {...state.tigers}..remove(from)..add(to);
          state = state.copyWith(tigers: newTigers, turn: Turn.goat);
        } else {
          final newGoats = {...state.goats}..remove(from)..add(to);
          state = state.copyWith(goats: newGoats, turn: Turn.tiger);
        }
        _pushUpdate();
      } else {
        // check for tiger capture (two-step jump)
        if (draggingTiger) {
          final mid = CaptureLogic.captureMiddle(adjacency, state, from, to);
          if (mid != null) {
            state = CaptureLogic.applyTigerJump(state, from, mid, to);
            _pushUpdate();
          }
        }
      }
    }

    setState(() {
      draggingIndex = null;
      dragPos = null;
    });
  }

  Future<void> _pushUpdate() async {
    if (widget.roomCode != null) {
      if (_firebase != null) {
        try {
          await _firebase!.update(state);
        } catch (_) {
          // fallback to stub if firebase update fails
          RoomSyncStub.update(widget.roomCode!, state);
        }
      } else {
        RoomSyncStub.update(widget.roomCode!, state);
      }
    }
    // evaluate win state
    final winner = WinLogic.evaluate(state, adjacency);
    if (winner != Winner.none) {
      state = state.copyWith(winner: winner);
      setState(() {});
      // show dialog
      if (mounted) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Game Over'),
            content: Text(winner == Winner.goats ? 'Goats win!' : 'Tigers win!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return;
    }

    setState(() {});
  }

  int? _nearestLegal(int from, Size size) {
    if (dragPos == null || nodes.isEmpty) return null;
    double bestD = double.infinity;
    int? best;
    for (final n in adjacency[from]!) {
      final d = (nodes[n] - dragPos!).distance;
      if (d < bestD) {
        bestD = d;
        best = n;
      }
    }
    final threshold = size.shortestSide / 5 * 0.6;
    return (bestD < threshold) ? best : null;
  }

  int? _hitNode(Offset pos, Size size) {
    if (nodes.isEmpty) return null;
    final radius = size.shortestSide / 5 * 0.35;
    for (int i = 0; i < nodes.length; i++) {
      if ((nodes[i] - pos).distance <= radius) return i;
    }
    return null;
  }

  void _reset() {
    state = GameState.initial();
    _pushUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final bool online = widget.roomCode != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(online ? "Online • Room ${widget.roomCode}" : "Offline"),
      ),
      body: LayoutBuilder(
        builder: (_, constraints) {
          final boardSize = min(constraints.maxWidth, constraints.maxHeight - 80);
          return Center(
            child: SizedBox(
              width: boardSize,
              height: boardSize,
              child: GestureDetector(
                onTapUp: (d) {
                  final idx = _hitNode(d.localPosition, Size(boardSize, boardSize));
                  if (idx != null) _placeGoat(idx);
                },
                onPanStart: (d) => _onPanStart(d.localPosition, Size(boardSize, boardSize)),
                onPanUpdate: (d) => _onPanUpdate(d.localPosition),
                onPanEnd: (_) => _onPanEnd(Size(boardSize, boardSize)),
                child: CustomPaint(
                  painter: BoardPainter(
                    onNodesReady: (list) => nodes = list,
                    goats: state.goats,
                    tigers: state.tigers,
                    draggingIndex: draggingIndex,
                    dragPos: dragPos,
                    showHintsFrom: draggingIndex,
                    adjacency: adjacency,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Row(
          children: [
            const SizedBox(width: 8),
            FilledButton.tonal(onPressed: _reset, child: const Text('Reset')),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(online ? "Stub Sync • Firebase next" : "Offline mode"),
            ),
          ],
        ),
      ),
    );
  }
}
