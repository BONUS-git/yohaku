# YOH-078 G-039 OCR の計測の画像 60 枚を置く
状態: open
M: M1
種類: 実装
担当: 秘書

## 目的

`.ai/gaps.md` の G-039 の (b)。YOH-018 の描く道具（`app/tool/ocr_samples/render.py`）で描いた画像を
`app/test_resources/ocr/` に置き、TC-003 の画像の点検が動くようにする。YOH-073 の子。受け持つ TC はない
（TC-003 は YOH-018 の TC で、画像があるときの点検が動くようになる）。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-078 の行の「前に要るもの」が done
- `roadmap.md` の M1 の「着手の前に済ませるチケット」の表の下の (e)（着手の前に範囲の画面と機能を数え、2 つ以上なら先に子に分ける）
- 描く作業にはネットワークが要る（Pillow と Noto Sans JP の取得）ので、ジョブの中では描けない。
  マスターが開発機で `sh scripts/prepare.sh ocr-samples` と `render.py`（`app/tool/ocr_samples/README.md`）を動かして描く
- 受け渡し `[assumed]`: マスターは描いた出力のディレクトリ（`<id>.png` 60 枚・`lines.json`・フォントのライセンスの表示）と、
  `prepare.sh` が表示したフォントの sha256 を、秘書に渡す（レポジトリには直接置かない。コミットは秘書が行う）。
  ジョブは渡されたものを `app/tool/ocr_samples/place.py` で点検して `app/test_resources/ocr/` に置く。渡されていないあいだは、このチケットは open のまま

## 範囲

- ジョブが作るもの: マスターが描いた出力を `place.py`（点検してから置き、`font.sha256` を固定する）で `app/test_resources/ocr/` に置く（60 枚の `<id>.png`・`lines.json`・`README.md`・
  フォントのライセンスの表示）。`samples.json` の `font.sha256` を `prepare.sh` が表示した値で固定する。
  画像に実在の店・人・団体の名と個人の情報がないことを TC-003 で確かめる
- マスターがするもの（描く）: 開発機での描き直しと、出力・sha256 を秘書に渡すこと
- マスターが確かめるもの: できた画像に実在の店・人・団体の名と個人の情報がないこと
- 変えない: YOH-018 の道具・一覧・集計の仕様（変えるなら TC-002・TC-003・TC-090 も同じ変更で直す）

## 受け入れ確認

- 60 枚の画像・`lines.json`・フォントのライセンスの表示が `app/test_resources/ocr/` にあり、TC-003 の画像の点検が通る。
  画像に、実在の店・人・団体の名と個人の情報がない
- `font.sha256` が固定されている
- `sh scripts/check.sh` が通る
