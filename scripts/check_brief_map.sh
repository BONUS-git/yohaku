#!/bin/sh
# 構想と要件の対応（.ai/brief-map.md）の表を確かめる（YOH-008）。
# 使い方: sh scripts/check_brief_map.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - 表の見出しの行「| ブリーフの見出し | FR-001 か F-01 か 入れない | 理由 |」がちょうど 1 つあり、その表の行だけを読む
# - どの行も 3 列。1 列目の集合は brief.md の見出し（# で始まる行。コードブロックの中は除く）と同じで、重なり・抜け・余りがない
# - 2 列目は「入れない」か、「FR-NNN」「FR-NNN〜FR-NNN」（昇順）をカンマで並べたもの。FR は requirements.md にある
# - requirements.md の FR はすべて、表のどこかの行に出る
# - 「入れない」の行は理由が空でない
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in brief.md brief-map.md requirements.md; do
    [ -s "$dir/$f" ] || { echo "brief-map: 文書がない: $dir/$f" >&2; exit 1; }
done

awk '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function err(m) { print "brief-map: " FILENAME ":" FNR ": " m > "/dev/stderr"; bad = 1 }
function num(id) { return substr(id, 4) + 0 }
function fmt(n) { return sprintf("FR-%03d", n) }
FILENAME ~ /requirements\.md$/ && /^\|[ \t]*FR-[0-9][0-9][0-9][ \t]*\|/ {
    split($0, c, "|"); all[trim(c[2])] = 1; next
}
FILENAME ~ /brief\.md$/ && /^```/ { fence = !fence; next }
FILENAME ~ /brief\.md$/ && !fence && /^#+[ \t]/ {
    h = $0; sub(/^#+[ \t]+/, "", h); h = trim(h)
    if (h in heads) dup_head[h] = 1
    heads[h] = 1; next
}
FILENAME ~ /brief-map\.md$/ {
    line = trim($0)
    if (line == "| ブリーフの見出し | FR-001 か F-01 か 入れない | 理由 |") {
        nhead++; intable = 1; next
    }
    if (!intable) next
    if (line !~ /^\|/) { intable = 0; next }
    if (line ~ /^\|[- \t|:]+\|$/) next
    n = split(line, c, "|")
    if (n != 5) { err("列が 3 つでない: " line); next }
    h = trim(c[2]); fr = trim(c[3]); why = trim(c[4])
    if (h in rows) err("見出しの行が重なる: " h)
    rows[h] = 1
    if (fr == "入れない") {
        if (why == "") err("「入れない」の理由が空: " h)
        next
    }
    if (fr == "") { err("2 列目が空（ないときは「入れない」）: " h); next }
    k = split(fr, tok, ",")
    for (i = 1; i <= k; i++) {
        t = trim(tok[i])
        if (t ~ /^FR-[0-9][0-9][0-9]$/) { a = num(t); b = a }
        else if (t ~ /^FR-[0-9][0-9][0-9]〜FR-[0-9][0-9][0-9]$/) {
            split(t, r, "〜"); a = num(r[1]); b = num(r[2])
            if (a >= b) { err(h " の範囲が逆か 1 件: " t); continue }
        } else { err(h " の 2 列目の書き方が違う（FR-NNN か 入れない）: " t); continue }
        for (x = a; x <= b; x++) {
            id = fmt(x)
            if (!(id in all)) err(h ": " id " は requirements.md にない")
            seen[id] = 1
        }
    }
    next
}
END {
    FILENAME = "brief-map.md"; FNR = 0
    if (nhead != 1) err("表の見出しの行「| ブリーフの見出し | FR-001 か F-01 か 入れない | 理由 |」が 1 つでない: " nhead + 0)
    for (h in dup_head) err("brief.md の見出しが重なる: " h)
    for (h in heads) if (!(h in rows)) err("brief.md の見出しの行がない: " h)
    for (h in rows) if (!(h in heads)) err("brief.md にない見出し: " h)
    for (id in all) if (!(id in seen)) err(id " がどの行にも出ない")
    exit bad
}
' "$dir/requirements.md" "$dir/brief.md" "$dir/brief-map.md"
