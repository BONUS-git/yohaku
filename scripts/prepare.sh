#!/bin/sh
# 依存の準備（ネットワークありで動かす。check.sh は準備なしでネットワークなしで動く）。
#
#   sh scripts/prepare.sh               Flutter の依存を入れる。app/pubspec.yaml があれば flutter pub get
#                                       を .pub-cache/ で動かす。
#                                       app/.flutter-version があれば、その版の Flutter を先に使える状態にする
#                                       （PATH の flutter が使えなければ .flutter-sdk/ に公式の配布から入れる。
#                                       使えなければ理由を標準エラーに 1 行出して 1 で終わる。YOH-106）。
#                                       pubspec がないか .flutter-version がなく flutter もなければ、
#                                       分かる文を出して 0 で終わる（YOH-075）
#   sh scripts/prepare.sh ocr-samples   OCR の計測の画像を描き直す道具（render.py）の準備
#
# 引数なしの準備は、Flutter と Dart の設定と統計の置き場（HOME・XDG_CONFIG_HOME）も .flutter-home/ に向ける
# （ホームの下に書かない。ADR 0016）。models.sha256 に行があれば OCR のモデルの SHA-256 を照らす。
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

# 失敗は標準エラーにちょうど 1 行（prepare: 理由）を出して 1 で終わる（YOH-106）
fail() {
    echo "prepare: $1" >&2
    exit 1
}

# 使えない Flutter の原因を problem に入れて 1 を返す。$1 = flutter の実行ファイル、$2 = 期待する版
sdk_problem() {
    sp_f=$1
    sp_want=$2
    problem=""
    if [ ! -x "$sp_f" ]; then
        problem="flutter に実行ビットがない"
        return 1
    fi
    sp_root=$(python3 -I -c 'import os, sys; print(os.path.dirname(os.path.dirname(os.path.realpath(sys.argv[1]))))' "$sp_f" 2>/dev/null) || sp_root=""
    if [ -z "$sp_root" ]; then
        problem="flutter の SDK の根元が求められない"
        return 1
    fi
    if [ -d "$sp_root/bin/cache" ]; then
        sp_w="$sp_root/bin/cache"
    else
        sp_w="$sp_root/bin"
    fi
    if [ ! -w "$sp_w" ]; then
        problem="SDK の bin/cache/ に書き込めない"
        return 1
    fi
    # 標準エラーも受ける（初めて動くときの書き込みの失敗の文を、理由に残すため）
    sp_out=$("$sp_f" --version 2>&1 </dev/null) || true
    if [ -z "$sp_out" ]; then
        problem="flutter --version の出力がない"
        return 1
    fi
    sp_ver=$(printf '%s\n' "$sp_out" | sed -n 's/^Flutter \([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1)
    if [ -z "$sp_ver" ]; then
        sp_first=$(printf '%s\n' "$sp_out" | head -n 1 | tr -d '\r' | cut -c 1-200)
        problem="flutter --version から版を読み取れない（1 行目: ${sp_first}）"
        return 1
    fi
    if [ "$sp_ver" != "$sp_want" ]; then
        problem="flutter の版が違う（${sp_ver}。要るのは ${sp_want}）"
        return 1
    fi
    return 0
}

# app/.flutter-version の版の Flutter を使える状態にする。使えなければ fail。
# 入れた SDK は .flutter-sdk/（レポジトリの中）。一時の場所もその中
ensure_flutter_sdk() {
    IFS= read -r want <app/.flutter-version || true
    command -v python3 >/dev/null 2>&1 || fail "python3 がない（Flutter SDK の用意に要る）"
    command -v sed >/dev/null 2>&1 || fail "sed がない（Flutter SDK の用意に要る）"
    command -v head >/dev/null 2>&1 || fail "head がない（Flutter SDK の用意に要る）"
    if [ -z "$(printf '%s\n' "$want" | sed -n '/^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*$/p')" ]; then
        fail "app/.flutter-version が X.Y.Z の形でない"
    fi

    # (a) .flutter-sdk/ に同じ版がある
    if [ -f .flutter-sdk/flutter/bin/flutter ] && [ -f .flutter-sdk/VERSION ] &&
        [ "$(cat .flutter-sdk/VERSION)" = "$want" ]; then
        PATH="$(pwd)/.flutter-sdk/flutter/bin:$PATH"
        export PATH
        sdk_problem "$(pwd)/.flutter-sdk/flutter/bin/flutter" "$want" || fail "Flutter SDK（.flutter-sdk/）が使えない: $problem"
        return 0
    fi

    # (b) PATH の flutter をそのまま使えるか。command -v は実行ビットのないファイルを見つけないので自分で探す
    found=""
    oldifs=$IFS
    IFS=:
    for d in $PATH; do
        [ -n "$d" ] || d=.
        if [ -f "$d/flutter" ]; then
            found="$d/flutter"
            break
        fi
    done
    IFS=$oldifs
    if [ -z "$found" ]; then
        echo "prepare: PATH に flutter が見つからない。Flutter $want を .flutter-sdk/ に入れる"
    elif sdk_problem "$found" "$want"; then
        return 0
    else
        echo "prepare: PATH の flutter は使えない（${problem}）。Flutter $want を .flutter-sdk/ に入れる"
    fi

    # (c) 公式の配布の一覧から取って入れる
    for t in curl unzip tar; do
        command -v "$t" >/dev/null 2>&1 || fail "$t がない（Flutter SDK の用意に要る）"
    done
    case "$(uname -s)" in
    Darwin) os=macos ;;
    Linux) os=linux ;;
    *) fail "知らない OS（Flutter SDK を取れない）" ;;
    esac
    case "$(uname -m)" in
    arm64 | aarch64) arch=arm64 ;;
    x86_64) arch=x64 ;;
    *) fail "知らないアーキテクチャ（Flutter SDK を取れない）" ;;
    esac
    # [assumed] 一覧の URL は試験のために YOHAKU_FLUTTER_RELEASES_URL で替えられる
    list_url="${YOHAKU_FLUTTER_RELEASES_URL:-https://storage.googleapis.com/flutter_infra_release/releases/releases_${os}.json}"
    proto='=https'
    case "$list_url" in
    file://*) proto='=https,file' ;;
    esac

    mkdir -p .flutter-sdk
    tmp=$(mktemp -d .flutter-sdk/.tmp.XXXXXX) || fail "一時の場所を作れない（.flutter-sdk/）"
    trap 'rm -rf "$tmp"' EXIT

    curl -fsL --proto "$proto" --proto-redir =https -o "$tmp/releases.json" "$list_url" || fail "Flutter の配布の一覧を取れない"
    sel=$(python3 -I -c '
import json, re, sys
path, want, arch = sys.argv[1:4]
data = json.load(open(path, encoding="utf-8"))
base = data["base_url"].rstrip("/")
for r in data["releases"]:
    if r.get("channel") != "stable" or r.get("version") != want or r.get("dart_sdk_arch", "x64") != arch:
        continue
    a = r.get("archive", "")
    s = str(r.get("sha256", "")).lower()
    if ".." in a or a.startswith("/") or re.search(r"\s", a) or not re.fullmatch(r"[0-9a-f]{64}", s):
        continue
    if not (a.endswith(".zip") or a.endswith(".tar.xz")):
        continue
    print(base + "/" + a, s)
    sys.exit(0)
sys.exit(1)
' "$tmp/releases.json" "$want" "$arch" 2>/dev/null) || fail "配布の一覧に Flutter $want の stable（${arch}）がないか、一覧を読めない"
    archive_url=${sel% *}
    want_sha=${sel##* }
    curl -fsL --proto "$proto" --proto-redir =https -o "$tmp/archive" "$archive_url" || fail "Flutter $want のアーカイブを取れない"
    got_sha=$(python3 -I -c 'import hashlib, sys; print(hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())' "$tmp/archive" 2>/dev/null) || got_sha=""
    [ "$got_sha" = "$want_sha" ] || fail "Flutter $want のアーカイブの SHA-256 が一覧と合わない"
    mkdir "$tmp/x"
    case "$archive_url" in
    *.zip) unzip -q "$tmp/archive" -d "$tmp/x" 2>/dev/null || fail "Flutter $want のアーカイブを展開できない" ;;
    *) tar -xJf "$tmp/archive" -C "$tmp/x" 2>/dev/null || fail "Flutter $want のアーカイブを展開できない" ;;
    esac
    [ -f "$tmp/x/flutter/bin/flutter" ] || fail "展開したアーカイブに flutter/bin/flutter がない"
    rm -f .flutter-sdk/VERSION
    rm -rf .flutter-sdk/flutter
    mv "$tmp/x/flutter" .flutter-sdk/flutter || fail "Flutter SDK を .flutter-sdk/ に置けない"
    printf '%s\n' "$want" >.flutter-sdk/VERSION
    rm -rf "$tmp"
    trap - EXIT

    PATH="$(pwd)/.flutter-sdk/flutter/bin:$PATH"
    export PATH
    sdk_problem "$(pwd)/.flutter-sdk/flutter/bin/flutter" "$want" || fail "入れた Flutter SDK が使えない: $problem"
    echo "prepare: Flutter $want を .flutter-sdk/ に入れた"
}

target="${1:-}"
case "$target" in
"")
    # Flutter と Dart は初めて動くとき、設定と利用の統計の印を利用者のホームの下へ書く。
    # 置き場をレポジトリの中の .flutter-home/ に向け、統計の送信も止める（G-025 の (a)・ADR 0016）。
    # check.sh の flutter test を動かす scripts/checks/flutter_test.sh も同じ置き場を使う
    HOME="$(pwd)/.flutter-home"
    XDG_CONFIG_HOME="$(pwd)/.flutter-home/.config"
    FLUTTER_SUPPRESS_ANALYTICS=true
    export HOME XDG_CONFIG_HOME FLUTTER_SUPPRESS_ANALYTICS
    mkdir -p "$XDG_CONFIG_HOME"
    if [ -f app/.flutter-version ]; then
        ensure_flutter_sdk
    fi
    if [ ! -f app/pubspec.yaml ]; then
        echo "prepare: app/pubspec.yaml がまだないので Flutter の依存は入れない（置き場 .pub-cache/ は用意した。OCR の画像の道具は: sh scripts/prepare.sh ocr-samples）"
        exit 0
    fi
    # OCR のモデルの SHA-256 を照らす（行がなければ何もしない。YOH-034 がモデルと行を置く）
    if [ -f app/assets/ocr/models.sha256 ] && grep -Eqv '^[[:space:]]*(#|$)' app/assets/ocr/models.sha256; then
        command -v python3 >/dev/null 2>&1 || fail "python3 がない（OCR のモデルの照らし合わせに要る）"
        python3 -B scripts/checks/tc129_ocr_models.py >/dev/null || fail "OCR のモデルの SHA-256 が app/assets/ocr/models.sha256 と合わない"
    fi
    if command -v flutter >/dev/null 2>&1; then
        (cd app && flutter pub get)
        # flutter test がネットワークなしで動くよう、エンジンの部品を先に取る
        flutter precache --universal || echo "prepare: flutter precache に失敗した（flutter test がネットワークなしで動かないかもしれない）" >&2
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
