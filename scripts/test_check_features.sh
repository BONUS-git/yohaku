#!/bin/sh
# check_features.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b"
cat > "$b/requirements.md" <<'EOF'
# 要件（テスト用）

| ID | 要求 |
|---|---|
| FR-001 | 例 |
| FR-002 | 例 |
| FR-003 | 例 |
| FR-004 | 例 |
| FR-005 | 例 |
EOF
cat > "$b/roadmap.md" <<'EOF'
# ロードマップ（テスト用）

- M1: FR-001〜FR-004
- M2: FR-005
- M3: なし

### 実装の段

#### 段 1 — 記録

- 含める FR: FR-001〜FR-002・FR-004

#### 段 2 — 表示

- 含める FR: FR-003

## M2 — 後

- 含める FR: FR-005 はここでは数えない
EOF
cat > "$b/brief-map.md" <<'EOF'
# 対応（テスト用）

| ブリーフの見出し | FR-001 か F-01 か 入れない | 理由 |
|---|---|---|
| 例 | FR-001 | CF-005 は数えない |
EOF
cat > "$b/INDEX.md" <<'EOF'
# 地図（テスト用）

- `.ai/features.md` — 機能一覧
EOF
cat > "$b/features.md" <<'EOF'
# 機能（テスト用）

| ID | 機能 | 受け持つ FR | M | 段 | 優先の理由 |
|---|---|---|---|---|---|
| F-01 | 記録 | FR-001, FR-002 | M1 | 1 | 例 |
| F-02 | 手入力 | FR-004 | M1 | 1 | 例 |
| F-03 | 表示 | FR-003 | M1 | 2 | 例 |
| F-04 | 後 | FR-005 | M2 | なし | 例 |

#### 段 1 — 記録

- F-01

#### 段 2 — 表示

- F-03
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_features.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_features: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                       features.md  's/^$//'
expect fail "FR がどの機能にも出ない"          features.md  's/^| F-02 | 手入力 | FR-004 |/| F-02 | 手入力 | |/'
expect fail "FR が 2 つの機能に出る"           features.md  's/^| F-03 | 表示 | FR-003 |/| F-03 | 表示 | FR-003, FR-001 |/'
expect fail "requirements にない FR"           features.md  's/^| F-03 | 表示 | FR-003 |/| F-03 | 表示 | FR-003, FR-009 |/'
expect fail "M1 の集合が roadmap と違う"       features.md  's/^| F-04 | 後 | FR-005 | M2 | なし |/| F-04 | 後 | FR-005 | M1 | 2 |/'
expect fail "FR が段の含める FR にない"        features.md  's/^| F-02 | 手入力 | FR-004 | M1 | 1 |/| F-02 | 手入力 | FR-004 | M1 | 2 |/'
expect fail "段の見出しの順が違う"             features.md  's/^#### 段 1 — 記録$/#### TMP/; s/^#### 段 2 — 表示$/#### 段 1 — 記録/; s/^#### TMP$/#### 段 2 — 表示/'
expect fail "段の見出しが roadmap にない"      features.md  's/^#### 段 2 — 表示$/#### 段 2 — 表示X/'
expect fail "ID が重なる"                      features.md  's/^| F-03 |/| F-01 |/'
expect fail "範囲の書き方"                     features.md  's/^| F-01 | 記録 | FR-001, FR-002 |/| F-01 | 記録 | FR-001〜FR-002 |/'
expect fail "brief-map に知らない F-NN"        brief-map.md 's/^| 例 | FR-001 |/| 例 | F-07 |/'
expect fail "INDEX に features.md がない"      INDEX.md     '/features\.md/d'

# 段の行が前の行より前（段 1 の F-02 を消し、段 2 の行より後に段 1 の行を足す）
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"
sed '/^| F-02 /d' "$b/features.md" > "$tmp/case/features.md"
printf '%s\n' '| F-05 | 手入力 | FR-004 | M1 | 1 | 例 |' >> "$tmp/case/features.md"
if sh scripts/check_features.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_features: NG: 段が前の行より前（期待 fail、結果 pass）" >&2; fail=1
fi

# features.md の欠け
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; rm "$tmp/case/features.md"
if sh scripts/check_features.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_features: NG: features.md の欠け（期待 fail、結果 pass）" >&2; fail=1
fi

[ "$fail" = 0 ] || exit 1
echo "test_check_features: ok"
