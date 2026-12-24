# YOH-114 G-039 OCR の計測の画像 60 枚を開発機で描いて渡す
状態: open
M: M1
種類: 実装
担当: マスター

## 目的

`.ai/gaps.md` の G-039 の (b) のうち、ネットワークが要る「描く」作業。Pillow と Noto Sans JP の取得にネットワークが要り、
ジョブの中では描けないので、マスターが開発機で描き、出力と sha256 を秘書に渡す。
渡されたものを `app/test_resources/ocr/` に置くのは YOH-124。YOH-073 の子の YOH-124 の前に要るもの。受け持つ TC はない。

## 依存

- 前に要るもの: `roadmap.md` の「段の受け入れ条件の計測を作るチケット」の表の、YOH-114 の行の「前に要るもの」が done
- 開発機のネットワーク（`environment.md` の「マスターの手元で用意するもの」）

## 範囲

- マスターがするもの（`[assumed]`）:
  1. 開発機で `sh scripts/prepare.sh ocr-samples` を動かす。Pillow と Noto Sans JP を取得し、フォントの sha256 が表示される
  2. `app/tool/ocr_samples/render.py` を動かして描く（手順は `app/tool/ocr_samples/README.md`）
  3. 出力のディレクトリ（レポジトリの外で、秘書が `copy` で写せる場所。`<id>.png` 60 枚・`lines.json`・`README.md`・
     フォントのライセンスの表示）と、表示された sha256 を秘書に渡す（レポジトリには直接置かない。コミットは秘書が行う）。
     渡す前に、`samples.json` を一時のディレクトリへ写し（`cp app/tool/ocr_samples/samples.json <一時>/samples.json`）、
     `python3 app/tool/ocr_samples/place.py <出力> --font-sha256 <hex> --dest <一時>/ocr --samples <一時>/samples.json` で点検してよい
     （`place.py` は `--samples` のファイルを書き換えるので、レポジトリの `samples.json` は変わらない）
  4. できた画像に、実在の店・人・団体の名と個人の情報がないことを確かめる
- ジョブが作るもの: なし（置いて点検するのは YOH-124）
- 変えない: YOH-018 の道具・一覧・集計の仕様

## 受け入れ確認

- 出力のディレクトリ（`<id>.png` 60 枚・`lines.json`・`README.md`・フォントのライセンスの表示）と `prepare.sh` が表示した sha256 が、秘書に渡されている
- 画像に、実在の店・人・団体の名と個人の情報がないことを、マスターが確かめた
