// =============================================================
// maze.dart
// 迷路の「生成」と「移動できるか判定」だけを集めた純粋ロジック。
// 画面には触れないので、自動テストもしやすくなっています。
//
// 迷路は cols×rows のマスで表し、各マスについて
// 「どの方向に通路が開いているか」をビットで持ちます。
//   up=1, down=2, left=4, right=8
// DFS（深さ優先＋バックトラック）で全マスをつなぐので、
// スタートからゴールへは必ず行けます。
// =============================================================

import 'dart:math';

const int dirUp = 1;
const int dirDown = 2;
const int dirLeft = 4;
const int dirRight = 8;

class Maze {
  final int cols;
  final int rows;
  final List<int> open; // マスごとの「開いている方向」ビット

  Maze(this.cols, this.rows, this.open);

  int index(int c, int r) => r * cols + c;

  // マス(c,r)が dir 方向に開いているか
  bool isOpen(int c, int r, int dir) => (open[index(c, r)] & dir) != 0;
}

// 迷路を生成する
Maze generateMaze(int cols, int rows, [Random? rng]) {
  final r = rng ?? Random();
  final open = List<int>.filled(cols * rows, 0);
  final visited = List<bool>.filled(cols * rows, false);
  final stack = <int>[];

  visited[0] = true;
  stack.add(0);

  while (stack.isNotEmpty) {
    final cur = stack.last;
    final cc = cur % cols;
    final cr = cur ~/ cols;

    // まだ訪れていない隣を集める：[隣のindex, 自分から見た方向, 隣から見た方向]
    final neighbors = <List<int>>[];
    if (cr > 0 && !visited[(cr - 1) * cols + cc]) {
      neighbors.add([(cr - 1) * cols + cc, dirUp, dirDown]);
    }
    if (cr < rows - 1 && !visited[(cr + 1) * cols + cc]) {
      neighbors.add([(cr + 1) * cols + cc, dirDown, dirUp]);
    }
    if (cc > 0 && !visited[cr * cols + cc - 1]) {
      neighbors.add([cr * cols + cc - 1, dirLeft, dirRight]);
    }
    if (cc < cols - 1 && !visited[cr * cols + cc + 1]) {
      neighbors.add([cr * cols + cc + 1, dirRight, dirLeft]);
    }

    if (neighbors.isEmpty) {
      stack.removeLast(); // 行き止まり → 戻る
      continue;
    }

    final pick = neighbors[r.nextInt(neighbors.length)];
    open[cur] |= pick[1]; // 自分側の壁を開ける
    open[pick[0]] |= pick[2]; // 隣側の壁も開ける
    visited[pick[0]] = true;
    stack.add(pick[0]);
  }

  return Maze(cols, rows, open);
}

// マス(c,r)から dir 方向へ動けるか（端＆壁を考慮）
bool canMove(Maze m, int c, int r, int dir) {
  if (dir == dirUp && r == 0) return false;
  if (dir == dirDown && r == m.rows - 1) return false;
  if (dir == dirLeft && c == 0) return false;
  if (dir == dirRight && c == m.cols - 1) return false;
  return m.isOpen(c, r, dir);
}

// スタート(0,0)からゴール(cols-1,rows-1)へ到達できるか（テスト・確認用）
bool isSolvable(Maze m) {
  final visited = List<bool>.filled(m.cols * m.rows, false);
  final queue = <int>[0];
  visited[0] = true;
  final goal = m.cols * m.rows - 1;

  while (queue.isNotEmpty) {
    final cur = queue.removeLast();
    if (cur == goal) return true;
    final c = cur % m.cols;
    final r = cur ~/ m.cols;
    if (canMove(m, c, r, dirUp)) _push(queue, visited, m.index(c, r - 1));
    if (canMove(m, c, r, dirDown)) _push(queue, visited, m.index(c, r + 1));
    if (canMove(m, c, r, dirLeft)) _push(queue, visited, m.index(c - 1, r));
    if (canMove(m, c, r, dirRight)) _push(queue, visited, m.index(c + 1, r));
  }
  return false;
}

void _push(List<int> queue, List<bool> visited, int idx) {
  if (!visited[idx]) {
    visited[idx] = true;
    queue.add(idx);
  }
}
