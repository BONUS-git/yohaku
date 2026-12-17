# YOH-073 G-039 OCR の読み取りの確かめと画像と実機の計測を作る
状態: open
M: M1
種類: 実装
担当: ジョブ

## 目的

`.ai/gaps.md` の G-039 を作る親のチケット。YOH-018 が作った道具・一覧・集計（TC-002・TC-003・TC-090）の上に、
読み取りの確かめ（TC-001）・描いた画像・実機の計測（TC-004・TC-005）を足し、`report.md` の「動作確認」に記録する
（NFR-014・NFR-015。G-002）。1 機能ずつの子に分けてあり、TC は子が受け持つ。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-073 の行の子がすべて done
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける。子に分け済み）

## 範囲

子は次の 4 枚（前に要るものは `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表）。

| 子 | 作るもの | 受け持つ TC |
|---|---|---|
| YOH-077 | 層 A の入力 `cases.json` を作る `layer_a.py` とその点検（G-039 の (a) の前半） | TC-092 |
| YOH-088 | `app/test/ocr/` の読み取りの `flutter test`（G-039 の (a) の後半） | TC-001 |
| YOH-078 | `app/test_resources/ocr/` の画像 60 枚・`lines.json`・フォントのライセンスの表示・`font.sha256`（G-039 の (b)） | なし（TC-003 の画像の点検が動く） |
| YOH-079 | 層 B の integration_test と両 OS の実機の計測・`report.md` の「OCR の精度」の小節（G-039 の (c)） | TC-004・TC-005 |

- 変えない: YOH-018 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090 も同じ変更で直す）

## 受け入れ確認

- TC-092 が `sh scripts/check.sh` から動き、通る（YOH-077）
- TC-001 が `sh scripts/check.sh` から動き、通る（YOH-088）
- 60 枚の画像・`lines.json`・フォントのライセンスの表示が `app/test_resources/ocr/` にあり、TC-003 の画像の点検が通る。
  画像に、実在の店・人・団体の名と個人の情報がない（YOH-078）
- TC-004・TC-005 の結果が、`tests/test-plan.md` の「記録の形」で `report.md` の「動作確認」に iOS と Android の両方ある（YOH-079）
- `.ai/gaps.md` の G-039 の (a)・(b)・(c) を受け持つ YOH-077・YOH-088・YOH-078・YOH-079 が、すべて done
- `.ai/gaps.md` の G-039 が「決定」で、理由に「残りはない」がある
- `sh scripts/check.sh` が通る
