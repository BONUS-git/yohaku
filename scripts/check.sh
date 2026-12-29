#!/bin/sh
# このレポジトリの確認の入り口（SEC-056）。秘書の変更のジョブは、これが通らないとマージに進めない。
# ネットワークなしで動くこと。コードとテストが増えたら、ここから動かす。
set -eu
cd "$(dirname "$0")/.."

# prepare.sh と同じ置き場（YOH-075）。flutter test --no-pub は scripts/checks/flutter_test.sh が動かす（YOH-080）。
PUB_CACHE="$(pwd)/.pub-cache"
export PUB_CACHE
# prepare.sh が .flutter-sdk/ に用意した Flutter SDK は、版が .flutter-version と同じときだけ使う（YOH-106）
. scripts/use_flutter_sdk.sh

test -s .ai/brief.md
test -s LICENSE
for f in .ai/*.md .ai/adr/*.md .ai/reviews/*.md .ai/tickets/*.md; do
    [ -e "$f" ] || continue
    test -s "$f" || { echo "空の文書: $f" >&2; exit 1; }
done
# チケットの 1 行目は題、2 行目は状態
for f in .ai/tickets/*.md; do
    [ -e "$f" ] || continue
    head -n 1 "$f" | grep -q '^# [A-Z][A-Z]*-[0-9][0-9][0-9] ' || { echo "チケットの 1 行目が題でない: $f" >&2; exit 1; }
    sed -n 2p "$f" | grep -Eq '^状態: (open|done)$' || { echo "チケットの 2 行目が状態でない: $f" >&2; exit 1; }
done
sh scripts/test_check_requirements.sh
sh scripts/check_requirements.sh
sh scripts/test_check_roadmap.sh
sh scripts/check_roadmap.sh
sh scripts/test_check_brief_map.sh
sh scripts/check_brief_map.sh
sh scripts/test_check_design_docs.sh
sh scripts/check_design_docs.sh
sh scripts/test_check_features.sh
sh scripts/check_features.sh
sh scripts/test_check_security.sh
sh scripts/check_security.sh
sh scripts/test_check_environment.sh
sh scripts/check_environment.sh
sh scripts/test_check_readiness.sh
sh scripts/check_readiness.sh
sh scripts/test_check_ticket_deps.sh
sh scripts/check_ticket_deps.sh
sh scripts/test_prepare_pub_cache.sh
sh scripts/test_prepare_flutter_sdk.sh
command -v python3 >/dev/null 2>&1 || { echo "python3 がない（OCR の計測のテストに要る）" >&2; exit 1; }
python3 -B app/tool/ocr_samples/run_tests.py
# scripts/checks/ の確かめをすべて動かす（1 ファイル 1 確かめ。CLAUDE.md）
for f in scripts/checks/*; do
    [ -f "$f" ] || continue
    case "$f" in *.py) python3 -B "$f" ;; *.sh) sh "$f" ;; esac
done
echo "check: ok"
