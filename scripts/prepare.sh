#!/bin/sh
# 依存の準備（ネットワークありで動かす。check.sh は準備なしでネットワークなしで動く）。
#
#   sh scripts/prepare.sh               Flutter の依存を入れる。app/pubspec.yaml があれば flutter pub get
#                                       を .pub-cache/ で動かす。
#                                       pubspec がないか flutter がなければ、分かる文を出して 0 で終わる（YOH-075）
#   sh scripts/prepare.sh ocr-samples   OCR の計測の画像を描き直す道具（render.py）の準備
#
# どの対象でも最初に PUB_CACHE をレポジトリの中の .pub-cache/ に向ける（ホームの下に書かない）。
#
# ocr-samples: python3 の確認、.venv に Pillow、Noto Sans JP（noto-cjk の Sans2.004 の日本語）を
# app/tool/ocr_samples/.fonts/ に取る。check.sh（テスト）には要らない。画像を描き直すときだけ要る。
set -eu
cd "$(dirname "$0")/.."

# Flutter と Dart の依存の置き場（pub のキャッシュ）は、ホームの下でなくレポジトリの中の .pub-cache/（YOH-075）。
# check.sh も同じ置き場を使う。パスは実行時に求める。
PUB_CACHE="$(pwd)/.pub-cache"
export PUB_CACHE
mkdir -p "$PUB_CACHE"

target="${1:-}"
case "$target" in
"")
    if [ ! -f app/pubspec.yaml ]; then
        echo "prepare: app/pubspec.yaml がまだないので Flutter の依存は入れない（置き場 .pub-cache/ は用意した。OCR の画像の道具は: sh scripts/prepare.sh ocr-samples）"
        exit 0
    fi
    if command -v flutter >/dev/null 2>&1; then
        (cd app && flutter pub get)
    else
        echo "prepare: Flutter SDK がない（flutter が見つからない）。app/ の依存は入れていない。用意するものは .ai/environment.md の「マスターが用意するもの」" >&2
        exit 0
    fi
    echo "prepare: ok（依存の置き場は .pub-cache/）"
    exit 0
    ;;
ocr-samples) ;;
*)
    echo "prepare: 知らない対象: $target" >&2
    exit 2
    ;;
esac

command -v python3 >/dev/null 2>&1 || { echo "prepare: python3 がない" >&2; exit 1; }
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' || { echo "prepare: python3 は 3.9 以上が要る" >&2; exit 1; }

[ -d .venv ] || python3 -m venv .venv
.venv/bin/python -m pip install --quiet "Pillow>=10,<12"

font_dir=app/tool/ocr_samples/.fonts
font_file=$(python3 -c 'import json; print(json.load(open("app/tool/ocr_samples/samples.json", encoding="utf-8"))["font"]["file"])')
want=$(python3 -c 'import json; print(json.load(open("app/tool/ocr_samples/samples.json", encoding="utf-8"))["font"]["sha256"] or "")')
mkdir -p "$font_dir"
if [ ! -f "$font_dir/$font_file" ]; then
    tmp=$(mktemp -d)
    curl -fsSL -o "$tmp/font.zip" "https://github.com/notofonts/noto-cjk/releases/download/Sans2.004/08_NotoSansCJKjp.zip"
    unzip -q -o "$tmp/font.zip" "$font_file" -d "$font_dir"
    rm -rf "$tmp"
fi
got=$(.venv/bin/python -c 'import hashlib, sys; print(hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())' "$font_dir/$font_file")
if [ -z "$want" ]; then
    echo "prepare: samples.json の font.sha256 が空。このフォントの SHA-256 を書いて固定する: $got"
elif [ "$got" != "$want" ]; then
    echo "prepare: フォントの SHA-256 が samples.json と違う（$got）" >&2
    exit 1
fi
echo "prepare: ocr-samples ok。描き直し: .venv/bin/python app/tool/ocr_samples/render.py"
