// 迷路生成・移動判定（maze.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:maze/game/maze.dart';

void main() {
  group('生成', () {
    test('生成した迷路はスタートからゴールへ到達できる', () {
      for (int seed = 0; seed < 5; seed++) {
        final m = generateMaze(10, 10, Random(seed));
        expect(isSolvable(m), isTrue);
      }
    });

    test('指定したサイズで作られる', () {
      final m = generateMaze(8, 12, Random(1));
      expect(m.cols, 8);
      expect(m.rows, 12);
      expect(m.open.length, 8 * 12);
    });
  });

  group('移動判定', () {
    test('開いている方向には動ける、壁の方向には動けない', () {
      final m = generateMaze(5, 5, Random(3));
      // (0,0) から、開いている方向が1つ以上あるはず
      final dirs = [dirUp, dirDown, dirLeft, dirRight];
      final movable = dirs.where((d) => canMove(m, 0, 0, d)).toList();
      expect(movable.isNotEmpty, isTrue);
      // 左上は上・左には行けない（盤の外）
      expect(canMove(m, 0, 0, dirUp), isFalse);
      expect(canMove(m, 0, 0, dirLeft), isFalse);
    });
  });
}
