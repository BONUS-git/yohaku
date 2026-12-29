/// 桁区切りの数（`1,234`）。
String groupDigits(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// マスの金額。支出は数だけ。収入は 0 より大きいときだけ「+」を付ける。
String cellAmount(int yen, {required bool income}) => income && yen > 0 ? '+${groupDigits(yen)}' : groupDigits(yen);

/// サマリーの数（単位の「円」は別に描く）。
String summaryAmount(int yen, {required bool income}) => cellAmount(yen, income: income);
