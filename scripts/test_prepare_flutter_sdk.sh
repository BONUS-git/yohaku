#!/bin/sh
# TC-105（YOH-106）: prepare.sh が app/.flutter-version の版の Flutter SDK を .flutter-sdk/ に用意することの点検。
# ネットワークなし。偽の配布の一覧と偽のアーカイブを file:// で渡し、書けないホームの環境で prepare.sh を動かす。
# 結果は test-results/prepare-flutter-sdk.xml（JUnit XML）に出す。
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

tmp=$(mktemp -d)
cleanup() {
    chmod -R u+w "$tmp" 2>/dev/null || true
    chmod 755 "$tmp/home" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

VER=9.99.1 # 本物と見分けのつく偽の版

mkdir -p "$tmp/home"
chmod 555 "$tmp/home"

# 最小の PATH。ホストに flutter があっても SDK なしの場合を作れる
mkdir -p "$tmp/bin"
for c in dirname mkdir uname mktemp rm mv cat sed head tr cut chmod curl unzip tar python3; do
    ln -s "$(command -v $c)" "$tmp/bin/$c"
done

case "$(uname -m)" in
arm64 | aarch64) arch=arm64 ;;
*) arch=x64 ;;
esac

# 偽の配布の一覧とアーカイブを作る道具。$1 = dist、$2 = アーカイブの中の版、$3 = 一覧に書く版、
# $4 = flutter のモード（8 進）、$5 = good / badsha / noarchive
cat >"$tmp/mkdist.py" <<'EOF'
import hashlib, json, os, sys, zipfile
dist, inner, listed, mode, kind, arch = sys.argv[1:7]
os.makedirs(os.path.join(dist, "stable"), exist_ok=True)
body = ('#!/bin/sh\nif [ "${1:-}" = "--version" ]; then echo "Flutter %s \u2022 channel stable \u2022 fake"; exit 0; fi\n'
        'echo "SDK=dotflutter ARGS=$*" >>"$FAKE_LOG"\n') % inner
path = os.path.join(dist, "stable", "fake.zip")
if kind != "noarchive":
    with zipfile.ZipFile(path, "w") as z:
        d = zipfile.ZipInfo("flutter/bin/cache/")
        d.external_attr = (0o40755 << 16) | 0x10
        z.writestr(d, "")
        i = zipfile.ZipInfo("flutter/bin/flutter")
        i.external_attr = (0o100000 | int(mode, 8)) << 16
        z.writestr(i, body)
    sha = hashlib.sha256(open(path, "rb").read()).hexdigest()
else:
    sha = "0" * 64
if kind == "badsha":
    sha = "f" * 64
rel = [{"channel": "beta", "version": listed, "dart_sdk_arch": arch, "archive": "beta/none.zip", "sha256": "1" * 64},
       {"channel": "stable", "version": listed, "dart_sdk_arch": arch, "archive": "stable/fake.zip", "sha256": sha}]
json.dump({"base_url": "file://" + dist, "releases": rel}, open(os.path.join(dist, "releases.json"), "w"))
EOF
mkdist() {
    rm -rf "$tmp/dist"
    python3 -I "$tmp/mkdist.py" "$tmp/dist" "$1" "$2" "$3" "$4" "$arch"
}

# PATH に置く偽の SDK。$1 = 名前、$2 = モード、$3 = 版の出力（空なら何も出さない）、$4 = bin/cache のモード
mkpathsdk() {
    mkdir -p "$tmp/$1/bin/cache"
    {
        echo '#!/bin/sh'
        if [ -n "$3" ]; then
            echo "if [ \"\${1:-}\" = \"--version\" ]; then echo \"Flutter $3 • channel stable • fake\"; exit 0; fi"
        else
            echo 'if [ "${1:-}" = "--version" ]; then exit 0; fi'
        fi
        echo "echo \"SDK=$1 ARGS=\$*\" >>\"\$FAKE_LOG\""
    } >"$tmp/$1/bin/flutter"
    chmod "$2" "$tmp/$1/bin/flutter"
    chmod "$4" "$tmp/$1/bin/cache"
}

# 偽のレポジトリ。$1 = 名前、$2 = .flutter-version を置くなら yes
mkrepo() {
    mkdir -p "$tmp/$1/scripts" "$tmp/$1/app"
    cp scripts/prepare.sh "$tmp/$1/scripts/prepare.sh"
    echo "name: fake" >"$tmp/$1/app/pubspec.yaml"
    if [ "${2:-yes}" = yes ]; then echo "$VER" >"$tmp/$1/app/.flutter-version"; fi
}

# prepare.sh を動かす。$1 = 偽のレポジトリ、$2 = PATH、$3 = 一覧の URL（省略なら偽の dist）
run_prepare() {
    : >"$tmp/fake.log"
    rc=0
    (cd "$tmp/$1" && HOME="$tmp/home" PUB_CACHE="$tmp/home/.pub-cache" PATH="$2" FAKE_LOG="$tmp/fake.log" \
        YOHAKU_FLUTTER_RELEASES_URL="${3:-file://$tmp/dist/releases.json}" \
        /bin/sh scripts/prepare.sh >"$tmp/out" 2>"$tmp/err") || rc=$?
    err_lines=$(wc -l <"$tmp/err" | tr -d ' ')
}

results=""
fails=0
total=0
record() {
    total=$((total + 1))
    if [ "$2" -eq 0 ]; then
        results="$results  <testcase name=\"$1\"/>
"
    else
        fails=$((fails + 1))
        results="$results  <testcase name=\"$1\"><failure message=\"$3\"/></testcase>
"
        echo "test_prepare_flutter_sdk: 失敗: $1" >&2
    fi
}

# 入れて 0 で終わり、理由の語が標準出力に出る。$1 = 偽のレポジトリ、$2 = 語
installed_ok() {
    ok=1
    if [ "$rc" -eq 0 ] && grep -Fq "$2" "$tmp/out" &&
        [ "$(cat "$tmp/$1/.flutter-sdk/VERSION" 2>/dev/null)" = "$VER" ] &&
        grep -Fxq "SDK=dotflutter ARGS=pub get" "$tmp/fake.log"; then
        ok=0
    fi
}

# 1 つの失敗が標準エラーのちょうど 1 行で、1 で終わる
failed_one_line() {
    ok=1
    if [ "$rc" -eq 1 ] && [ "$err_lines" -eq 1 ]; then ok=0; fi
}

# 1 .gitignore
ok=1
if grep -Fxq '.flutter-sdk/' .gitignore; then ok=0; fi
record "TC-105 .gitignore に .flutter-sdk/ がある" "$ok" ".gitignore に .flutter-sdk/ の行がない"

# 2 check.sh と prepare.sh
ok=1
if grep -Fq 'scripts/use_flutter_sdk.sh' scripts/check.sh && grep -Fq '.flutter-sdk/flutter/bin:$PATH' scripts/use_flutter_sdk.sh &&
    ! grep -qE '\$HOME|~/' scripts/prepare.sh scripts/check.sh scripts/use_flutter_sdk.sh; then ok=0; fi
record "TC-105 check.sh が .flutter-sdk の bin を PATH の先頭に置く台本を読み、ホームの下を指さない" "$ok" "check.sh が台本を読まないかホームの下を指す"

# 3 PATH に flutter がない
mkrepo r3
mkdist "$VER" "$VER" 755 good
run_prepare r3 "$tmp/bin"
installed_ok r3 "見つからない"
record "TC-105 PATH に flutter がなければ入れる" "$ok" "入らないか文が出ないか pub get が動かない"

# 4 実行ビットがない
mkrepo r4
mkpathsdk sdk4 644 "$VER" 755
run_prepare r4 "$tmp/bin:$tmp/sdk4/bin"
installed_ok r4 "実行ビット"
record "TC-105 実行ビットのない flutter なら入れる" "$ok" "入らないか文が出ない"

# 5 bin/cache に書けない
if [ "$(id -u)" -eq 0 ]; then
    ok=0
else
    mkrepo r5
    mkpathsdk sdk5 755 "$VER" 555
    run_prepare r5 "$tmp/bin:$tmp/sdk5/bin"
    installed_ok r5 "bin/cache/ に書き込めない"
fi
record "TC-105 bin/cache に書けない flutter なら入れる" "$ok" "入らないか文が出ない"

# 6 出力がない
mkrepo r6
mkpathsdk sdk6 755 "" 755
run_prepare r6 "$tmp/bin:$tmp/sdk6/bin"
installed_ok r6 "出力がない"
record "TC-105 出力のない flutter なら入れる" "$ok" "入らないか文が出ない"

# 7 版が違う
mkrepo r7
mkpathsdk sdk7 755 9.98.0 755
run_prepare r7 "$tmp/bin:$tmp/sdk7/bin"
installed_ok r7 "版が違う"
record "TC-105 版の違う flutter なら入れる" "$ok" "入らないか文が出ない"

# 8 版の合う PATH の flutter
mkrepo r8
mkpathsdk sdk8 755 "$VER" 755
mkdist "$VER" "$VER" 755 good
run_prepare r8 "$tmp/bin:$tmp/sdk8/bin" "file://$tmp/none.json"
ok=1
if [ "$rc" -eq 0 ] && [ ! -e "$tmp/r8/.flutter-sdk" ] && grep -Fxq "SDK=sdk8 ARGS=pub get" "$tmp/fake.log"; then ok=0; fi
record "TC-105 版の合う PATH の flutter は取らずに使う" "$ok" "取ったか PATH の flutter で動かない"

# 9 .flutter-sdk/ に同じ版がある
mkrepo r9
mkdir -p "$tmp/r9/.flutter-sdk/flutter/bin/cache"
cp "$tmp/sdk8/bin/flutter" "$tmp/r9/.flutter-sdk/flutter/bin/flutter"
sed 's/SDK=sdk8/SDK=dotflutter/' "$tmp/sdk8/bin/flutter" >"$tmp/r9/.flutter-sdk/flutter/bin/flutter"
chmod 755 "$tmp/r9/.flutter-sdk/flutter/bin/flutter"
echo "$VER" >"$tmp/r9/.flutter-sdk/VERSION"
run_prepare r9 "$tmp/bin" "file://$tmp/none.json"
ok=1
if [ "$rc" -eq 0 ] && grep -Fxq "SDK=dotflutter ARGS=pub get" "$tmp/fake.log"; then ok=0; fi
record "TC-105 .flutter-sdk/ に同じ版があれば一覧がなくても使う" "$ok" "使えない"

# 10 SHA-256 が違う
mkrepo r10
mkdist "$VER" "$VER" 755 badsha
run_prepare r10 "$tmp/bin"
failed_one_line
if [ "$ok" -eq 0 ]; then
    ok=1
    if [ ! -e "$tmp/r10/.flutter-sdk/flutter" ] && [ -z "$(find "$tmp/r10/.flutter-sdk" -name '.tmp.*' 2>/dev/null)" ]; then ok=0; fi
fi
record "TC-105 SHA-256 が違えば 1 行で 1 で終わり何も残さない" "$ok" "終了コード・標準エラーの行数・残り物が違う"

# 11 一覧がない
mkrepo r11
run_prepare r11 "$tmp/bin" "file://$tmp/none.json"
failed_one_line
record "TC-105 一覧が取れなければ 1 行で 1 で終わる" "$ok" "終了コードか標準エラーの行数が違う"

# 12 一覧に版がない
mkrepo r12
mkdist "$VER" 9.0.0 755 good
run_prepare r12 "$tmp/bin"
failed_one_line
record "TC-105 一覧に版がなければ 1 行で 1 で終わる" "$ok" "終了コードか標準エラーの行数が違う"

# 13 アーカイブがない
mkrepo r13
mkdist "$VER" "$VER" 755 noarchive
run_prepare r13 "$tmp/bin"
failed_one_line
record "TC-105 アーカイブが取れなければ 1 行で 1 で終わる" "$ok" "終了コードか標準エラーの行数が違う"

# 14 入れた SDK の版が違う
mkrepo r14
mkdist 9.98.0 "$VER" 755 good
run_prepare r14 "$tmp/bin"
failed_one_line
record "TC-105 入れた SDK の版が違えば 1 行で 1 で終わる" "$ok" "終了コードか標準エラーの行数が違う"

# 15 .flutter-sdk/ の flutter に実行ビットがない
mkrepo r15
mkdir -p "$tmp/r15/.flutter-sdk/flutter/bin/cache"
cp "$tmp/sdk8/bin/flutter" "$tmp/r15/.flutter-sdk/flutter/bin/flutter"
chmod 644 "$tmp/r15/.flutter-sdk/flutter/bin/flutter"
echo "$VER" >"$tmp/r15/.flutter-sdk/VERSION"
run_prepare r15 "$tmp/bin"
failed_one_line
record "TC-105 .flutter-sdk/ の flutter に実行ビットがなければ 1 行で 1 で終わる" "$ok" "終了コードか標準エラーの行数が違う"

# 16 .flutter-version がない
mkrepo r16 no
run_prepare r16 "$tmp/bin"
ok=1
if [ "$rc" -eq 0 ] && [ ! -e "$tmp/r16/.flutter-sdk" ] && grep -Fq "Flutter SDK がない" "$tmp/err"; then ok=0; fi
record "TC-105 .flutter-version がなければ .flutter-sdk を作らず今のまま動く" "$ok" ".flutter-sdk を作ったか文が違う"

# 17 flutter --version が標準エラーに出して失敗する → 理由の 1 行に 1 行目が入る
mkrepo r17
mkdir -p "$tmp/r17/.flutter-sdk/flutter/bin/cache"
printf '%s\n' '#!/bin/sh' 'echo "fake: cannot write config" >&2' 'exit 1' >"$tmp/r17/.flutter-sdk/flutter/bin/flutter"
chmod 755 "$tmp/r17/.flutter-sdk/flutter/bin/flutter"
echo "$VER" >"$tmp/r17/.flutter-sdk/VERSION"
run_prepare r17 "$tmp/bin"
failed_one_line
if [ "$ok" -eq 0 ]; then
    ok=1
    if grep -Fq "fake: cannot write config" "$tmp/err"; then ok=0; fi
fi
record "TC-105 flutter --version の標準エラーの 1 行目が失敗の理由に入る" "$ok" "理由に標準エラーが入らない"

# 18 check.sh の PATH の決め方（use_flutter_sdk.sh）。版が合うときだけ .flutter-sdk の bin が先頭に来る
cp scripts/use_flutter_sdk.sh "$tmp/use.sh"
path_head() { # $1 = 偽のレポジトリ。PATH の先頭を出す
    (cd "$tmp/$1" && PATH="$tmp/bin" /bin/sh -c '. "$1"; printf "%s\n" "$PATH"' sh "$tmp/use.sh" | cut -d: -f1)
}
mkrepo r18a
mkdir -p "$tmp/r18a/.flutter-sdk/flutter/bin"
cp "$tmp/sdk8/bin/flutter" "$tmp/r18a/.flutter-sdk/flutter/bin/flutter"
echo "$VER" >"$tmp/r18a/.flutter-sdk/VERSION"
ok=1
head_match=$(path_head r18a)
if [ "$head_match" = "$(cd "$tmp/r18a" && pwd)/.flutter-sdk/flutter/bin" ]; then ok=0; fi
record "TC-105 版が合う .flutter-sdk の bin が PATH の先頭に来る" "$ok" "先頭に来ない"
mkrepo r18b
mkdir -p "$tmp/r18b/.flutter-sdk/flutter/bin"
cp "$tmp/sdk8/bin/flutter" "$tmp/r18b/.flutter-sdk/flutter/bin/flutter"
echo "9.0.0" >"$tmp/r18b/.flutter-sdk/VERSION"
ok=1
head_other=$(path_head r18b)
if [ "$head_other" = "$tmp/bin" ]; then ok=0; fi
record "TC-105 版が違う .flutter-sdk は PATH に置かない" "$ok" "版が違うのに先頭に来た"

mkdir -p test-results
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<testsuite name=\"prepare-flutter-sdk\" tests=\"$total\" failures=\"$fails\">"
    printf '%s' "$results"
    echo '</testsuite>'
} >test-results/prepare-flutter-sdk.xml

if [ "$fails" -ne 0 ]; then
    echo "test_prepare_flutter_sdk: $fails 件失敗" >&2
    exit 1
fi
echo "test_prepare_flutter_sdk: ok"
