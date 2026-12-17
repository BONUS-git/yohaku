#!/bin/sh
# デプロイの準備書（.ai/deploy/readiness.md）の形を確かめる（YOH-100）。
# 使い方: sh scripts/check_readiness.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - `- 確かめた M: M<n>` の行がちょうど 1 行ある
# - 「## 1. 準備の項目」の表の見出しが「項目・種類・状態・根拠・メモ」の 4 列で、各行が 4 列、
#   状態が 未確認・秘書が決めた・マスターの用意が要る・用意済み のどれか
# - 根拠の「ADR NNNN」が adr/ にある
# - ホームの絶対パス（/Users/・/home/）を書いていない
# - INDEX.md に `.ai/deploy/readiness.md` がある
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in deploy/readiness.md INDEX.md; do
    [ -s "$dir/$f" ] || { echo "readiness: 文書がない: $dir/$f" >&2; exit 1; }
done

bad=0
grep -qF '`.ai/deploy/readiness.md`' "$dir/INDEX.md" || { echo "readiness: $dir/INDEX.md に .ai/deploy/readiness.md がない" >&2; bad=1; }
if grep -nE '/Users/|/home/' "$dir/deploy/readiness.md" >&2; then
    echo "readiness: ホームの絶対パスがある" >&2; bad=1
fi
n=$(grep -c '^- 確かめた M: M[0-9][0-9]*$' "$dir/deploy/readiness.md" || true)
[ "$n" = 1 ] || { echo "readiness: 「- 確かめた M: M<n>」の行が 1 行でない（$n 行）" >&2; bad=1; }

adrs=$(awk '
/^## / { insec = ($0 == "## 1. 準備の項目"); head = 0; next }
insec && /^\|/ {
    line = $0
    sub(/^\|/, "", line); sub(/\|[ \t]*$/, "", line)
    k = split(line, c, "|")
    for (j = 1; j <= k; j++) gsub(/^[ \t]+|[ \t]+$/, "", c[j])
    if (!head) {
        head = 1; seen = 1
        if (k != 4 || c[1] != "項目" || c[2] != "種類" || c[3] != "状態" || c[4] != "根拠・メモ") {
            print "readiness: 表の見出しが「項目・種類・状態・根拠・メモ」の 4 列でない" > "/dev/stderr"; bad = 1
        }
        next
    }
    if (c[1] ~ /^:?-+:?$/) next
    rows++
    if (k != 4) { print "readiness: 表の行が 4 列でない: " c[1] > "/dev/stderr"; bad = 1; next }
    if (c[3] != "未確認" && c[3] != "秘書が決めた" && c[3] != "マスターの用意が要る" && c[3] != "用意済み") {
        print "readiness: 状態が決まった値でない: " c[3] > "/dev/stderr"; bad = 1
    }
    s = c[4]
    while (match(s, /ADR [0-9][0-9][0-9][0-9]/)) { print substr(s, RSTART + 4, 4); s = substr(s, RSTART + RLENGTH) }
}
END {
    if (!seen) { print "readiness: 「## 1. 準備の項目」の表がない" > "/dev/stderr"; bad = 1 }
    else if (!rows) { print "readiness: 表に行がない" > "/dev/stderr"; bad = 1 }
    print "BAD=" bad
}
' "$dir/deploy/readiness.md") || bad=1
case "$adrs" in *BAD=1*) bad=1 ;; esac
for a in $(echo "$adrs" | grep -E '^[0-9]{4}$' | sort -u); do
    ls "$dir"/adr/"$a"-*.md >/dev/null 2>&1 || { echo "readiness: ない ADR の番号: $a" >&2; bad=1; }
done
exit "$bad"
