#!/bin/sh
# check_environment.sh のテスト。正しい一式が通り、1 か所だけ壊した一式が落ちることを見る。
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

b="$tmp/base"
mkdir -p "$b"
cat > "$b/INDEX.md" <<'EOF'
# 地図（テスト用）

- `.ai/environment.md` — 開発・検証環境の構築計画
EOF
cat > "$b/environment.md" <<'EOF'
# 開発・検証環境の構築計画（テスト用）

## §1 開発環境のスタック

ADR 0004 のとおり。

## §2 検証環境

単体・結合・端末。

## §3 IaC の設計

**M1 では IaC の対象なし。**

## §4 しないこと

適用しない。

## §5 秘密の値と設定

ADR 0007・ADR 0008。

## マスターが用意するもの

| 道具 | 主版 | 場所 | 確かめ方 | 待つチケット |
|---|---|---|---|---|
| Flutter SDK | stable | ジョブと CI | `flutter --version` | 段 1 |
| Xcode | 例 | ジョブ | `xcodebuild -version` | 段 1 |
| CocoaPods | 例 | ジョブ | `pod --version` | 段 1 |
| Android SDK | 例 | ジョブ | `sdkmanager --version` | 段 1 |
| JDK 17 | 17 | ジョブ | `java --version` | 段 1 |
| iOS の実機 | 例 | 開発機 | `flutter devices` | 段 1 |
EOF

fail=0
expect() { # expect <pass|fail> <説明> <壊すファイル> <sed の式>
    rm -rf "$tmp/case"
    cp -R "$b" "$tmp/case"
    sed "$4" "$b/$3" > "$tmp/case/$3"
    if sh scripts/check_environment.sh "$tmp/case" 2> "$tmp/err"; then got=pass; else got=fail; fi
    if [ "$got" = "$1" ]; then :; else
        echo "test_check_environment: NG: $2（期待 $1、結果 $got）" >&2
        cat "$tmp/err" >&2
        fail=1
    fi
}

expect pass "正しい一式"                          environment.md 's/^$//'
expect fail "§1 の見出しがない"                   environment.md '/^## §1 開発環境のスタック$/d'
expect fail "§2 の見出しがない"                   environment.md '/^## §2 検証環境$/d'
expect fail "§3 の見出しがない"                   environment.md 's/^## §3 IaC の設計$/## §3 IaC/'
expect fail "§4 の見出しがない"                   environment.md '/^## §4 しないこと$/d'
expect fail "§5 の見出しがない"                   environment.md '/^## §5 秘密の値と設定$/d'
expect fail "§1 に ADR 0004 がない"               environment.md 's/ADR 0004/ADR 0005/'
expect fail "§3 に IaC の対象の有無がない"        environment.md 's/M1 では IaC の対象なし/M1 の IaC/'
expect fail "§5 に ADR 0007 がない"               environment.md 's/ADR 0007・//'
expect fail "§5 に ADR 0008 がない"               environment.md 's/・ADR 0008//'
expect fail "ホームの絶対パスがある"              environment.md 's/^適用しない。$/適用しない。\/Users\/example\/key/'
expect fail "INDEX に environment.md がない"      INDEX.md       '/environment\.md/d'
expect fail "マスターが用意するものの節がない"    environment.md '/^## マスターが用意するもの$/d'
expect fail "表の列が 4 つ"                       environment.md 's/^| 道具 | 主版 | 場所 | 確かめ方 | 待つチケット |$/| 道具 | 主版 | 場所 | 確かめ方 |/'
expect fail "表の列が 6 つ"                       environment.md 's/^| 道具 | 主版 | 場所 | 確かめ方 | 待つチケット |$/| 道具 | 主版 | 場所 | 確かめ方 | 待つチケット | 備考 |/'
expect fail "表の列の名前が違う"                  environment.md 's/^| 道具 | 主版 | 場所 |/| 道具 | 版 | 場所 |/'
expect fail "表の列の順が違う"                    environment.md 's/^| 道具 | 主版 | 場所 |/| 道具 | 場所 | 主版 |/'
expect fail "表がない"                            environment.md '/^|/d'
expect fail "JDK 17 の行がない"                   environment.md '/^| JDK 17 |/d'
expect fail "Flutter SDK の行がない"              environment.md '/^| Flutter SDK |/d'

# マスターが用意するものが最後の節でない
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"
printf '\n## 付録\n\n補足。\n' >> "$tmp/case/environment.md"
if sh scripts/check_environment.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_environment: NG: マスターが用意するものが最後の節でない（期待 fail、結果 pass）" >&2; fail=1
fi

# environment.md の欠け
rm -rf "$tmp/case"; cp -R "$b" "$tmp/case"; rm "$tmp/case/environment.md"
if sh scripts/check_environment.sh "$tmp/case" 2> /dev/null; then
    echo "test_check_environment: NG: environment.md の欠け（期待 fail、結果 pass）" >&2; fail=1
fi

[ "$fail" = 0 ] || exit 1
echo "test_check_environment: ok"
