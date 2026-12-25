#!/bin/sh
# check_roadmap.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

# 正しい最小の一式を $tmp/base に作る
b="$tmp/base"
mkdir -p "$b/diagrams"
cat > "$b/requirements.md" <<'EOF'
# 要求仕様書（テスト用）

## 機能要件

| ID | 要求 | 区分 | 根拠 |
|----|------|------|------|
| FR-001 | 例の要求 1 | [assumed] | 既定 |
| FR-002 | 例の要求 2 | [assumed] | 既定 |
| FR-003 | 例の要求 3 | [assumed] | 既定 |
| FR-004 | 例の要求 4 | [assumed] | 既定 |
EOF
cat > "$b/mvp.md" <<'EOF'
# MVP（テスト用）

## M1 に入れる FR

| ID | 理由 |
|---|---|
| FR-001 | 例 |
| FR-002 | 例 |
| FR-003 | 例 |

## M1 に入れない FR

| ID | 理由 |
|---|---|
| FR-004 | 例 |
EOF
cat > "$b/roadmap.md" <<'EOF'
# ロードマップ（テスト用）

## M ごとの FR

- M1: FR-001〜FR-002, FR-003
- M2: FR-004
- M3: なし

## M1 — 例

### 目的
例
### 依存
例
### 受け入れ条件
例

## M2 — 例

### 目的
例
### 依存
例
### 受け入れ条件
例

## M3 — 例

### 目的
例
### 依存
例
### 受け入れ条件
例
EOF
cat > "$b/gaps.md" <<'EOF'
# 持ち越し（テスト用）

| ID | 仕分け | 向かう M | 理由 | 出どころ |
|----|--------|----------|------|----------|
| G-001 | 今決める | M1 | 例 | 例 |
| G-002 | 後回し | M3 | 例 | 例 |
| G-003 | 決定 | M1 | 例 | 例 |
EOF
cat > "$b/diagrams/flow.md" <<'EOF'
# 図（テスト用）
EOF
cat > "$b/INDEX.md" <<'EOF'
# 地図（テスト用）

- `.ai/INDEX.md`
- `.ai/requirements.md`
- `.ai/mvp.md`
- `.ai/roadmap.md`
- `.ai/gaps.md`
- `.ai/diagrams/flow.md`
EOF

results=""
fail=0
total=0
record() {
    # $1 = 名前、$2 = 0 なら成功、$3 = 失敗のメッセージ（< と & を含まない決まった文）
    total=$((total + 1))
    if [ "$2" -eq 0 ]; then
        results="$results  <testcase name=\"$1\"/>
"
    else
        fail=$((fail + 1))
        results="$results  <testcase name=\"$1\"><failure message=\"$3\"/></testcase>
"
        echo "test_check_roadmap: NG: $1" >&2
    fi
}

expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_roadmap.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then rc=0; else rc=1; cat "$tmp/err" >&2; fi
    record "$2" "$rc" "期待と結果が違う（期待 $1）"
}

expect pass "正しい一式"                       roadmap.md 's/^$//'
expect fail "M1 の行がない"                    roadmap.md 's/^- M1: .*$//'
expect fail "FR の書き方が違う"                roadmap.md 's/FR-001〜FR-002/FR-1〜FR-2/'
expect fail "範囲が逆"                         roadmap.md 's/FR-001〜FR-002/FR-002〜FR-001/'
expect fail "FR が 2 つの M に出る"            roadmap.md 's/^- M3: なし/- M3: FR-003/'
expect fail "FR がどの M にも出ない"           roadmap.md 's/^- M2: FR-004/- M2: なし/'
expect fail "M1 が mvp.md と違う"              mvp.md     's/^| FR-003 | 例 |$/| FR-004 | 例 |/'
expect fail "M の節に依存がない"               roadmap.md '/^## M3/,$s/^### 依存$/### 前提/'
expect fail "M の節がない"                     roadmap.md 's/^## M3 — 例$/## 例/'
expect fail "gaps の仕分けが違う"              gaps.md    's/| 後回し |/| 保留 |/'
expect pass "gaps の仕分けに決定を使える"      gaps.md    's/^| G-001 | 今決める |/| G-001 | 決定 |/'
expect fail "gaps の決定の行も仕分けが違えば落ちる" gaps.md 's/| 決定 |/| 決めた |/'
expect fail "gaps の向かう M が roadmap にない" gaps.md    's/| M3 |/| M9 |/'
expect fail "gaps の列が足りない"              gaps.md    's/^| G-002 | 後回し | M3 | 例 | 例 |$/| G-002 | 後回し | M3 | 例 |/'
expect fail "INDEX に載っていない文書がある"   INDEX.md   '/flow\.md/d'
expect fail "INDEX に載せたパスがない"         INDEX.md   's/flow\.md/none.md/'

# TC-113（FR-042）: 実物のロードマップと、崩した偽物
# 偽物ごとに、落ちた理由（標準エラーのメッセージ）まで確かめる
expect_msg() { # expect_msg <メッセージの一部> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_roadmap.sh "$tmp/case" 2> "$tmp/err"; then rc=1; elif grep -qF -- "$1" "$tmp/err"; then rc=0; else rc=1; fi
    [ "$rc" -eq 0 ] || cat "$tmp/err" >&2
    record "$2" "$rc" "期待した理由で落ちなかった"
}
expect_msg "M2 の節（## M2）がない"            "TC-113 偽物: M2 の節がない"                              roadmap.md 's/^## M2 — 例$/## 例2/'
expect_msg "FR-009 は requirements.md にない"  "TC-113 偽物: M2 の FR が requirements.md にない"         roadmap.md 's/^- M2: FR-004/- M2: FR-004, FR-009/'
expect_msg "M2 に「### 受け入れ条件」の節がない" "TC-113 偽物: M2 の節に受け入れ条件がない"              roadmap.md '/^## M2/,/^## M3/s/^### 受け入れ条件$/### 条件/'

if sh scripts/check_roadmap.sh .ai 2> "$tmp/err"; then rc=0; else rc=1; cat "$tmp/err" >&2; fi
record "TC-113 実物のロードマップで check_roadmap.sh が通る" "$rc" "実物のロードマップで check_roadmap.sh が落ちた"

rc=0
for m in M1 M2 M3; do
    grep -q "^- $m: " .ai/roadmap.md || rc=1
    awk -v m="$m" '
        $0 ~ "^## " m " " { s = 1; next }
        /^## / { s = 0 }
        s && /^### 目的$/ { a = 1 }
        s && /^### 依存$/ { b = 1 }
        s && /^### 受け入れ条件$/ { c = 1 }
        END { exit !(a && b && c) }' .ai/roadmap.md || rc=1
done
record "TC-113 実物に M1 から M3 の行と節があり、どの節にも目的・依存・受け入れ条件がある" "$rc" "実物に M の行か節の見出しが足りない"

mkdir -p test-results
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<testsuite name=\"roadmap\" tests=\"$total\" failures=\"$fail\">"
    printf '%s' "$results"
    echo '</testsuite>'
} > test-results/roadmap.xml

[ "$fail" = 0 ] || exit 1
echo "test_check_roadmap: ok"
