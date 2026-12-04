#!/bin/sh
# 設計文書（.ai/db.md・.ai/async.md・.ai/api.md）が M1 の FR を受け持つことを確かめる（YOH-016）。
# 使い方: sh scripts/check_design_docs.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - roadmap.md の「- M1:」の行を展開した FR が、3 文書の「## 受け持つ FR」の節の「- FR-NNN」の行に
#   ちょうど 1 回ずつ出る（2 文書に出る・どこにも出ない・M1 にない FR は失敗）
# - 「受け持つ FR」の節に範囲の書き方（〜）を使わない
# - 文書ごとに要る番号と語がある: db.md に ADR 0003・NFR-017・RK-005・RK-006、async.md に ADR 0003・冪等、
#   api.md に NFR-012・ADR 0004
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in roadmap.md db.md async.md api.md; do
    [ -s "$dir/$f" ] || { echo "design: 文書がない: $dir/$f" >&2; exit 1; }
done

bad=0
need() { # need <文書> <語>
    grep -qF "$2" "$dir/$1" || { echo "design: $dir/$1: 「$2」がない" >&2; bad=1; }
}
need db.md "ADR 0003"
need db.md "NFR-017"
need db.md "RK-005"
need db.md "RK-006"
need async.md "ADR 0003"
need async.md "冪等"
need api.md "NFR-012"
need api.md "ADR 0004"

awk '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function err(m) { print "design: " FILENAME ":" FNR ": " m > "/dev/stderr"; bad = 1 }
function num(id) { return substr(id, 4) + 0 }
function fmt(n) { return sprintf("FR-%03d", n) }
FNR == 1 { insec = 0; doc = FILENAME; sub(/^.*\//, "", doc); if (doc != "roadmap.md") { hassec[doc] = 0; docs[++nd] = doc } }
doc == "roadmap.md" && /^- M1:/ {
    rest = trim(substr($0, index($0, ":") + 1))
    k = split(rest, tok, ",")
    for (i = 1; i <= k; i++) {
        t = trim(tok[i])
        if (t ~ /^FR-[0-9][0-9][0-9]$/) { a = num(t); b = a }
        else if (t ~ /^FR-[0-9][0-9][0-9]〜FR-[0-9][0-9][0-9]$/) { split(t, r, "〜"); a = num(r[1]); b = num(r[2]) }
        else { err("M1 の FR の書き方が違う: " t); continue }
        for (x = a; x <= b; x++) m1[fmt(x)] = 1
    }
    next
}
doc == "roadmap.md" { next }
/^## / { insec = (trim(substr($0, 4)) == "受け持つ FR"); if (insec) hassec[doc] = 1; next }
insec && /〜/ { err("受け持つ FR の節に範囲の書き方がある") }
insec && /^- FR-[0-9][0-9][0-9]([^0-9]|$)/ {
    id = substr($0, 3, 6)
    if (id in owner) err(id " が 2 か所に出る: " owner[id] "・" doc)
    else owner[id] = doc
}
END {
    FILENAME = "design"; FNR = 0
    for (i = 1; i <= nd; i++) if (!hassec[docs[i]]) err(docs[i] " に「## 受け持つ FR」の節がない")
    for (id in m1) if (!(id in owner)) err(id " がどの設計文書にも出ない")
    for (id in owner) if (!(id in m1)) err(id " は roadmap の M1 にない（" owner[id] "）")
    exit bad
}
' "$dir/roadmap.md" "$dir/db.md" "$dir/async.md" "$dir/api.md" || bad=1
exit "$bad"
