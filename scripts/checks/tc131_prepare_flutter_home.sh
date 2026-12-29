#!/bin/sh
# TC-131（YOH-080・G-025 の (a)・ADR 0016。部品の確かめ。FR は確かめない）:
# prepare.sh が Flutter・Dart の設定と利用の統計の置き場（HOME・XDG_CONFIG_HOME）をレポジトリの中の .flutter-home/ に向け、
# 統計の送信を止め、pub get のあとに flutter precache を動かすことを、偽の flutter で確かめる。
# 崩した prepare.sh（置き場を向ける行がない）では確かめが失敗することも確かめる。ネットワークなし。
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

tmp=$(mktemp -d)
cleanup() {
    chmod 755 "$tmp/home" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

mkdir -p "$tmp/home" "$tmp/bin" "$tmp/sdk"
chmod 555 "$tmp/home"
ln -s "$(command -v dirname)" "$tmp/bin/dirname"
ln -s "$(command -v mkdir)" "$tmp/bin/mkdir"
cat >"$tmp/sdk/flutter" <<'EOF'
#!/bin/sh
printf 'HOME=%s\nXDG=%s\nANALYTICS=%s\nARGS=%s\n' "$HOME" "$XDG_CONFIG_HOME" "$FLUTTER_SUPPRESS_ANALYTICS" "$*" >>"$FAKE_LOG"
exit 0
EOF
chmod 755 "$tmp/sdk/flutter"

# 偽のレポジトリに prepare.sh（$2 のファイル）を写して動かし、置き場の確かめが通れば 0
run_case() {
    name=$1
    src=$2
    mkdir -p "$tmp/$name/scripts" "$tmp/$name/app"
    cp "$src" "$tmp/$name/scripts/prepare.sh"
    echo "name: fake" >"$tmp/$name/app/pubspec.yaml"
    : >"$tmp/$name.log"
    rc=0
    (cd "$tmp/$name" && HOME="$tmp/home" PATH="$tmp/bin:$tmp/sdk" FAKE_LOG="$tmp/$name.log" /bin/sh scripts/prepare.sh >/dev/null 2>&1) || rc=$?
    want=$(cd "$tmp/$name" && pwd)
    [ "$rc" -eq 0 ] || return 1
    grep -Fxq "HOME=$want/.flutter-home" "$tmp/$name.log" || return 1
    grep -Fxq "XDG=$want/.flutter-home/.config" "$tmp/$name.log" || return 1
    grep -Fxq "ANALYTICS=true" "$tmp/$name.log" || return 1
    [ -d "$want/.flutter-home" ] || return 1
    ! grep -Fq "$tmp/home" "$tmp/$name.log" || return 1
    # pub get のあとに precache
    pg=$(grep -Fxn 'ARGS=pub get' "$tmp/$name.log" | head -n 1 | cut -d: -f1)
    pc=$(grep -Fxn 'ARGS=precache --universal' "$tmp/$name.log" | head -n 1 | cut -d: -f1)
    [ -n "$pg" ] && [ -n "$pc" ] && [ "$pg" -lt "$pc" ] || return 1
    return 0
}

fails=0
if run_case good scripts/prepare.sh; then :; else
    echo "tc131: 本物の prepare.sh が置き場を .flutter-home/ に向けない" >&2
    fails=1
fi
# 崩した偽物: 置き場を向ける行（HOME・XDG_CONFIG_HOME・統計）を消した prepare.sh
grep -Ev '^    (HOME|XDG_CONFIG_HOME|FLUTTER_SUPPRESS_ANALYTICS)=|^    export HOME XDG_CONFIG_HOME' scripts/prepare.sh >"$tmp/broken.sh" || true
if run_case broken "$tmp/broken.sh"; then
    echo "tc131: 置き場を向ける行のない prepare.sh が通った（自己テストの失敗）" >&2
    fails=1
fi
# 崩した偽物: precache を消した prepare.sh
grep -Fv 'flutter precache' scripts/prepare.sh >"$tmp/broken2.sh" || true
if run_case broken2 "$tmp/broken2.sh"; then
    echo "tc131: precache のない prepare.sh が通った（自己テストの失敗）" >&2
    fails=1
fi
# .gitignore
grep -Fxq '.flutter-home/' .gitignore || { echo "tc131: .gitignore に .flutter-home/ がない" >&2; fails=1; }

# 結果は test-results/tc131.xml（JUnit XML）
mkdir -p test-results
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<testsuite name=\"tc131\" tests=\"1\" failures=\"$fails\">"
    if [ "$fails" -eq 0 ]; then
        echo '  <testcase classname="tc131" name="TC-131 prepare.sh の設定と統計の置き場"/>'
    else
        echo '  <testcase classname="tc131" name="TC-131 prepare.sh の設定と統計の置き場"><failure message="tc131 failed"/></testcase>'
    fi
    echo '</testsuite>'
} >test-results/tc131.xml
[ "$fails" -eq 0 ] || exit 1
echo "TC-131: ok"
