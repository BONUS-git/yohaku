#!/usr/bin/env python3
"""TC-125: 仮想端末の Maestro の流れ（e2e/）の点検（YOH-170・ADR 0015）。

- e2e/ 直下の流れのファイル名が `TC-NNN-<題>.yaml`（題は小文字・数字・ハイフン）
- 1 行目が `appId:`、`clearState` を使わない
- `inputText` の値が、数字だけか「テスト用」を含む（偽の値だけ）。日付の script の `${output.dayOfMonth}`（日の数字）も可
- tests/test-plan.md の「種類」が `仮想端末` の TC と、流れのファイルが 1 対 1
- app/android があれば、app/android/app/build.gradle.kts（なければ build.gradle）の applicationId と流れの appId が同じ
  （どちらのファイルもない・applicationId が取れないときは失敗）
標準ライブラリだけ・ネットワークなし。
使い方: python3 -B scripts/checks/e2e_flows.py [--root DIR]
"""
import os
import re
import sys
import tempfile

E2E = "e2e"
PLAN = os.path.join(".ai", "tests", "test-plan.md")
ANDROID = os.path.join("app", "android")
GRADLES = [os.path.join(ANDROID, "app", "build.gradle.kts"), os.path.join(ANDROID, "app", "build.gradle")]
NAME = re.compile(r"^(TC-\d{3})-[a-z0-9]+(-[a-z0-9]+)*\.yaml$")
INPUT = re.compile(r"^\s*-?\s*inputText:\s*(.*?)\s*$")
APPID = re.compile(r"^appId:\s*(\S+)\s*$")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def plan_tcs(text):
    tcs = set()
    for line in text.splitlines():
        if not line.startswith("| TC-"):
            continue
        cells = [c.strip() for c in line.split("|")]
        if len(cells) == 10 and cells[4] == "仮想端末":  # FR の表（8 列）の種類の列
            tcs.add(cells[1])
    return tcs


def check(root):
    errors = []
    d = os.path.join(root, E2E)
    flows = {}
    if os.path.isdir(d):
        for n in sorted(os.listdir(d)):
            p = os.path.join(d, n)
            if not os.path.isfile(p) or not n.endswith(".yaml"):
                continue
            m = NAME.match(n)
            if not m:
                errors.append("%s: 名前が TC-NNN-<題>.yaml の形でない" % n)
                continue
            flows[m.group(1)] = n
            lines = read(p).splitlines()
            am = APPID.match(lines[0]) if lines else None
            if not am:
                errors.append("%s: 1 行目が appId: でない" % n)
            if "clearState" in "\n".join(lines):
                errors.append("%s: clearState を使っている" % n)
            body = "\n".join(lines)
            if "permission_allow_button" in body or "permission_deny_button" in body:
                # Maestro の既定は全権限を許可して起動する。OS の確認を押す流れは、最初の launchApp で断る
                m1 = re.search(r"^- launchApp(.*)\n((?:[ \t]+.*\n|\n)*)", body + "\n", re.M)
                if not m1 or "permissions:" not in m1.group(2) or "all: deny" not in m1.group(2):
                    errors.append("%s: OS の権限の画面を押すのに、最初の launchApp が permissions: all: deny でない" % n)
            for ln in lines:
                im = INPUT.match(ln)
                if im:
                    v = im.group(1).strip("\"'")
                    if not (v.isdigit() or "テスト用" in v or v == "${output.dayOfMonth}"):
                        errors.append("%s: inputText が偽の値でない: %s" % (n, v))
    plan = os.path.join(root, PLAN)
    if os.path.exists(plan):
        want = plan_tcs(read(plan))
        for t in sorted(want - set(flows)):
            errors.append("%s: 仮想端末の行なのに e2e/ の流れがない" % t)
        for t in sorted(set(flows) - want):
            errors.append("%s: 流れがあるのに test-plan の行が仮想端末でない" % flows[t])
    if os.path.isdir(os.path.join(root, ANDROID)):
        found = [os.path.join(root, g) for g in GRADLES if os.path.exists(os.path.join(root, g))]
        if not found:
            errors.append("app/android はあるが build.gradle(.kts) がない")
        else:
            gm = re.search(r"applicationId\s*=?\s*[\"']([^\"']+)[\"']", read(found[0]))
            if not gm:
                errors.append("%s に applicationId が取れない" % os.path.basename(found[0]))
            else:
                for n in flows.values():
                    am = APPID.match(read(os.path.join(d, n)).splitlines()[0])
                    if am and am.group(1) != gm.group(1):
                        errors.append("%s: appId が applicationId と違う" % n)
    return errors


def plan_text(*pairs):
    head = "| TC | FR | 確かめ方 | 種類 | 段 | 内容 | 理由 | チケット |\n|---|---|---|---|---|---|---|---|\n"
    return head + "".join("| %s | FR-001 | 端末 | %s | 段 3 | x | y | YOH-1 |\n" % p for p in pairs)


GOODFLOW = "appId: com.example.yohaku\n---\n- launchApp\n- inputText: \"テスト用 家賃\"\n- inputText: 1200\n"


def make(root, files=None, plan=None, gradle=None, kts=None, android=False):
    for n, body in (files or {}).items():
        p = os.path.join(root, E2E, n)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            f.write(body)
    if android:
        os.makedirs(os.path.join(root, ANDROID, "app"), exist_ok=True)
    for rel, body in ((PLAN, plan), (GRADLES[1], gradle), (GRADLES[0], kts)):
        if body is not None:
            p = os.path.join(root, rel)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, "w", encoding="utf-8") as f:
                f.write(body)


OKFILES = {"TC-053-a-b.yaml": GOODFLOW}
OKPLAN = plan_text(("TC-053", "仮想端末"), ("TC-052", "手"))
BAD = [
    ("名前の形", dict(files={"flow.yaml": GOODFLOW})),
    ("1 行目が appId でない", dict(files={"TC-053-a.yaml": "# c\nappId: x\n"})),
    ("権限の画面を押すのに既定の起動", dict(files={"TC-053-a.yaml": GOODFLOW + "- tapOn:\n    id: \"x:id/permission_allow_button\"\n"})),
    ("clearState", dict(files={"TC-053-a.yaml": GOODFLOW + "- clearState\n"})),
    ("本物らしい入力", dict(files={"TC-053-a.yaml": GOODFLOW + "- inputText: \"山田\"\n"})),
    ("流れがない", dict(files={}, plan=OKPLAN)),
    ("行が仮想端末でない", dict(files=OKFILES, plan=plan_text(("TC-053", "手")))),
    ("appId が違う", dict(files=OKFILES, plan=OKPLAN, gradle='applicationId "com.example.other"\n')),
    ("kts の appId が違う", dict(files=OKFILES, plan=OKPLAN, kts='applicationId = "com.example.other"\n')),
    ("android があるのに gradle がない", dict(files=OKFILES, plan=OKPLAN, android=True)),
    ("applicationId が取れない", dict(files=OKFILES, plan=OKPLAN, kts='namespace = "x"\n')),
]
GOOD = [
    ("空", dict()),
    ("権限を断って起動", dict(files={"TC-053-a.yaml": "appId: com.example.yohaku\n---\n- launchApp:\n    permissions:\n      all: deny\n- tapOn:\n    id: \"x:id/permission_allow_button\"\n"}, plan=OKPLAN)),
    ("流れと行が合う", dict(files=OKFILES, plan=OKPLAN)),
    ("appId が合う", dict(files=OKFILES, plan=OKPLAN, gradle='applicationId "com.example.yohaku"\n')),
    ("kts の appId が合う", dict(files=OKFILES, plan=OKPLAN, kts='applicationId = "com.example.yohaku"\n')),
]


def self_test():
    for label, kw in BAD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            if not check(d):
                print("TC-125 自己テスト: 偽物が通った: %s" % label, file=sys.stderr)
                return False
    for label, kw in GOOD:
        with tempfile.TemporaryDirectory() as d:
            make(d, **kw)
            errs = check(d)
            if errs:
                print("TC-125 自己テスト: 正しいものが落ちた: %s %s" % (label, errs), file=sys.stderr)
                return False
    return True


def main(argv):
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    if not self_test():
        return 1
    errs = check(root)
    for e in errs:
        print("TC-125: " + e, file=sys.stderr)
    if errs:
        return 1
    print("TC-125: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
