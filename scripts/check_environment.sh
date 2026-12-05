#!/bin/sh
# 開発・検証環境の構築計画（.ai/environment.md）の形を確かめる（YOH-022）。
# 使い方: sh scripts/check_environment.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - 5 つの見出し「## §1 開発環境のスタック」「## §2 検証環境」「## §3 IaC の設計」「## §4 しないこと」
#   「## §5 秘密の値と設定」が、その文字どおりの行である
# - §1 に「ADR 0004」、§3 に「M1 では IaC の対象なし」、§5 に「ADR 0007」と「ADR 0008」がある
# - 最後の ## の節が「## マスターが用意するもの」で（YOH-026）、その節の最初の表の見出しの行が
#   「道具」「主版」「場所」「確かめ方」「待つチケット」の 5 列で、1 列目に Flutter SDK・Xcode・CocoaPods・
#   Android SDK・JDK 17 の行がある
# - ホームの絶対パス（/Users/・/home/）を書いていない
# - INDEX.md に `.ai/environment.md` がある
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in environment.md INDEX.md; do
    [ -s "$dir/$f" ] || { echo "environment: 文書がない: $dir/$f" >&2; exit 1; }
done

bad=0
grep -qF '`.ai/environment.md`' "$dir/INDEX.md" || { echo "environment: $dir/INDEX.md に .ai/environment.md がない" >&2; bad=1; }
if grep -nE '/Users/|/home/' "$dir/environment.md" >&2; then
    echo "environment: ホームの絶対パスがある" >&2; bad=1
fi

awk '
BEGIN {
    n = split("§1 開発環境のスタック|§2 検証環境|§3 IaC の設計|§4 しないこと|§5 秘密の値と設定", want, "|")
    for (i = 1; i <= n; i++) { need[want[i]] = i }
    mname = "マスターが用意するもの"
    mcols_n = split("道具|主版|場所|確かめ方|待つチケット", mcol, "|")
    mtools_n = split("Flutter SDK|Xcode|CocoaPods|Android SDK|JDK 17", mtools, "|")
    for (i = 1; i <= mtools_n; i++) { mtool[mtools[i]] = 1 }
}
/^## / {
    name = substr($0, 4); sub(/[ \t]+$/, "", name)
    last = name
    cur = (name in need) ? need[name] : 0
    if (cur) seen[cur] = 1
    inm = (name == mname)
    if (inm) { mseen = 1; mhead = 0 }
    next
}
inm && /^\|/ {
    line = $0
    sub(/^\|/, "", line); sub(/\|[ \t]*$/, "", line)
    k = split(line, cell, "|")
    for (j = 1; j <= k; j++) { gsub(/^[ \t]+|[ \t]+$/, "", cell[j]) }
    if (!mhead) {
        mhead = 1
        if (k == mcols_n) { mcols_ok = 1; for (j = 1; j <= k; j++) if (cell[j] != mcol[j]) mcols_ok = 0 }
        else mcols_ok = 0
        mcols_got = k
        next
    }
    if (cell[1] ~ /^:?-+:?$/) next
    if (cell[1] in mtool) mrow[cell[1]] = 1
    next
}
cur == 1 && /ADR 0004/ { adr4 = 1 }
cur == 3 && /M1 では IaC の対象なし/ { noiac = 1 }
cur == 5 && /ADR 0007/ { adr7 = 1 }
cur == 5 && /ADR 0008/ { adr8 = 1 }
END {
    for (i = 1; i <= n; i++) if (!(i in seen)) { print "environment: 節がない: ## " want[i] > "/dev/stderr"; bad = 1 }
    if (!adr4) { print "environment: §1 に ADR 0004 がない" > "/dev/stderr"; bad = 1 }
    if (!noiac) { print "environment: §3 に「M1 では IaC の対象なし」がない" > "/dev/stderr"; bad = 1 }
    if (!adr7) { print "environment: §5 に ADR 0007 がない" > "/dev/stderr"; bad = 1 }
    if (!adr8) { print "environment: §5 に ADR 0008 がない" > "/dev/stderr"; bad = 1 }
    if (!mseen) { print "environment: 節がない: ## " mname > "/dev/stderr"; bad = 1 }
    else {
        if (last != mname) { print "environment: 最後の ## の節が「" mname "」でない（最後: " last "）" > "/dev/stderr"; bad = 1 }
        if (!mhead) { print "environment: 「" mname "」に表がない" > "/dev/stderr"; bad = 1 }
        else if (!mcols_ok) { print "environment: 「" mname "」の表の見出しが「道具・主版・場所・確かめ方・待つチケット」の 5 列でない（" mcols_got " 列）" > "/dev/stderr"; bad = 1 }
        for (i = 1; i <= mtools_n; i++) if (!(mtools[i] in mrow)) { print "environment: 「" mname "」の表に行がない: " mtools[i] > "/dev/stderr"; bad = 1 }
    }
    exit bad
}
' "$dir/environment.md" || bad=1
exit "$bad"
