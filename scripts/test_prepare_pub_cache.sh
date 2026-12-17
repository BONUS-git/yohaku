#!/bin/sh
# TC-093（YOH-075）: prepare.sh と check.sh が PUB_CACHE をレポジトリの中の .pub-cache/ に向けることの点検。
# ネットワークなし。ホームに書けない環境と、偽の Flutter SDK／SDK なしの PATH で prepare.sh を動かす。
# 結果は test-results/prepare-pub-cache.xml（JUnit XML）に出す。
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

tmp=$(mktemp -d)
cleanup() {
    chmod 755 "$tmp/home" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

# 書き込めないホーム。台本が PUB_CACHE を上書きしないと、ここに書こうとして失敗する
mkdir -p "$tmp/home"
chmod 555 "$tmp/home"

# 最小の PATH（dirname と mkdir だけ）。ホストに flutter があっても SDK なしの場合を作れる
mkdir -p "$tmp/bin" "$tmp/sdk_flutter" "$tmp/sdk_dart"
ln -s "$(command -v dirname)" "$tmp/bin/dirname"
ln -s "$(command -v mkdir)" "$tmp/bin/mkdir"

# 偽の SDK: PUB_CACHE・pwd・引数をログに書いて 0 で終わる
for pair in "sdk_flutter flutter" "sdk_dart dart"; do
    set -- $pair
    cat >"$tmp/$1/$2" <<'EOF'
#!/bin/sh
printf 'PUB_CACHE=%s\nPWD=%s\nARGS=%s\n' "$PUB_CACHE" "$(pwd)" "$*" >>"$FAKE_LOG"
exit 0
EOF
    chmod 755 "$tmp/$1/$2"
done

# 偽のレポジトリ: 本物の prepare.sh を写す。$1 = 名前、$2 = pubspec を置くなら yes
mkrepo() {
    mkdir -p "$tmp/$1/scripts"
    cp scripts/prepare.sh "$tmp/$1/scripts/prepare.sh"
    if [ "${2:-}" = yes ]; then
        mkdir -p "$tmp/$1/app"
        echo "name: fake" >"$tmp/$1/app/pubspec.yaml"
    fi
}

# prepare.sh を動かす。$1 = 偽のレポジトリ、$2 = PATH。rc と out を設定する
run_prepare() {
    : >"$tmp/fake.log"
    rc=0
    out=$(cd "$tmp/$1" && HOME="$tmp/home" PUB_CACHE="$tmp/home/.pub-cache" PATH="$2" FAKE_LOG="$tmp/fake.log" /bin/sh scripts/prepare.sh 2>&1) || rc=$?
}

results=""
fails=0
total=0
record() {
    # $1 = 名前、$2 = 0 なら成功、$3 = 失敗のメッセージ（< と & を含まない決まった文）
    total=$((total + 1))
    if [ "$2" -eq 0 ]; then
        results="$results  <testcase name=\"$1\"/>
"
    else
        fails=$((fails + 1))
        results="$results  <testcase name=\"$1\"><failure message=\"$3\"/></testcase>
"
        echo "test_prepare_pub_cache: 失敗: $1" >&2
    fi
}

# 1 prepare.sh が case の前で PUB_CACHE を向ける
ok=1
line_set=$(grep -Fxn 'PUB_CACHE="$(pwd)/.pub-cache"' scripts/prepare.sh | head -n 1 | cut -d: -f1 || true)
line_export=$(grep -Fxn 'export PUB_CACHE' scripts/prepare.sh | head -n 1 | cut -d: -f1 || true)
line_case=$(grep -Fn 'case "$target"' scripts/prepare.sh | head -n 1 | cut -d: -f1 || true)
if [ -n "$line_set" ] && [ -n "$line_export" ] && [ -n "$line_case" ] &&
    [ "$line_set" -lt "$line_case" ] && [ "$line_export" -lt "$line_case" ]; then
    ok=0
fi
record "TC-093 prepare.sh が case の前で PUB_CACHE を .pub-cache に向ける" "$ok" "prepare.sh の PUB_CACHE の行が case より前にない"

# 2 check.sh が同じ置き場を使う
ok=1
if grep -Fxq 'PUB_CACHE="$(pwd)/.pub-cache"' scripts/check.sh && grep -Fxq 'export PUB_CACHE' scripts/check.sh; then
    ok=0
fi
record "TC-093 check.sh が同じ置き場を PUB_CACHE に使う" "$ok" "check.sh に PUB_CACHE の 2 行がない"

# 3 .gitignore
ok=1
if grep -Fxq '.pub-cache/' .gitignore; then ok=0; fi
record "TC-093 .gitignore に .pub-cache/ がある" "$ok" ".gitignore に .pub-cache/ の行がない"

# 4 ホームの下を指さない
ok=0
if grep -qE '\$HOME|~/' scripts/prepare.sh scripts/check.sh; then ok=1; fi
record "TC-093 prepare.sh と check.sh がホームの下を指さない" "$ok" "ホームの下を指す書き方がある"

# 5 pubspec がないとき .pub-cache を作り 0 で終わる
mkrepo r5 no
run_prepare r5 "$tmp/bin"
ok=1
if [ "$rc" -eq 0 ] && [ -d "$tmp/r5/.pub-cache" ]; then ok=0; fi
record "TC-093 pubspec がないとき .pub-cache を作り 0 で終わる" "$ok" "終了コードが 0 でないか .pub-cache がない"

# 6 flutter pub get がワークツリーの中の PUB_CACHE で動く
mkrepo r6 yes
run_prepare r6 "$tmp/bin:$tmp/sdk_flutter"
want=$(cd "$tmp/r6" && pwd)
ok=1
if [ "$rc" -eq 0 ] &&
    grep -Fxq "PUB_CACHE=$want/.pub-cache" "$tmp/fake.log" &&
    ! grep -Fq "PUB_CACHE=$tmp/home" "$tmp/fake.log" &&
    grep -Fxq "PWD=$want/app" "$tmp/fake.log" &&
    grep -Fxq "ARGS=pub get" "$tmp/fake.log"; then
    ok=0
fi
record "TC-093 flutter pub get がワークツリーの中の PUB_CACHE で動く" "$ok" "flutter の PUB_CACHE・作業のディレクトリ・引数が違う"

# 7 flutter がなく dart だけあっても dart pub get は動かさず、分かる文を出して 0 で終わる
mkrepo r7 yes
run_prepare r7 "$tmp/bin:$tmp/sdk_dart"
ok=1
case "$out" in
*"Flutter SDK がない"*) [ "$rc" -eq 0 ] && [ ! -s "$tmp/fake.log" ] && ok=0 ;;
esac
record "TC-093 flutter がなく dart だけあれば dart pub get は動かさず 0 で終わる" "$ok" "dart が呼ばれたか文が出ないか終了コードが 0 でない"

# 8 SDK がないとき分かる文を出し 0 で終わる
mkrepo r8 yes
run_prepare r8 "$tmp/bin"
ok=1
case "$out" in
*"Flutter SDK がない"*) [ "$rc" -eq 0 ] && ok=0 ;;
esac
record "TC-093 Flutter SDK がないとき分かる文を出し 0 で終わる" "$ok" "文が出ないか終了コードが 0 でない"

mkdir -p test-results
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<testsuite name=\"prepare-pub-cache\" tests=\"$total\" failures=\"$fails\">"
    printf '%s' "$results"
    echo '</testsuite>'
} >test-results/prepare-pub-cache.xml

if [ "$fails" -ne 0 ]; then
    echo "test_prepare_pub_cache: $fails 件失敗" >&2
    exit 1
fi
echo "test_prepare_pub_cache: ok"
