#!/bin/sh
# 仮想端末の流れ（e2e/ の Maestro。ADR 0015）の準備と実行の台本（YOH-175・TC-126）。ネットワークありで手元から動かす。
# check.sh は呼ばない。
#
#   sh scripts/e2e-build.sh android [e2e/TC-NNN-<題>.yaml ...]
#
# android: debug の署名の arm64 の APK を build/e2e/app.apk に作り（Flutter は scripts/prepare.sh が .flutter-sdk/ に
# 入れたものだけを使う。ADR 0010・0016）、仮想端末にだけ（実機には入れない）流れごとに入れ直し、偽のカレンダー
# 「テスト用 カレンダー」と今日の予定「テスト用 歓送会」を置き直して、流れを動かす。流れを指定しなければ e2e/TC-*.yaml のすべて。
#
# 環境変数: ANDROID_HOME（なければ ANDROID_SDK_ROOT）= Android の SDK（書き込めなくてよい。SDK の中に書かない）、
#           JAVA_HOME = JDK、ANDROID_SERIAL = 仮想端末の名前（emulator-* のみ。省略は仮想端末がちょうど 1 台のとき）。
# 端末は API 36・arm64 の Google APIs の像（adb root が要る。Play の像は使わない）。
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

usage() {
    echo "使い方: sh scripts/e2e-build.sh android [e2e/TC-NNN-<題>.yaml ...]" >&2
    exit 2
}
fail() {
    echo "e2e-build: $1" >&2
    exit 1
}

[ "${1:-}" = "android" ] || usage
shift

# 流れ
if [ "$#" -eq 0 ]; then
    set --
    for f in e2e/TC-*.yaml; do
        [ -f "$f" ] && set -- "$@" "$f"
    done
    [ "$#" -gt 0 ] || fail "流れ（e2e/TC-*.yaml）がない"
fi
for f in "$@"; do
    case "$f" in
    e2e/TC-[0-9][0-9][0-9]-*.yaml) ;;
    *) usage ;;
    esac
    [ -f "$f" ] || fail "流れのファイルがない: $f"
done

# --- 前の確かめ（何かを作る前に全部）---
# Flutter: .flutter-sdk/ のものだけ（PATH の flutter は探さない）
flutter="$root/.flutter-sdk/flutter/bin/flutter"
want=""
IFS= read -r want <app/.flutter-version || true
have=""
[ ! -f .flutter-sdk/VERSION ] || IFS= read -r have <.flutter-sdk/VERSION || true
if [ -z "$want" ] || [ "$have" != "$want" ] || [ ! -x "$flutter" ]; then
    fail "Flutter SDK が .flutter-sdk/ にない（先に sh scripts/prepare.sh。同じ版の flutter が PATH にあると prepare.sh は .flutter-sdk/ に入れないので、PATH から flutter を外して動かす）"
fi

sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
[ -n "$sdk" ] || fail "ANDROID_HOME（または ANDROID_SDK_ROOT）が渡されていない"
adb="$sdk/platform-tools/adb"
[ -x "$adb" ] || fail "adb がない: \$ANDROID_HOME/platform-tools/adb"

[ -n "${JAVA_HOME:-}" ] || fail "JAVA_HOME が渡されていない"
[ -x "$JAVA_HOME/bin/java" ] || fail "java がない: \$JAVA_HOME/bin/java"

command -v maestro >/dev/null 2>&1 || fail "maestro がない"
command -v python3 >/dev/null 2>&1 || fail "python3 がない"

appid=$(sed -n 's/^[[:space:]]*applicationId[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' app/android/app/build.gradle.kts | head -n 1)
[ -n "$appid" ] || fail "app/android/app/build.gradle.kts から applicationId を読めない"

# 仮想端末（emulator-* で状態が device のものだけ。実機には入れない）
cands=$("$adb" devices | while read -r name state _rest; do
    [ "$state" = "device" ] && [ "${name#emulator-}" != "$name" ] && echo "$name" || true
done) || cands=""
ncand=0
for c in $cands; do ncand=$((ncand + 1)); done
serial=""
if [ -n "${ANDROID_SERIAL:-}" ]; then
    for c in $cands; do
        [ "$c" != "$ANDROID_SERIAL" ] || serial=$c
    done
    [ -n "$serial" ] || fail "ANDROID_SERIAL が仮想端末（emulator-*）として見つからない（実機には入れない）"
elif [ "$ncand" -eq 1 ]; then
    serial=$cands
else
    fail "仮想端末がちょうど 1 台つながっていない（${ncand} 台。ANDROID_SERIAL で選ぶ）"
fi
adbs() { "$adb" -s "$serial" "$@"; }
prop() { adbs shell getprop "$1" | tr -d '\r'; }
[ "$(prop ro.kernel.qemu)" = "1" ] || fail "$serial は仮想端末でない"
[ "$(prop ro.build.version.sdk)" = "36" ] || fail "仮想端末は API 36 にする"
[ "$(prop ro.product.cpu.abi)" = "arm64-v8a" ] || fail "仮想端末は arm64 にする"

# --- APK を作る（HOME を変えるのはこのサブシェルの中だけ。ADR 0016）---
out="$root/build/e2e"
mkdir -p "$out/gradle-home" "$out/android-home" "$root/.flutter-home/.config" "$root/.pub-cache"
printf 'android.builder.sdkDownload=false\n' >"$out/gradle-home/gradle.properties"
(
    HOME="$root/.flutter-home"
    XDG_CONFIG_HOME="$root/.flutter-home/.config"
    FLUTTER_SUPPRESS_ANALYTICS=true
    PUB_CACHE="$root/.pub-cache"
    GRADLE_USER_HOME="$out/gradle-home"
    ANDROID_USER_HOME="$out/android-home"
    export HOME XDG_CONFIG_HOME FLUTTER_SUPPRESS_ANALYTICS PUB_CACHE GRADLE_USER_HOME ANDROID_USER_HOME
    "$flutter" config --jdk-dir "$JAVA_HOME" --android-sdk "$sdk" >/dev/null
    cd app
    "$flutter" build apk --debug --target-platform android-arm64
) || fail "APK を作れなかった"
built="app/build/app/outputs/flutter-apk/app-debug.apk"
[ -f "$built" ] || fail "APK ができていない: $built"
cp "$built" "$out/app.apk"
python3 -I -c '
import sys, zipfile
names = zipfile.ZipFile(sys.argv[1]).namelist()
abis = {n.split("/")[1] for n in names if n.startswith("lib/") and n.count("/") >= 2}
sys.exit(0 if "lib/arm64-v8a/libflutter.so" in names and abis == {"arm64-v8a"} else 1)
' "$out/app.apk" || fail "APK が arm64 だけでない（lib/arm64-v8a/libflutter.so がないか、ほかの ABI がある）"

# --- 偽のカレンダーの準備 ---
adbs root >/dev/null 2>&1 || true
adbs wait-for-device
[ "$(adbs shell id -u | tr -d '\r')" = "0" ] || fail "adb root が使えない（Google APIs の像を使う。Play の像は使わない）"
today=$(adbs shell date +%Y-%m-%d | tr -d '\r')
tz=$(prop persist.sys.timezone)
[ -n "$tz" ] || tz=UTC
times=$(python3 -I -c '
import sys
from datetime import datetime
from zoneinfo import ZoneInfo
d, tz = sys.argv[1:3]
z = ZoneInfo(tz)
y, m, day = map(int, d.split("-"))
f = lambda h: int(datetime(y, m, day, h, tzinfo=z).timestamp() * 1000)
print(f(12), f(13))
' "$today" "$tz") || fail "今日の予定の時刻を求められない（$today $tz）"
dtstart=${times% *}
dtend=${times#* }

cal_uri='content://com.android.calendar/calendars'
ev_uri='content://com.android.calendar/events'
sync='caller_is_syncadapter=true&account_name=yohaku-e2e&account_type=LOCAL'
seed_calendar() {
    adbs shell "content delete --uri '$cal_uri?$sync' --where \"account_name='yohaku-e2e'\"" >/dev/null 2>&1 || true
    adbs shell "content insert --uri '$cal_uri?$sync' --bind account_name:s:yohaku-e2e --bind account_type:s:LOCAL --bind name:s:e2e --bind 'calendar_displayName:s:テスト用 カレンダー' --bind calendar_color:i:-16776961 --bind calendar_access_level:i:700 --bind visible:i:1 --bind sync_events:i:1 --bind ownerAccount:s:yohaku-e2e" >/dev/null ||
        return 1
    cid=$(adbs shell "content query --uri '$cal_uri' --projection _id --where \"account_name='yohaku-e2e'\"" | tr -d '\r' | sed -n 's/.*_id=\([0-9][0-9]*\).*/\1/p' | head -n 1)
    [ -n "$cid" ] || return 1
    adbs shell "content insert --uri '$ev_uri?$sync' --bind calendar_id:i:$cid --bind 'title:s:テスト用 歓送会' --bind dtstart:l:$dtstart --bind dtend:l:$dtend --bind eventTimezone:s:$tz --bind allDay:i:0" >/dev/null
}

# --- 流れごとに: 入れ直し → 偽のカレンダー → 流れ ---
fails=0
for flow in "$@"; do
    echo "e2e-build: $flow"
    adbs uninstall "$appid" >/dev/null 2>&1 || true
    if adbs install "$out/app.apk" >/dev/null && seed_calendar &&
        MAESTRO_CLI_NO_ANALYTICS=1 maestro --device "$serial" test "$flow"; then
        :
    else
        echo "e2e-build: 失敗: $flow" >&2
        fails=$((fails + 1))
    fi
done
[ "$fails" -eq 0 ] || fail "${fails} 件の流れが失敗した"
echo "e2e-build: ok"
