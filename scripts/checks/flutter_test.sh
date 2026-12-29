#!/bin/sh
# `flutter test --no-pub` を check.sh から動かす（YOH-080・G-025 の (c)・environment.md の守り）。
# - Flutter SDK がなければ黙って飛ばさず失敗する。版が app/.flutter-version と違っても、依存（pub get）が
#   済んでいなくても失敗する（先に sh scripts/prepare.sh）
# - HOME と設定の置き場は prepare.sh と同じ .flutter-home/（ADR 0016）。ネットワークなし（localhost だけ）
# - 結果は test-results/flutter-test.xml（JUnit XML。scripts/flutter_junit.py。TC の名前がない・skip・0 件は失敗）
# 内部: sh flutter_test.sh --probe-sdk は SDK の確認だけをして終わる（自己テスト用）
set -eu
cd "$(dirname "$0")/../.."
self="$(pwd)/scripts/checks/flutter_test.sh"

HOME="$(pwd)/.flutter-home"
XDG_CONFIG_HOME="$(pwd)/.flutter-home/.config"
FLUTTER_SUPPRESS_ANALYTICS=true
export HOME XDG_CONFIG_HOME FLUTTER_SUPPRESS_ANALYTICS

die() {
    echo "flutter_test: $1" >&2
    exit 1
}

# SDK があり、版が app/.flutter-version と同じなら 0。違えば理由を出して 1
probe_sdk() {
    command -v flutter >/dev/null 2>&1 || die "flutter が PATH にない（Flutter SDK を黙って飛ばさない。先に sh scripts/prepare.sh）"
    IFS= read -r want <app/.flutter-version || true
    mkdir -p "$XDG_CONFIG_HOME"
    got=$(flutter --version 2>&1 </dev/null | sed -n 's/^Flutter \([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1) || got=""
    [ -n "$got" ] || die "flutter --version から版を読み取れない"
    [ "$got" = "$want" ] || die "flutter の版が違う（${got}。要るのは ${want}）"
}

if [ "${1:-}" = "--probe-sdk" ]; then
    probe_sdk
    exit 0
fi

# 自己テスト: SDK がない PATH と、版が違う偽の SDK では、確認が失敗する
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if PATH="/usr/bin:/bin" /bin/sh "$self" --probe-sdk >/dev/null 2>&1; then
    die "自己テスト: SDK がないのに確認が通った"
fi
mkdir -p "$tmp/fake"
printf '#!/bin/sh\necho "Flutter 0.0.1 • channel stable"\n' >"$tmp/fake/flutter"
chmod 755 "$tmp/fake/flutter"
if PATH="$tmp/fake:/usr/bin:/bin" /bin/sh "$self" --probe-sdk >/dev/null 2>&1; then
    die "自己テスト: 版が違う SDK なのに確認が通った"
fi

[ -f app/pubspec.yaml ] || die "app/pubspec.yaml がない"
probe_sdk
[ -f app/.dart_tool/package_config.json ] || die "依存が入っていない（app/.dart_tool/package_config.json がない）。先に sh scripts/prepare.sh"
command -v python3 >/dev/null 2>&1 || die "python3 がない（JUnit XML への変換に要る）"

mkdir -p test-results
rc=0
(cd app && flutter test --no-pub --reporter json) >"$tmp/out.json" 2>"$tmp/err.txt" || rc=$?
python3 -B scripts/flutter_junit.py "$tmp/out.json" test-results/flutter-test.xml || {
    tail -n 30 "$tmp/err.txt" >&2 || true
    die "flutter test が通らない（test-results/flutter-test.xml）"
}
[ "$rc" -eq 0 ] || { tail -n 30 "$tmp/err.txt" >&2 || true; die "flutter test の終了コードが $rc"; }
echo "flutter_test: ok"
