import 'package:flutter/painting.dart';

/// 配色（`design/notes.md` の「配色」。モック `style.css` の変数と同じ値）。
class Palette {
  const Palette._();

  static const Color paper = Color(0xFFF0F2F5); // 地
  static const Color sheet = Color(0xFFFFFFFF); // カード
  static const Color accent = Color(0xFF7F031A); // 強調と操作・今日
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1F1D1A); // 文字
  static const Color muted = Color(0xFF5E5A53); // 補助の文字
  static const Color rule = Color(0xFFD8D3C8); // 罫線（文字には使わない）
  static const Color income = Color(0xFF2F6B4F); // 収入（「+」も付ける）
  static const Color soft = Color(0xFFF5F5F5); // 入力欄の地

  static const String serif = 'Hiragino Mincho ProN';
  static const String sans = 'Hiragino Sans';
}
