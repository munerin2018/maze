// =============================================================
// maze_screen.dart
// 迷路の本体（画面と進行）。
//   ・難易度を選んで自動生成
//   ・矢印キー／方向ボタンで自機を移動（壁は通れない）
//   ・ゴールに着くとクリア（手数・時間を表示）
// 生成・移動判定は maze.dart に分けています。
// =============================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'maze.dart';
import 'maze_painter.dart';

class MazeScreen extends StatefulWidget {
  const MazeScreen({super.key});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen> {
  final FocusNode _focusNode = FocusNode();

  int _size = 10; // 一辺のマス数
  late Maze _maze;
  int _pc = 0, _pr = 0; // 自機の位置
  int _moves = 0;
  int _seconds = 0;
  Timer? _timer;
  bool _cleared = false;

  @override
  void initState() {
    super.initState();
    _newMaze();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _newMaze() {
    _maze = generateMaze(_size, _size);
    _pc = 0;
    _pr = 0;
    _moves = 0;
    _seconds = 0;
    _cleared = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_cleared) setState(() => _seconds++);
    });
    setState(() {});
  }

  void _setSize(int s) {
    _size = s;
    _newMaze();
  }

  String get _timeText {
    final m = _seconds ~/ 60;
    final s = _seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  // 指定方向へ動く（動ければ手数+1、ゴール到達でクリア）
  void _move(int dir) {
    if (_cleared) return;
    if (!canMove(_maze, _pc, _pr, dir)) return;
    setState(() {
      if (dir == dirUp) _pr--;
      if (dir == dirDown) _pr++;
      if (dir == dirLeft) _pc--;
      if (dir == dirRight) _pc++;
      _moves++;
      if (_pc == _maze.cols - 1 && _pr == _maze.rows - 1) {
        _cleared = true;
        _timer?.cancel();
      }
    });
  }

  void _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowUp) _move(dirUp);
    if (k == LogicalKeyboardKey.arrowDown) _move(dirDown);
    if (k == LogicalKeyboardKey.arrowLeft) _move(dirLeft);
    if (k == LogicalKeyboardKey.arrowRight) _move(dirRight);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('迷路'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Column(
          children: [
            _buildControls(),
            Expanded(child: Center(child: _buildMaze())),
            _buildDpad(),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 8, label: Text('やさしい')),
              ButtonSegment(value: 12, label: Text('ふつう')),
              ButtonSegment(value: 16, label: Text('むずかしい')),
            ],
            selected: {_size},
            onSelectionChanged: (s) => _setSize(s.first),
          ),
          const Spacer(),
          Text('手数 $_moves　時間 $_timeText',
              style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMaze() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = (constraints.maxWidth < constraints.maxHeight
                ? constraints.maxWidth
                : constraints.maxHeight) -
            16;
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: side,
              height: side,
              child: CustomPaint(
                painter: MazePainter(maze: _maze, playerC: _pc, playerR: _pr),
              ),
            ),
            if (_cleared)
              Container(
                width: side,
                height: side,
                color: Colors.black.withValues(alpha: 0.6),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎉 ゴール！',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('手数 $_moves ・ 時間 $_timeText',
                        style:
                            const TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _newMaze,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('次の迷路'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // 方向ボタン（十字）
  Widget _buildDpad() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dpadButton(Icons.keyboard_arrow_up, dirUp),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dpadButton(Icons.keyboard_arrow_left, dirLeft),
              const SizedBox(width: 56),
              _dpadButton(Icons.keyboard_arrow_right, dirRight),
            ],
          ),
          _dpadButton(Icons.keyboard_arrow_down, dirDown),
        ],
      ),
    );
  }

  Widget _dpadButton(IconData icon, int dir) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: SizedBox(
        width: 56,
        height: 48,
        child: ElevatedButton(
          onPressed: () => _move(dir),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          child: Icon(icon, size: 28),
        ),
      ),
    );
  }
}
