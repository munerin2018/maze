// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、迷路画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/maze_screen.dart';

void main() {
  runApp(const MazeApp());
}

class MazeApp extends StatelessWidget {
  const MazeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '迷路',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const MazeScreen(),
    );
  }
}
