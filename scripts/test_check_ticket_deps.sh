#!/bin/sh
# check_ticket_deps.sh のテスト（YOH-101）。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
# 結果は test-results/ticket-deps.xml（JUnit XML）に出す。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b/tickets"
cat > "$b/tickets/PRO-001-example.md" <<'EOF'
# PRO-001 例（テスト用）
状態: done
M: M1

## 依存

- 前に要るもの: なし
EOF
cat > "$b/tickets/YOH-001-example.md" <<'EOF'
# YOH-001 例（テスト用）
状態: open
M: M1

## 依存

- 前に要るもの: YOH-002・PRO-001 が done
- 設計文書: `api.md`

## 範囲

- 範囲の説明。
EOF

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
        echo "test_check_ticket_deps: 失敗: $1" >&2
    fi
}

t=tickets/YOH-001-example.md
expect() { # expect <pass|fail> <説明> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$3" "$b/$t" > "$tmp/case/$t"
    if sh scripts/check_ticket_deps.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then rc=0; else rc=1; cat "$tmp/err" >&2; fi
    record "$2" "$rc" "期待と結果が違う（期待 $1）"
}

expect pass "正しい一式"                                     's/^$//'
expect pass "ほかの行に FR・TC・G・NFR の番号がある"         's/^- 設計文書.*/- 設計文書: FR-001・TC-002・G-003・NFR-004/'
expect pass "done のチケットは見ない"                        '2s/open/done/;s/^- 設計文書.*/- YOH-002 が先/'
expect pass "依存の節より後の節にある"                       's/^- 範囲の説明。$/- YOH-002 を使う/'
expect pass "依存の節がない"                                 's/^## 依存$/## 目的/;s/^- 設計文書.*/- YOH-002 が先/'
expect fail "前に要るもの以外の箇条にある"                   's/^- 設計文書.*/- 向き: YOH-002 が先/'
expect fail "前に要るものの字下げした続きの行にある"         '/^- 前に要るもの:/a\
  YOH-003 の続き'
expect fail "見出し ### の下の行にある"                      '/^- 設計文書/a\
### 小見出し\
- YOH-002 が先'
expect fail "PRO の番号がある"                               's/^- 設計文書.*/- PRO-001 が先/'

rm -rf "$tmp/case"; mkdir "$tmp/case"
if sh scripts/check_ticket_deps.sh "$tmp/case" 2> /dev/null; then rc=1; else rc=0; fi
record "tickets/ がない" "$rc" "チケットのディレクトリがないのに通った"

mkdir -p test-results
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<testsuite name=\"ticket-deps\" tests=\"$total\" failures=\"$fails\">"
    printf '%s' "$results"
    echo '</testsuite>'
} > test-results/ticket-deps.xml

[ "$fails" = 0 ] || exit 1
echo "test_check_ticket_deps: ok"
