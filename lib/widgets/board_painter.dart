import 'package:flutter/material.dart';

/// Painter for Bagh-Chal 5x5 board with thick Nepali-style lines.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.onNodesReady,
    required this.goats,
    required this.tigers,
    required this.draggingIndex,
    required this.dragPos,
    required this.showHintsFrom,
    required this.adjacency,
  });

  final void Function(List<Offset>) onNodesReady;
  final Set<int> goats;
  final Set<int> tigers;
  final int? draggingIndex;
  final Offset? dragPos;
  final int? showHintsFrom;
  final Map<int, List<int>> adjacency;

  late final List<Offset> _nodes;

  @override
  void paint(Canvas canvas, Size size) {
    _nodes = _computeNodes(size);
    onNodesReady(_nodes);

    final linePaint = Paint()
      ..strokeWidth = size.shortestSide * 0.006 // thin lines
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF3A2D16); // deep Nepali/wood tone

    // Draw horizontal + vertical lines
    for (int i = 0; i < 5; i++) {
  canvas.drawLine(_nodes[i * 5], _nodes[i * 5 + 4], linePaint);
  canvas.drawLine(_nodes[i], _nodes[i + 20], linePaint);
    }

    // Draw diagonals (for (r+c)%2==0)
    for (int r = 0; r < 4; r++) {
      for (int c = 0; c < 4; c++) {
        if (((r + c) % 2 == 0)) {
          final a = _index(r, c);
          final b = _index(r + 1, c + 1);
          final c1 = _index(r, c + 1);
          final d = _index(r + 1, c);
          canvas.drawLine(_nodes[a], _nodes[b], linePaint);
          canvas.drawLine(_nodes[c1], _nodes[d], linePaint);
        }
      }
    }

    // Draw movement hint (for drag)
    if (showHintsFrom != null) {
      final hintPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.black.withOpacity(0.12);
      for (final node in adjacency[showHintsFrom]!) {
        canvas.drawCircle(_nodes[node], size.shortestSide * 0.038, hintPaint);
      }
    }

    // Draw tigers
    for (final idx in tigers) {
      if (idx == draggingIndex) continue;
      _drawPiece(canvas, size, _nodes[idx], isTiger: true);
    }
    // Draw goats
    for (final idx in goats) {
      if (idx == draggingIndex) continue;
      _drawPiece(canvas, size, _nodes[idx], isTiger: false);
    }

    // Draw dragging piece on top
    if (draggingIndex != null && dragPos != null) {
      final isTiger = tigers.contains(draggingIndex);
      _drawPiece(canvas, size, dragPos!, isTiger: isTiger, alpha: 200, scale: 1.05);
    }

    // Draw board nodes (intersections)
    final nodePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF3A2D16); // Nepali/wood peg
    final nodeRadius = size.shortestSide * 0.02;
    for (final offset in _nodes) {
      canvas.drawCircle(offset, nodeRadius, nodePaint);
    }
  }

  void _drawPiece(Canvas canvas, Size size, Offset at,
      {required bool isTiger, int alpha = 255, double scale = 1.0}) {
    final r = size.shortestSide * 0.065 * scale;
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = (isTiger ? Colors.black : Colors.white).withAlpha(alpha);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.012
      ..color = Colors.black.withAlpha(alpha);

    canvas.drawCircle(at, r, fill);
    canvas.drawCircle(at, r, stroke);
  }

  List<Offset> _computeNodes(Size size) {
    final pad = size.width * 0.075;
    final step = (size.width - 2 * pad) / 4;
    return [
      for (int r = 0; r < 5; r++)
        for (int c = 0; c < 5; c++) Offset(pad + c * step, pad + r * step)
    ];
  }

  int _index(int r, int c) => r * 5 + c;

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) =>
      goats != oldDelegate.goats ||
      tigers != oldDelegate.tigers ||
      draggingIndex != oldDelegate.draggingIndex ||
      dragPos != oldDelegate.dragPos;
}
