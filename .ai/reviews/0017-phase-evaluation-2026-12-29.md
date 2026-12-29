# 0017 — 秘書の段階の評価（2026-12-29・実装・M1）

秘書の段階の評価（2026-12-29・実装・M1）。秘書（固定コード）が評価の記録から書いた（DLG-18）。

## 観点ごとの所見

- 方向性: M1 の実装はまだ 0 件である。app/ にあるのは ios/Runner の 2 ファイルと OCR の道具だけで、pubspec.yaml も lib/ もない。TC は 0/83。YOH-164（マスターの用意）は 12-27 に done になり、YOH-123 の前に要るものは揃った。それでも 12-29 のマージは、アプリ名の OQ-010、gaps のチケット作り、アプリ名のそろえの確かめだった。ブリーフの中心の体験には、まだ一歩も近づいていない。
- 妥当性: 今の M の外の M2 の ADR 0011〜0014 が、今も『採用』のままである。gaps の G-065 は、ジョブのチケット（YOH-082）を待つ行なのに [外待ち] にしていて、外待ちの意味から外れている。
- チケットの質: 手で確かめる TC の受け持ちが、ジョブの実装のチケット（YOH-036・YOH-037・YOH-039）になっている。Android の TC を仮想端末にすることも、iOS の TC を担当マスターの実機の確認のチケットにすることも、できていない。M2 の YOH-157 は、今も 7 つの機能を 1 枚に抱えている。
- 成果物の質: 達成の条件のうち 4 つが満たされていない（M1 のチケットの done・TC の通過・手の TC の受け持ち・担当マスターのチケットの done）。e2e/ も scripts/e2e-build.sh もない。check.sh に flutter test の行もない。帳簿では、G-056・G-066 の記述がチケットの今の状態と合わない。
- 進め方: ジョブの Bash は `sh scripts/check.sh` だけに絞られている。そのため、YOH-123 の受け入れ確認（prepare.sh・command -v flutter）をジョブでは満たせない。retros には『秘書がワークツリーで prepare.sh を動かす』とあるが、2 日たってもその形跡がなく、ほかの変更が選ばれ続けている。前に要るものが済まないまま出す失敗も、YOH-082・YOH-083 で繰り返された。

## 指摘

### R-075 — ジョブの Bash の絞りで YOH-123 を満たせない

- 区別: 中
- 評価の ID: E-057
- 観点: 進め方
- 行き先: チケット（→ YOH-169）
- 向かう M: M2
- 場所: .ai/retros.md の「YOH-123 の 1 回目」・.ai/tickets/YOH-123 の「範囲」と「受け入れ確認」・.ai/gaps.md の G-044
- 根拠: .ai/retros.md, .ai/tickets/YOH-123-g044-confirm-flutter-sdk-after-oq008.md, .ai/gaps.md, .ai/adr/0010-provision-flutter-sdk-in-worktree.md
- 何が: 12-27 の YOH-123 のジョブでは、Bash が `sh scripts/check.sh` だけに絞られていた。`sh scripts/prepare.sh`・`command -v flutter`・PATH の表示は断られている。一方、YOH-123 の受け入れ確認は、ジョブの中で prepare.sh の前の PATH を見ること、.flutter-sdk/ を用意すること、使われた flutter の道を確かめることを求める。check.sh は flutter の道を出さないので、ジョブの道具の範囲では原理的に done にできない。retros と G-044 は『秘書がこのワークツリーで prepare.sh を動かして確かめる』としているが、その結果はどの文書にもない。YOH-080 の 3 回の失敗と同じ原因（ジョブの道具の許可の範囲）が、4 回目も止めている。
- 直し方: ジョブが動かせる命令の範囲を、YOH-123 の受け入れ確認に合わせる。具体的には、prepare.sh と flutter --version の出力を check.sh か scripts/checks/ の確かめに出させ、check.sh だけで確かめられる形に直す。または、秘書がワークツリーで prepare.sh を動かした結果をチケットに書き、YOH-123 をその記録で閉じる形に範囲を直す。

### R-076 — 手の TC が実機の確認のマスターのチケットにない

- 区別: 中
- 評価の ID: E-058
- 観点: 成果物の質
- 行き先: チケット（→ YOH-170）
- 向かう M: M2
- 場所: .ai/tests/test-plan.md の TC-052〜TC-055・TC-078・TC-079・TC-084・TC-085 の受け持つチケットの列・e2e/・scripts/e2e-build.sh
- 根拠: .ai/tests/test-plan.md, .ai/tickets/YOH-036-stage3-implementation.md, .ai/tickets/YOH-037-stage4-implementation.md, .ai/tickets/YOH-039-stage5-implementation.md
- 何が: 手で確かめる 8 件の TC は、担当がジョブの実装のチケット（YOH-036・YOH-037・YOH-039）に受け持たれている。`種類: 実機の確認`・`担当: マスター` のチケットはない。Android の分（TC-053・TC-055・TC-079・TC-085）は、画面を通した流れ・権限の許可と拒否・ほかのアプリを開くこと・機内モードを確かめるもので、仮想端末で確かめられる。それなのに方式は『手』のままである。e2e/ の Maestro の流れも、scripts/e2e-build.sh もない。
- 直し方: Android の 4 件は方式を `仮想端末` にし、e2e/TC-NNN-<題>.yaml を 1 件ずつ書くチケットを切る。あわせて scripts/e2e-build.sh を置くチケットを、YOH-080 のあとに切る。iOS の 4 件は `種類: 実機の確認`・`担当: マスター` の M1 のチケットに受け持たせ、受け持つチケットの列にその ID を書く。

### R-077 — CI に Flutter がなく YOH-080 で赤になる

- 区別: 中
- 評価の ID: E-059
- 観点: 進め方
- 行き先: 持ち越し（仕分け）
- 場所: .ai/gaps.md の G-046（[外待ち] 待つ相手: 秘書）
- 根拠: .ai/gaps.md, scripts/check.sh, .ai/environment.md
- 何が: G-046 によると、今の CI には Flutter SDK がない。YOH-080 が check.sh に `flutter test --no-pub` を足すと、CI は赤になる。CI の用意は秘書の側の作業だが、いつ・どう用意するかの記録がない。段 1 の最初の実装で『CI が緑』の条件が崩れる道筋が、先に見えている。
- 直し方: YOH-080 を出す前に、秘書の CI の側で .flutter-version の版の Flutter SDK と prepare.sh の段を用意する。G-046 の行にその用意が済んだ日を書いてから、YOH-080 を出す。

### R-078 — G-065 がジョブのチケットを待つのに外待ち

- 区別: 軽微（帳簿）
- 評価の ID: E-060
- 観点: 妥当性
- 行き先: 持ち越し（仕分け）
- 場所: .ai/gaps.md の G-065
- 根拠: .ai/gaps.md, .ai/tickets/YOH-082-stage1-month-view.md
- 何が: G-065 は『[外待ち] 待つ相手: YOH-082』である。しかし YOH-082 は担当ジョブの実装のチケットで、外の作業ではない。外待ちにしたことで、『M1 に向かう gaps の行にすべてチケットがある』の点検から外れている。
- 直し方: 次にこの行に触れる変更で [外待ち] を外し、受け持つ YOH-083 を行に書く。
