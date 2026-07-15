// 画面が表示されることを確認する簡単なテストです。
// （1秒タイマーを使うので、最後に画面を差し替えて止めます）

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:maze/main.dart';

void main() {
  testWidgets('タイトルが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const MazeApp());
    await tester.pump();

    expect(find.text('迷路'), findsOneWidget);
    expect(find.text('ふつう'), findsOneWidget);

    // 後片付け：周期タイマーを止める
    await tester.pumpWidget(const SizedBox());
  });
}
