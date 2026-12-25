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
- `external.py`: レポジトリの外のサンプルでの計測（FR-043・TC-114）。外のディレクトリの `samples.json`（`samples.json` と同じ形。要る鍵は
  `id`・`condition`・`total`・`date`・`store`）と id ごとの画像（`<id>.png|jpg|jpeg|heic` を 1 つ。中身は開かない）、
  結果の JSONL を `metrics.py` の集計に渡し、同じ 11 列の行を標準出力にだけ出す（OCR は動かさない）:
  `python3 app/tool/ocr_samples/external.py <外のディレクトリ> <results.jsonl> --date D --os OS --device 機種 --model モデル --commit C`
  （5 つの引数は必須）。何かを開く前に、ディレクトリ・一覧・結果のファイルを `realpath` で解き、レポジトリの中なら何も読まずに 1 で終わる。
  一覧の形の誤り（鍵がない・id が `/` や `..` を含む・`total` が 0 以上の整数か null でない・空・id の重なり）、画像がない・2 つある・
  レポジトリの中を指すリンクのときも 1 で終わる。結果にない id・一覧にない id は `metrics.py` と同じく、行を出したうえで 1
- `timing.py`: NFR-009 の時間（撮影または画像の選択から確認カードまで）の集計（TC-091）。
  計測用のビルドのログの JSONL（`{"source": "camera"|"picker", "ms": 0 以上の数}` を 1 回ごとに 1 行）から「記録の形」の 9 列の行
  （全体と取り込み方ごと）を作る:
  `python3 app/tool/ocr_samples/timing.py <results.jsonl> --date D --os "OS・版" --device 機種 --commit C`（4 つの引数は必須）。
  1 行目は「最初の 1 枚」で、中央値と最大に含めない。中央値が 3,000 ms を超えた行は「超えた」で、標準エラーに案内を出す。
  断る入力は 1 で終わる
- `layer_a.py`: 層 A の入力 `app/test_resources/ocr_layer_a/cases.json`（60 件の行と正解）を、`lines.build_lines` から
  決まった形で書く（TC-092）。`python3 app/tool/ocr_samples/layer_a.py` で書き、`--check` で一覧と合うか点検する
  （0 か 1 で終わる）。一覧が `validate.py` の点検に通らないときは、書かずに 1 で終わる。TC-001（`flutter test`）はこの JSON を読む
- `validate.py`: 一覧と画像の点検（TC-003）。`python3 app/tool/ocr_samples/validate.py`
- `run_tests.py`: `tests/` を動かし、JUnit XML を `test-results/ocr-samples.xml` に書く（`scripts/check.sh` から動く。
  テスト名に `TC-NNN` が要る）。失敗・エラー・skip・期待した失敗・期待しない成功は、どれも失敗で、1 で終わる（TC-090）
- `render.py`: 画像を描き直す（開発機だけ。Pillow と Noto Sans JP が要る）
- `place.py`: マスターが秘書に渡す前に、出力を手元で点検する道具（`--dest` に写し、`--samples` のファイルの `font.sha256` を書き換える）。
  `app/test_resources/ocr/` に置くのは YOH-124 で秘書の `copy`

## 画像の描き直し

```
sh scripts/prepare.sh ocr-samples
.venv/bin/python app/tool/ocr_samples/render.py
```

`render.py` は `<id>.png`・`lines.json`・`README.md` を `app/test_resources/ocr/` に書く（出力先は変えられない）。
`font.sha256` がまだ固定されていないので、そのままでは `check.sh` が通らない。描いたあと `app/test_resources/ocr/` を
レポジトリの外へ移し（例: `mv app/test_resources/ocr ~/ocr-out`）、そのディレクトリと、`prepare.sh` が表示した
SHA-256 を秘書に渡す。`check.sh` は点検するだけで、描き直さない。置くのは秘書の変更（YOH-124）で、秘書が 62 個のファイルを写し、
ジョブが `font.sha256` を固定する。渡す前の手元の点検には `place.py` を使う。`place.py` は `--samples` のファイル
（既定はレポジトリの `samples.json`）の `font.sha256` を書き換えるので、一時のコピーを指す:

```
cp app/tool/ocr_samples/samples.json <一時のディレクトリ>/samples.json
python3 app/tool/ocr_samples/place.py <出力のディレクトリ> --font-sha256 <SHA-256> --dest <一時のディレクトリ>/ocr --samples <一時のディレクトリ>/samples.json
```

`place.py` は、60 個の `<id>.png`・`lines.json`・`README.md` のほかのファイル、シンボリックリンク、5 MB を超えるファイル、
点検に通らない出力、置き場と同じディレクトリの出力を断り（1 で終わり、何も書かない）、通ったときだけ `--dest` に写して
一覧の `font.sha256` を固定する。

画像は G-039（YOH-124）で置く。`app/test_resources/ocr/` ができるまで、TC-003 は一覧と描く行だけを点検する。
できたあとは、画像のファイル・`lines.json`・ライセンスの表示（個人の情報の点検つき）・`font.sha256` が 64 桁の16進数で
固定されていることも点検する。
