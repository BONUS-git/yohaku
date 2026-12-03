#!/bin/sh
# check_brief_map.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

# 正しい最小の一式を $tmp/base に作る
b="$tmp/base"
mkdir -p "$b"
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
cat > "$b/brief.md" <<'EOF'
# 例のアプリ 仕様（MVP）

## 1. 一言で

例

## 2. 機能（例）

### 2.1 記録

例

```
# コードブロックの中は見出しでない
```

### 2.2 表示

例
EOF
cat > "$b/brief-map.md" <<'EOF'
# 構想と要件の対応（テスト用）

| ブリーフの見出し | FR-001 か F-01 か 入れない | 理由 |
|---|---|---|
| 例のアプリ 仕様（MVP） | 入れない | 文書の題 |
| 1. 一言で | 入れない | 目的の要約 |
| 2. 機能（例） | 入れない | 章の見出し |
| 2.1 記録 | FR-001〜FR-002, FR-003 | |
| 2.2 表示 | FR-004 | NFR-001 |

## 対応しない要件

| ID | 理由 |
|---|---|
| NFR-002 | 例 |
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式> [落ちたときのメッセージに含む語]
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_brief_map.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    # 落ちる理由が壊した箇所であることも見る
    if [ "$got" = fail ] && [ -n "${5:-}" ] && ! grep -qF -- "$5" "$tmp/err"; then got="fail（別の理由）"; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_brief_map: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                   brief-map.md 's/^$//'
expect fail "見出しの 1 字が違う"          brief-map.md 's/^| 1\. 一言で |/| 1 一言で |/' "brief.md にない見出し: 1 一言で"
expect fail "見出しの行がない"             brief-map.md '/^| 2\.2 表示 |/d' "見出しの行がない: 2.2 表示"
expect fail "同じ見出しの行が 2 つ"        brief-map.md 's/^| 2\.2 表示 | FR-004 |.*$/&\
| 2.2 表示 | 入れない | 重なり |/' "見出しの行が重なる: 2.2 表示"
expect fail "brief.md にない見出しの行"    brief-map.md 's/^| 2\.2 表示 | FR-004 |.*$/&\
| 2.3 余り | 入れない | 余り |/' "brief.md にない見出し: 2.3 余り"
expect fail "列が 4 つ"                    brief-map.md 's/^| 2\.2 表示 | FR-004 | NFR-001 |$/| 2.2 表示 | FR-004 | NFR-001 | 余り |/' "列が 3 つでない"
expect fail "2 列目が「なし」"             brief-map.md 's/^| 1\. 一言で | 入れない |/| 1. 一言で | なし |/' "書き方が違う"
expect fail "requirements にない FR"       brief-map.md 's/| FR-004 |/| FR-004, FR-009 |/' "FR-009 は requirements.md にない"
expect fail "範囲が逆"                     brief-map.md 's/FR-001〜FR-002/FR-002〜FR-001/' "範囲が逆"
expect fail "どの行にも出ない FR"          brief-map.md 's/| FR-004 | NFR-001 |/| 入れない | NFR-001 |/' "FR-004 がどの行にも出ない"
expect fail "「入れない」の理由が空"       brief-map.md 's/| 目的の要約 |/| |/' "理由が空"
expect fail "表の見出しの行が違う"         brief-map.md 's/FR-001 か F-01 か 入れない/FR-NNN か 入れない/' "が 1 つでない"
expect fail "brief.md の見出しが増えた"    brief.md     's/^### 2\.2 表示$/### 2.2 表示\
\
### 2.3 書き出し/' "見出しの行がない: 2.3 書き出し"
expect fail "コードブロックの外の見出し"   brief.md     '/^```$/d' "見出しの行がない: コードブロックの中は見出しでない"

[ "$fail" = 0 ] || exit 1
echo "test_check_brief_map: ok"
