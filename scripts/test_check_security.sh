#!/bin/sh
# check_security.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b"
cat > "$b/INDEX.md" <<'EOF'
# 地図（テスト用）

- `.ai/security.md` — セキュリティ設計
EOF
cat > "$b/security.md" <<'EOF'
# セキュリティ設計（テスト用）

前提は ADR 0007。

## 守るものと脅威

関係する FR・NFR: NFR-004

## 個人情報の扱い

関係する FR・NFR: FR-037

### 写真の保持と消去

- 例

## 認証

関係する FR・NFR: NFR-003

## 権限

関係する FR・NFR: NFR-005

## モデレーション

関係する FR・NFR: FR-008

## LLM と OCR の結果に任せない決まり

関係する FR・NFR: FR-002・ADR 0001

## マスターに聞くこと

番号はなくてよい
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_security.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_security: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                          security.md 's/^$//'
expect fail "守るものと脅威の節がない"            security.md '/^## 守るものと脅威$/d'
expect fail "個人情報の扱いの節がない"            security.md '/^## 個人情報の扱い$/d'
expect fail "認証の節がない"                      security.md '/^## 認証$/d'
expect fail "権限の節がない"                      security.md '/^## 権限$/d'
expect fail "モデレーションの節がない"            security.md '/^## モデレーション$/d'
expect fail "任せない決まりの節がない"            security.md '/^## LLM と OCR の結果に任せない決まり$/d'
expect fail "見出しの字が違う"                    security.md 's/^## 認証$/## 認証の扱い/'
expect fail "節に FR と NFR の番号がない"         security.md 's/^関係する FR・NFR: NFR-005$/関係する FR・NFR: なし/'
expect fail "番号がほかの節にだけある"            security.md 's/^関係する FR・NFR: FR-008$/関係する FR・NFR: CFR-008/'
expect fail "写真の保持と消去がない"              security.md '/^### 写真の保持と消去$/d'
expect fail "ADR 0001 を指していない"             security.md 's/ADR 0001//'
expect fail "ADR 0007 を指していない"             security.md 's/ADR 0007//'
expect fail "INDEX に security.md がない"         INDEX.md    '/security\.md/d'

# security.md の欠け
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; rm "$tmp/case/security.md"
if sh scripts/check_security.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_security: NG: security.md の欠け（期待 fail、結果 pass）" >&2; fail=1
fi

[ "$fail" = 0 ] || exit 1
echo "test_check_security: ok"
