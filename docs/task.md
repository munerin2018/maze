## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `maze`）
* 迷路生成・移動判定・解けるか判定（純粋ロジック）
* 画面（自動生成・矢印キー/方向ボタン移動・手数/時間・クリア判定）
* 難易度（やさしい8 / ふつう12 / むずかしい16）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 迷路はDFSで全マスをつなぐので、スタート→ゴールへ必ず到達可能
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/maze.dart` … 生成・移動判定・解けるか判定（純粋ロジック）
  * `lib/game/maze_painter.dart` … 壁・自機・ゴールの描画
  * `lib/game/maze_screen.dart` … 本体（生成・操作・進行）
* テスト: `test/widget_test.dart` / `test/maze_test.dart`

## 未着手（Phase 4）
* [ ] 最短手数の表示・通った道の表示
* [ ] スワイプ操作
* [ ] タイムアタック・ランキング
* [ ] Web版最適化
