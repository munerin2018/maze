// =============================================================
// maze_painter.dart
// 迷路（壁）・自機・ゴールを描く部品です。
// 盤面の大きさに合わせてマスの大きさを計算して描きます。
// =============================================================

import 'package:flutter/material.dart';

import 'maze.dart';

class MazePainter extends CustomPainter {
  final Maze maze;
  final int playerC;
  final int playerR;

  MazePainter({
    required this.maze,
    required this.playerC,
    required this.playerR,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / maze.cols;

    // ゴール（右下のマス・薄い緑）
    final goalRect = Rect.fromLTWH(
        (maze.cols - 1) * cell, (maze.rows - 1) * cell, cell, cell);
    canvas.drawRect(goalRect, Paint()..color = const Color(0xFFA5D6A7));

    // 壁（開いていない辺に線を引く）
    final wall = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int r = 0; r < maze.rows; r++) {
      for (int c = 0; c < maze.cols; c++) {
        final x = c * cell, y = r * cell;
        if (!maze.isOpen(c, r, dirUp)) {
          canvas.drawLine(Offset(x, y), Offset(x + cell, y), wall);
        }
        if (!maze.isOpen(c, r, dirDown)) {
          canvas.drawLine(Offset(x, y + cell), Offset(x + cell, y + cell), wall);
        }
        if (!maze.isOpen(c, r, dirLeft)) {
          canvas.drawLine(Offset(x, y), Offset(x, y + cell), wall);
        }
        if (!maze.isOpen(c, r, dirRight)) {
          canvas.drawLine(Offset(x + cell, y), Offset(x + cell, y + cell), wall);
        }
      }
    }

    // ゴール旗
    final flagCenter =
        Offset((maze.cols - 0.5) * cell, (maze.rows - 0.5) * cell);
    canvas.drawCircle(flagCenter, cell * 0.18, Paint()..color = Colors.green);

    // 自機（青い丸）
    final p = Offset((playerC + 0.5) * cell, (playerR + 0.5) * cell);
    canvas.drawCircle(p, cell * 0.3, Paint()..color = const Color(0xFF1E88E5));
  }

  @override
  bool shouldRepaint(covariant MazePainter oldDelegate) =>
      oldDelegate.maze != maze ||
      oldDelegate.playerC != playerC ||
      oldDelegate.playerR != playerR;
}
