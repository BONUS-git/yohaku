# ocr_samples

OCR の精度の計測の道具（YOH-018、ADR 0005・0009）。集計と点検は標準ライブラリだけの Python 3.9 以上で動く。

- `samples.json`: サンプル 60 枚の一覧（正本）。値はすべて見て偽とわかる形（店A・品目1・2099 年の日付）
- `lines.py`: 1 枚に描く文字の行（`build_lines`）。決まった文言はここにだけ置く
- `normalize.py`: 比べる前のそろえ方（金額・日付・店名）
- `metrics.py`: 一致・空・誤りの集計、店名の文字誤り率、条件ごとの内訳、時間。
  層 B のログの JSONL（`{"id", "total", "date", "store", "ms"}` を 1 行ずつ）から「記録の形」の 11 列の行を作る:
  `python3 app/tool/ocr_samples/metrics.py app/tool/ocr_samples/samples.json <results.jsonl> --date D --os OS --device 機種 --model モデル --commit C`
  （5 つの引数は必須）。結果にない id は誤りに数え、一覧にない id は数えない。どちらかがあれば行を出したうえで
  id を標準エラーに出し、1 で終わる。`ms` は 0 以上の数か null
- `timing.py`: NFR-009 の時間（撮影または画像の選択から確認カードまで）の集計（TC-091）。
  計測用のビルドのログの JSONL（`{"source": "camera"|"picker", "ms": 0 以上の数}` を 1 回ごとに 1 行）から「記録の形」の 9 列の行
  （全体と取り込み方ごと）を作る:
  `python3 app/tool/ocr_samples/timing.py <results.jsonl> --date D --os "OS・版" --device 機種 --commit C`（4 つの引数は必須）。
  1 行目は「最初の 1 枚」で、中央値と最大に含めない。中央値が 3,000 ms を超えた行は「超えた」で、標準エラーに案内を出す。
  断る入力は 1 で終わる
- `validate.py`: 一覧と画像の点検（TC-003）。`python3 app/tool/ocr_samples/validate.py`
- `run_tests.py`: `tests/` を動かし、JUnit XML を `test-results/ocr-samples.xml` に書く（`scripts/check.sh` から動く。
  テスト名に `TC-NNN` が要る）。失敗・エラー・skip・期待した失敗・期待しない成功は、どれも失敗で、1 で終わる（TC-090）
- `render.py`: 画像を描き直す（開発機だけ。Pillow と Noto Sans JP が要る）

## 画像の描き直し

```
sh scripts/prepare.sh ocr-samples
.venv/bin/python app/tool/ocr_samples/render.py
```

`app/test_resources/ocr/` に `<id>.png`・`lines.json`・`README.md` を書く。`check.sh` はこれらを点検するだけで、描き直さない。
一覧の `font.sha256` が空のうちは、`prepare.sh` が表示した SHA-256 を書いて固定する。

画像は G-039（YOH-078）で描く。`app/test_resources/ocr/` ができるまで、TC-003 は一覧と描く行だけを点検し、
できたあとは画像のファイルと `lines.json` も点検する。
