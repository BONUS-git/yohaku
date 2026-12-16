# 0009 — OCR の計測の道具と層 A を Python で書く

- 状態: 採用
- 日付: 2026-12-16

## 背景

ADR 0005 の層 A（TC-002 の集計・TC-003 の一覧の点検）と、サンプルの画像を描く道具を、どの言語で書くかが決まっていなかった。
`environment.md` は層 A を `app/test/ocr/` の `flutter test` に置くとしていたが、`app/`（Flutter）はまだなく、この開発機に
Flutter SDK もない。集計・そろえ方・一覧の点検・画像の描画は、アプリの部品に触れない純粋な処理で、アプリの読み取りの規則
（TC-001）とは別に確かめられる。

## 決定

- 画像を描く道具・集計・そろえ方・一覧の点検（TC-002・TC-003）は、`app/tool/ocr_samples/` に Python 3 の標準ライブラリだけで書き、
  unittest を `scripts/check.sh` から `python3` で動かす。結果は JUnit XML を `test-results/` に出す
- 画像を描き直す `render.py` だけ Pillow と Noto Sans JP を使い、開発機で `sh scripts/prepare.sh ocr-samples` のあとに動かす。
  `check.sh` は `render.py` を動かさず、描いた画像と一覧を点検するだけにする
- 読み取りの規則を確かめる TC-001 は、アプリの Dart のコードを呼ぶので `app/test/ocr/` に置き、`flutter test` で動かす（変えない）
- 層 B の結果の集計は、ログに出した JSONL を `metrics.py` で「記録の形」の行にして、人が `report.md` に写す

## 理由

- 集計と点検はアプリの Dart に頼らないので、`app/` と Flutter SDK がなくても今作れ、`check.sh` に毎回入れられる
- 標準ライブラリだけなら準備なしでネットワークなしに動く。Pillow は画像を描き直すときだけ要る
- 画像の描画は Dart から出すより、Python の Pillow の方が劣化（傾き・ぼけ・むら）を少ない量で書ける

## 代わりの案（選ばなかった理由）

- **集計も点検も Dart で `app/test/ocr/` に置く:** `app/` の前に作れない。文書の置き場所の決まりには合うが、頼らない部分を
  先に作れない
- **画像の描画も `check.sh` で毎回動かす:** Pillow とフォントの取得が要り、ネットワークなしの確認に合わない

## 影響

- `environment.md`（スタックの表・準備・OCR の置き場所）と `tests/test-plan.md` を同じ変更で今の状態にする
- 開発機の準備に Python 3.9 以上が要る（`scripts/prepare.sh`）。`check.sh` は `python3` がなければ失敗する
