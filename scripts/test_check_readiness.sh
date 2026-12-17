#!/bin/sh
# check_readiness.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b/deploy" "$b/adr"
: > "$b/adr/0004-example.md"
cat > "$b/INDEX.md" <<'EOF'
# 地図（テスト用）

- `.ai/deploy/readiness.md` — デプロイの準備書
EOF
cat > "$b/deploy/readiness.md" <<'EOF'
# デプロイの準備書（テスト用）

- 確かめた M: M1

前置き。

## 1. 準備の項目

| 項目 | 種類 | 状態 | 根拠・メモ |
|---|---|---|---|
| INTERNET を持たない | M1 の確かめ | 秘書が決めた | ADR 0004 |
| 開発者の登録 | アカウント | マスターの用意が要る | G-018 |
| 実機の確かめ | M1 の確かめ | 未確認 | — |
| ビルドの道具 | ビルドの環境 | 用意済み | environment |

## 2. 手順

手順。
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_readiness.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_readiness: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                     deploy/readiness.md 's/^$//'
expect fail "確かめた M の行がない"          deploy/readiness.md '/^- 確かめた M: M1$/d'
expect fail "確かめた M の行が 2 行"         deploy/readiness.md 's/^前置き。$/- 確かめた M: M1/'
expect fail "見出しが違う"                   deploy/readiness.md 's/^| 項目 | 種類 | 状態 | 根拠・メモ |$/| 項目 | 種別 | 状態 | 根拠・メモ |/'
expect fail "状態が決まった値でない"         deploy/readiness.md 's/| 用意済み |/| 済み |/'
expect fail "列が 3 つ"                      deploy/readiness.md 's/^| 開発者の登録 | アカウント | マスターの用意が要る | G-018 |$/| 開発者の登録 | アカウント | マスターの用意が要る |/'
expect fail "ない ADR の番号"                deploy/readiness.md 's/ADR 0004/ADR 0099/'
expect fail "ホームの絶対パスがある"         deploy/readiness.md 's/^前置き。$/前置き。\/Users\/example\/key/'
expect fail "INDEX に準備書の行がない"       INDEX.md '/readiness\.md/d'

rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; rm "$tmp/case/deploy/readiness.md"
if sh scripts/check_readiness.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_readiness: NG: 準備書の欠け（期待 fail、結果 pass）" >&2; fail=1
fi

[ "$fail" = 0 ] || exit 1
echo "test_check_readiness: ok"
