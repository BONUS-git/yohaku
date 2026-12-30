#!/bin/sh
# TC-126（YOH-175・ADR 0015。部品の確かめ。FR は確かめない）:
# scripts/e2e-build.sh を、偽の adb・flutter・maestro で確かめる。流れごとに uninstall → install → 偽のカレンダー →
# 偽の予定 → maestro の順で動くこと、仮想端末（emulator-*）にだけ入れ（実機には入れない）、SDK と HOME に書かないこと、
# 機械の Flutter を呼ばないこと、使い方・前の確かめの失敗が 0 でない値で終わること。
# 崩した偽物（uninstall の行がない・emulator- の絞り込みがない）では確かめが失敗することも確かめる。
# ネットワークなし。test-results/ は読み書きしない。
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
src=scripts/e2e-build.sh

tmp=$(mktemp -d)
cleanup() {
    chmod -R u+w "$tmp" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

mkdir -p "$tmp/bin" "$tmp/sdk/platform-tools" "$tmp/jdk/bin" "$tmp/home"

# 偽の adb: 呼び出しを FAKE_LOG に 1 行ずつ書く。devices は仮想端末と、実機に見立てた FAKE0SERIAL
cat >"$tmp/sdk/platform-tools/adb" <<'EOF'
#!/bin/sh
echo "adb $*" >>"$FAKE_LOG"
if [ "$1" = devices ]; then
    echo "List of devices attached"
    [ "$FAKE_DEVICES" = real ] || printf 'emulator-5554\tdevice\n'
    printf 'FAKE0SERIAL\tdevice\n'
    exit 0
fi
shift 2
[ "$1" = shell ] || exit 0
shift
case "$1" in
getprop)
    case "$2" in
    ro.kernel.qemu) echo 1 ;;
    ro.build.version.sdk) echo 36 ;;
    ro.product.cpu.abi) echo arm64-v8a ;;
    persist.sys.timezone) echo Asia/Tokyo ;;
    esac
    ;;
id) echo 0 ;;
date) echo 2026-12-30 ;;
"content query"*) echo "Row: 0 _id=7" ;;
esac
exit 0
EOF
printf '#!/bin/sh\nexit 0\n' >"$tmp/jdk/bin/java"
cat >"$tmp/bin/maestro" <<'EOF'
#!/bin/sh
echo "maestro $*" >>"$FAKE_LOG"
exit 0
EOF
# 機械に入っている Flutter に見立てた偽物。呼ばれたら印を書く
cat >"$tmp/bin/flutter" <<'EOF'
#!/bin/sh
echo "MACHINE-FLUTTER" >>"$FAKE_LOG"
exit 0
EOF
chmod 755 "$tmp/sdk/platform-tools/adb" "$tmp/jdk/bin/java" "$tmp/bin/maestro" "$tmp/bin/flutter"
chmod -R a-w "$tmp/sdk"
chmod 555 "$tmp/home"
before=$(find "$tmp/sdk" "$tmp/home" | sort)

# 偽のレポジトリ。$1 = 名前、$2 = e2e-build.sh の写し元
mkrepo() {
    d="$tmp/$1"
    mkdir -p "$d/scripts" "$d/app/android/app" "$d/e2e" "$d/.flutter-sdk/flutter/bin"
    cp "$2" "$d/scripts/e2e-build.sh"
    echo 9.9.9 >"$d/app/.flutter-version"
    echo 9.9.9 >"$d/.flutter-sdk/VERSION"
    echo '        applicationId = "com.example.fake"' >"$d/app/android/app/build.gradle.kts"
    for n in 901 902 903; do echo "appId: com.example.fake" >"$d/e2e/TC-$n-fake.yaml"; done
    cat >"$d/.flutter-sdk/flutter/bin/flutter" <<'EOF'
#!/bin/sh
echo "flutter-home=$HOME" >>"$FAKE_LOG"
echo "flutter-args=$*" >>"$FAKE_LOG"
if [ "$1" = build ]; then
    mkdir -p build/app/outputs/flutter-apk
    python3 -I -c 'import zipfile; z = zipfile.ZipFile("build/app/outputs/flutter-apk/app-debug.apk", "w"); z.writestr("lib/arm64-v8a/libflutter.so", "x"); z.close()'
fi
exit 0
EOF
    chmod 755 "$d/.flutter-sdk/flutter/bin/flutter"
}

# 動かす。$1 = 名前、$2 = 環境（空白区切りの NAME=値）、残りは台本の引数。標準エラーは $tmp/$1.err、記録は $tmp/$1.log
runit() {
    r_name=$1
    r_env=$2
    shift 2
    : >"$tmp/$r_name.log"
    r_rc=0
    # shellcheck disable=SC2086
    (cd "$tmp/$r_name" && env -i PATH="$tmp/bin:/usr/bin:/bin" HOME="$tmp/home" FAKE_LOG="$tmp/$r_name.log" $r_env \
        /bin/sh scripts/e2e-build.sh "$@" >"$tmp/$r_name.out" 2>"$tmp/$r_name.err") || r_rc=$?
    return 0
}
okenv="ANDROID_HOME=$tmp/sdk JAVA_HOME=$tmp/jdk FAKE_DEVICES=both"

count() { grep -c "$1" "$2" || true; }

# 確かめ 1・6: 普通の場合（流れの数は $2）
check_ok() {
    n=$1
    want=$2
    shift 2
    runit "$n" "$okenv" "$@"
    log="$tmp/$n.log"
    [ "$r_rc" -eq 0 ] || return 1
    [ -f "$tmp/$n/build/e2e/app.apk" ] || return 1
    [ "$(count ' uninstall ' "$log")" -eq "$want" ] || return 1
    [ "$(count ' install ' "$log")" -eq "$want" ] || return 1
    [ "$(count '^maestro .* test ' "$log")" -eq "$want" ] || return 1
    seq=$(awk '/ uninstall /{print "U"} / install /{print "I"} /calendars\?/ && / insert /{print "C"} /events\?/ && / insert /{print "E"} /^maestro /{print "M"}' "$log" | tr -d '\n')
    exp=""
    i=0
    while [ "$i" -lt "$want" ]; do
        exp="${exp}UICEM"
        i=$((i + 1))
    done
    [ "$seq" = "$exp" ] || return 1
    ! grep -q FAKE0SERIAL "$log" || return 1
    [ "$(grep '^adb ' "$log" | grep -v '^adb devices$' | grep -vc '^adb -s emulator-5554 ' || true)" -eq 0 ] || return 1
    grep -Fxq "flutter-args=build apk --debug --target-platform android-arm64" "$log" || return 1
    grep -Fxq "flutter-home=$(cd "$tmp/$n" && pwd -P)/.flutter-home" "$log" || return 1
    ! grep -q MACHINE-FLUTTER "$log" || return 1
    [ "$(find "$tmp/sdk" "$tmp/home" | sort)" = "$before" ] || return 1
    return 0
}

# 確かめ 5: 実機だけ・ANDROID_SERIAL が実機のときは、0 でない値で終わり、入れも消しもしない
check_reject_real() {
    n=$1
    runit "$n" "ANDROID_HOME=$tmp/sdk JAVA_HOME=$tmp/jdk FAKE_DEVICES=real" android
    [ "$r_rc" -ne 0 ] || return 1
    ! grep -Eq ' (install|uninstall) ' "$tmp/$n.log" || return 1
    runit "$n" "$okenv ANDROID_SERIAL=FAKE0SERIAL" android
    [ "$r_rc" -ne 0 ] || return 1
    ! grep -Eq ' (install|uninstall) ' "$tmp/$n.log" || return 1
    return 0
}

fails=0
bad() {
    echo "TC-126: $1" >&2
    fails=1
}

mkrepo good "$src"
check_ok good 3 android || bad "本物の台本が流れごとの入れ直しの順・仮想端末だけ・置き場の決まりを満たさない"

# 確かめ 6: 流れを 1 つ指定したときは uninstall が 1 回
mkrepo one "$src"
check_ok one 1 android e2e/TC-902-fake.yaml || bad "流れを 1 つ指定したときに uninstall が 1 回でない"

# 確かめ 2: 使い方
for args in "" "ios" "android e2e/bad.yaml"; do
    runit good "$okenv" $args
    [ "$r_rc" -ne 0 ] && grep -q '使い方' "$tmp/good.err" || bad "引数（$args）で使い方を出して 0 でない値で終わらない"
    [ ! -s "$tmp/good.log" ] || bad "引数（$args）で adb か flutter が呼ばれた"
done

# 確かめ 3: .flutter-sdk/ がない
mkrepo nosdk "$src"
rm -rf "$tmp/nosdk/.flutter-sdk"
runit nosdk "$okenv" android
{ [ "$r_rc" -ne 0 ] && grep -q '\.flutter-sdk' "$tmp/nosdk.err" && grep -q 'prepare\.sh' "$tmp/nosdk.err" && ! grep -q MACHINE-FLUTTER "$tmp/nosdk.log"; } ||
    bad ".flutter-sdk/ がないときに、分かる文言で止まらない（機械の Flutter を呼んだ可能性もある）"

# 確かめ 4: ANDROID_HOME・JAVA_HOME がない
runit good "JAVA_HOME=$tmp/jdk FAKE_DEVICES=both" android
[ "$r_rc" -ne 0 ] || bad "ANDROID_HOME がなくても通った"
runit good "ANDROID_HOME=$tmp/sdk FAKE_DEVICES=both" android
[ "$r_rc" -ne 0 ] || bad "JAVA_HOME がなくても通った"

# 確かめ 5
mkrepo real "$src"
check_reject_real real || bad "実機を選んだ（実機には入れない）"

# 確かめ 7: 崩した偽物
grep -v 'adbs uninstall' "$src" >"$tmp/broken1.sh" || true
mkrepo b1 "$tmp/broken1.sh"
if check_ok b1 3 android; then
    bad "uninstall のない台本が通った（自己テストの失敗）"
fi
sed 's/ && \[ "\${name#emulator-}" != "\$name" \]//' "$src" >"$tmp/broken2.sh"
mkrepo b2 "$tmp/broken2.sh"
if check_reject_real b2; then
    bad "emulator- の絞り込みのない台本が通った（自己テストの失敗）"
fi

[ "$fails" -eq 0 ] || exit 1
echo "TC-126: ok"
