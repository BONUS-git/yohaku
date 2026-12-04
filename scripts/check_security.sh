#!/bin/sh
# セキュリティ設計（.ai/security.md）の形を確かめる（YOH-021）。
# 使い方: sh scripts/check_security.sh [.ai のディレクトリ]（既定は .ai）。POSIX sh と awk だけで動く。
# - 6 つの節「## 守るものと脅威」「## 個人情報の扱い」「## 認証」「## 権限」「## モデレーション」
#   「## LLM と OCR の結果に任せない決まり」が、その文字どおりの見出しの行である
# - 各節（次の「## 」の見出しまで）に FR-NNN か NFR-NNN が 1 つ以上ある
# - 「### 写真の保持と消去」の見出しがある。「ADR 0001」と「ADR 0007」を指している
# - INDEX.md に `.ai/security.md` がある
set -eu
cd "$(dirname "$0")/.."
dir=${1:-.ai}
for f in security.md INDEX.md; do
    [ -s "$dir/$f" ] || { echo "security: 文書がない: $dir/$f" >&2; exit 1; }
done

bad=0
grep -qF '`.ai/security.md`' "$dir/INDEX.md" || { echo "security: $dir/INDEX.md に .ai/security.md がない" >&2; bad=1; }

awk '
BEGIN {
    n = split("守るものと脅威|個人情報の扱い|認証|権限|モデレーション|LLM と OCR の結果に任せない決まり", want, "|")
    for (i = 1; i <= n; i++) { need[want[i]] = 1 }
}
function close_sec() { if (cur != "" && !(cur in hasref)) hasref[cur] = 0 }
/^## / {
    close_sec()
    name = substr($0, 4); sub(/[ \t]+$/, "", name)
    cur = (name in need) ? name : ""
    if (cur != "") seen[cur] = 1
    next
}
/^### 写真の保持と消去[ \t]*$/ { photo = 1 }
/ADR 0001/ { adr1 = 1 }
/ADR 0007/ { adr7 = 1 }
cur != "" && /(^|[^A-Za-z0-9])N?FR-[0-9][0-9][0-9]/ { hasref[cur] = 1 }
END {
    close_sec()
    for (i = 1; i <= n; i++) {
        s = want[i]
        if (!(s in seen)) { print "security: 節がない: ## " s > "/dev/stderr"; bad = 1 }
        else if (!hasref[s]) { print "security: 節に FR か NFR の番号がない: ## " s > "/dev/stderr"; bad = 1 }
    }
    if (!photo) { print "security: ### 写真の保持と消去 がない" > "/dev/stderr"; bad = 1 }
    if (!adr1) { print "security: ADR 0001 を指していない" > "/dev/stderr"; bad = 1 }
    if (!adr7) { print "security: ADR 0007 を指していない" > "/dev/stderr"; bad = 1 }
    exit bad
}
' "$dir/security.md" || bad=1
exit "$bad"
