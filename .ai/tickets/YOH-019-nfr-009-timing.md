# YOH-019 NFR-009 の時間のログの形・記録の形・集計を作る
状態: done
M: M1
種類: 実装

## 目的

NFR-009（撮影または画像の選択から確認カードが出るまで、1 枚あたり目安 3 秒以内）の時間を測る道具のうち、端末なしで
作れる部分（ログの形・記録の形・集計）を作る。`mvp.md` の「M1 の完了の目安」と `roadmap.md` の M1 の受け入れ条件が求める
NFR-009 の計測の、集計の部品を受け持つ。TC-091 を受け持つ。両 OS の実機の計測（TC-006）は G-040。計測のビルドは YOH-074、実機の計測は YOH-152。

## 依存

- `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-019 の行の「前に要るもの」が done

## 範囲

- `app/tool/ocr_samples/timing.py`（標準ライブラリだけの Python。ADR 0009 と同じ理由）: 時間のログの JSONL
  `{"source": "camera"|"picker", "ms": 0 以上の数}` を読み、「記録の形」の 9 列の行（全体と取り込み方ごと）を出す。
  1 行目は「最初の 1 枚」で中央値と最大に含めない。中央値が 3,000 ms を超えたら「超えた」[assumed]。断る入力は 1 で終わる
- `app/tool/ocr_samples/tests/test_tc091_timing.py`（TC-091）。`scripts/check.sh` から動く
- `tests/test-plan.md` の「NFR-009 の時間の計測」の節（測る区間・ビルド・回数・3 秒の決め方・ログの形・記録の形）[assumed]
- 変えない: 実機の計測（G-040。計測のビルドは YOH-074、実機の計測は YOH-152）。`app/` のコード

## 受け入れ確認

- TC-091 が `sh scripts/check.sh` から動いて通り、`test-results/ocr-samples.xml` に skip がない
- `timing.py` が、最初の 1 枚を外した中央値・最大、取り込み方ごとの行、3 秒の境目、断る入力、必須の引数のとおりにふるまう
- `tests/test-plan.md` に「NFR-009 の時間の計測」の節と TC-091 の行がある
- 実機の部分（TC-006）は `.ai/gaps.md` の G-040 にあり、題に G-040 を持つ open の YOH-152 がある（計測のビルドは YOH-074）
- `sh scripts/check.sh` が通る
