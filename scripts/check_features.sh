#!/bin/sh
# 機能一覧と優先順位（.ai/features.md）を確かめる（YOH-020）。
# 使い方: sh scripts/check_features.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - 表の行は「| F-NN | 機能 | 受け持つ FR | M | 段 | 優先の理由 |」。ID は重ならない。受け持つ FR は FR-NNN を
#   1 つずつ書き、範囲の書き方（〜）を使わない
# - requirements.md の FR のどれもが、ちょうど 1 つの F の行に出る。requirements.md にない FR は失敗
# - M1 の行の FR の集合は、roadmap.md の「- M1:」の行と同じ
# - 段の列は上から下へ減らない。各 F の FR は、roadmap.md のその段の「含める FR」に入っている
# - features.md の「#### 段 N — …」の見出しは、roadmap.md の段の見出しと同じものが同じ順で並ぶ
# - brief-map.md に出る F-NN は features.md にある。INDEX.md に `.ai/features.md` がある
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in features.md roadmap.md requirements.md brief-map.md INDEX.md; do
    [ -s "$dir/$f" ] || { echo "features: 文書がない: $dir/$f" >&2; exit 1; }
done

bad=0
grep -qF '`.ai/features.md`' "$dir/INDEX.md" || { echo "features: $dir/INDEX.md に .ai/features.md がない" >&2; bad=1; }

awk '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function err(m) { print "features: " FILENAME ":" FNR ": " m > "/dev/stderr"; bad = 1 }
function num(id) { return substr(id, 4) + 0 }
function fmt(n) { return sprintf("FR-%03d", n) }
# 「FR-001〜FR-003・FR-005」や「FR-001, FR-002」を展開して set[key, FR] に入れる
function expand(s, key, setname,    t, a, b, x, p) {
    gsub(/、|・/, ",", s)
    k = split(s, tok, ",")
    for (i = 1; i <= k; i++) {
        t = trim(tok[i])
        if (t == "") continue
        if (t ~ /^FR-[0-9][0-9][0-9]$/) { a = num(t); b = a }
        else if (t ~ /^FR-[0-9][0-9][0-9]〜FR-[0-9][0-9][0-9]$/) { split(t, r, "〜"); a = num(r[1]); b = num(r[2]) }
        else { err("FR の書き方が違う: " t); continue }
        for (x = a; x <= b; x++) {
            if (setname == "m1") m1[fmt(x)] = 1
            else stage[key, fmt(x)] = 1
        }
    }
}
FNR == 1 { doc = FILENAME; sub(/^.*\//, "", doc) }
doc == "requirements.md" && /^\|[ \t]*FR-[0-9][0-9][0-9][ \t]*\|/ { split($0, c, "|"); all[trim(c[2])] = 1; next }
doc == "requirements.md" { next }
doc == "roadmap.md" && /^- M1:/ { expand(substr($0, index($0, ":") + 1), "", "m1"); next }
doc == "roadmap.md" && /^#### 段 [0-9]+ — / { rs[++nrs] = trim(substr($0, 6)); cur = $3 + 0; stages[cur] = 1; next }
doc == "roadmap.md" && /^#/ { cur = ""; next }
doc == "roadmap.md" && cur != "" && /^- 含める FR:/ { expand(substr($0, index($0, ":") + 1), cur, "stage"); next }
doc == "roadmap.md" { next }
doc == "brief-map.md" {
    # CF-005 などの一部は数えない（F の前が英数字でないものだけ）
    s = " " $0 " "
    while (match(s, /[^A-Za-z0-9]F-[0-9][0-9][^0-9]/)) {
        bm[substr(s, RSTART + 1, 4)] = FILENAME ":" FNR
        s = substr(s, RSTART + RLENGTH - 1)
    }
    next
}
doc == "features.md" && /^#### 段 [0-9]+ — / { fs[++nfs] = trim(substr($0, 6)); next }
doc == "features.md" && /^\|[ \t]*F-/ {
    n = split($0, c, "|")
    id = trim(c[2])
    if (id !~ /^F-[0-9][0-9]$/) { err("ID の形が違う: " id); next }
    if (n != 8) { err(id " の列の数が違う（6 列）") }
    if (id in fids) err("ID が重なる: " id)
    fids[id] = 1
    frs = trim(c[4]); m = trim(c[5]); st = trim(c[6])
    if (frs ~ /〜/) err(id " の受け持つ FR に範囲の書き方がある")
    if (m !~ /^M[0-9]+$/) err(id " の M の形が違う: " m)
    if (m == "M1") {
        if (st !~ /^[0-9]+$/ || !((st + 0) in stages)) err(id " の段が roadmap の段にない: " st)
        else {
            if (st + 0 < last) err(id " の段が前の行より前: " st)
            last = st + 0
        }
    }
    s = frs; cnt = 0
    while (match(s, /FR-[0-9][0-9][0-9]/)) {
        fr = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); cnt++
        if (!(fr in all)) err(fr " は requirements.md にない（" id "）")
        if (fr in owner) err(fr " が 2 つの機能に出る: " owner[fr] "・" id)
        else owner[fr] = id
        fm[fr] = m
        if (m == "M1" && st ~ /^[0-9]+$/ && !((st + 0, fr) in stage)) err(fr " は roadmap の段 " st " の含める FR にない（" id "）")
    }
    if (cnt == 0) err(id " の受け持つ FR がない")
    next
}
END {
    FILENAME = "features"; FNR = 0
    for (fr in all) if (!(fr in owner)) err(fr " がどの機能にも出ない")
    for (fr in m1) if (!(fr in owner) || fm[fr] != "M1") err(fr " は roadmap の M1 にあるが、M1 の機能にない")
    for (fr in owner) if (fm[fr] == "M1" && !(fr in m1)) err(fr " は M1 の機能にあるが、roadmap の M1 にない")
    if (nfs != nrs) err("段の見出しの数が roadmap と違う: " nfs "・" nrs)
    for (i = 1; i <= nrs; i++) if (fs[i] != rs[i]) err("段の見出しの " i " 番目が roadmap と違う: 「" fs[i] "」・「" rs[i] "」")
    for (f in bm) if (!(f in fids)) err(f " は brief-map.md にあるが features.md にない（" bm[f] "）")
    exit bad
}
' "$dir/requirements.md" "$dir/roadmap.md" "$dir/brief-map.md" "$dir/features.md" || bad=1
exit "$bad"
