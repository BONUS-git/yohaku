import 'package:flutter/widgets.dart';

void main() {
  runApp(const YohakuApp());
}

/// ルートの部品。画面は後のチケットが足す（YOH-080 は骨組みだけ）。
/// 画面の部品には作るときから Semantics の identifier を付ける（仮想端末の流れが押す目印）。
class YohakuApp extends StatelessWidget {
  const YohakuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        identifier: 'app-root',
        container: true,
        child: const SizedBox.expand(),
      ),
    );
  }
}
