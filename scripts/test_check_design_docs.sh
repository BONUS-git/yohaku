#!/bin/sh
# check_design_docs.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b"
cat > "$b/roadmap.md" <<'EOF'
# ロードマップ（テスト用）

- M1: FR-001〜FR-003, FR-004
- M2: FR-005
EOF
cat > "$b/db.md" <<'EOF'
# DB（テスト用）

ADR 0003・NFR-017・RK-005・RK-006 の例。

## 受け持つ FR

- FR-001 — 例（表）
- FR-002 — 例（表）

## 表

- FR-003 はここでは数えない
EOF
cat > "$b/async.md" <<'EOF'
# 非同期（テスト用）

ADR 0003 の保存は冪等。

## 受け持つ FR

- FR-003 — 例
EOF
cat > "$b/api.md" <<'EOF'
# API（テスト用）

NFR-012・ADR 0004 の例。

## 受け持つ FR

- FR-004 — 例
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_design_docs.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_design_docs: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                    db.md    's/^$//'
expect fail "FR がどこにも出ない"           api.md   '/^- FR-004/d'
expect fail "M1 にない FR を受け持つ"       api.md   's/^- FR-004 — 例$/- FR-005 — 例/'
expect fail "範囲の書き方"                  db.md    's/^- FR-002 — 例（表）$/- FR-002〜FR-002 — 例/'
expect fail "受け持つ FR の節がない"        async.md 's/^## 受け持つ FR$/## 受け持つもの/'
expect fail "db.md に RK-006 がない"        db.md    's/RK-006//'
expect fail "async.md に冪等がない"         async.md 's/冪等/一度だけ/'
expect fail "api.md に NFR-012 がない"      api.md   's/NFR-012//'
expect fail "api.md に ADR 0004 がない"     api.md   's/ADR 0004//'

# FR が 2 文書に出る（ほかは正しいまま、api.md の節に FR-001 を足す）
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; printf '%s\n' '- FR-001 — 重なり' >> "$tmp/case/api.md"
if sh scripts/check_design_docs.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_design_docs: NG: FR が 2 文書に出る（期待 fail、結果 pass）" >&2; fail=1
fi

# 文書の欠け
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; rm "$tmp/case/async.md"
if sh scripts/check_design_docs.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_design_docs: NG: 文書の欠け（期待 fail、結果 pass）" >&2; fail=1
fi

[ "$fail" = 0 ] || exit 1
echo "test_check_design_docs: ok"
