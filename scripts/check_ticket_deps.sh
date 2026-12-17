#!/bin/sh
# open のチケットの依存の節の書き方を確かめる（YOH-101。YOH-099 の決まり）。
# 使い方: sh scripts/check_ticket_deps.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - 2 行目が「状態: open」のチケットだけを見る（done は見ない）
# - 依存の節は「## 依存」から次の「## 」まで（「###」は節の終わりにならない）
# - 依存の節の「- 前に要るもの:」で始まらない行（続きの行を含む）にチケットの番号がない
# - チケットの番号の接頭辞は tickets/ のファイル名から集める。FR・TC・G・NFR の番号は数えない
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}

prefixes=""
for f in "$dir"/tickets/*.md; do
    [ -e "$f" ] || continue
    b=${f##*/}
    p=${b%%-*}
    case " $prefixes " in *" $p "*) ;; *) prefixes="$prefixes $p" ;; esac
done
[ -n "$prefixes" ] || { echo "ticket-deps: チケットがない: $dir/tickets/" >&2; exit 1; }
alt=$(echo $prefixes | tr ' ' '|')
re="(^|[^A-Za-z])($alt)-[0-9][0-9][0-9]"

bad=0
for f in "$dir"/tickets/*.md; do
    [ -e "$f" ] || continue
    [ "$(sed -n 2p "$f")" = "状態: open" ] || continue
    awk -v re="$re" -v file="$f" '
    /^## / { insec = ($0 == "## 依存"); next }
    insec && $0 !~ /^- 前に要るもの:/ && $0 ~ re {
        print "ticket-deps: 依存の節の「前に要るもの」以外の行にチケットの番号がある: " file ":" NR ": " $0 > "/dev/stderr"
        bad = 1
    }
    END { exit bad }
    ' "$f" || bad=1
done
exit "$bad"
