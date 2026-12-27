"""TC-114: 外のサンプルでの計測の道具（external.py）。値はすべて見て偽とわかる形。"""
import ast
import builtins
import contextlib
import io
import json
import os
import shutil
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))

import external  # noqa: E402
import metrics  # noqa: E402

ROOT = external.ROOT
META = ["--date", "2099-01-01", "--os", "OS-A", "--device", "機種A", "--model", "モデルA", "--commit", "0000abc"]

SAMPLES = [
    {"id": "a", "condition": "plain", "total": 1234, "date": "2099-01-04", "store": "店A"},
    {"id": "b", "condition": "plain", "total": 500, "date": None, "store": "店B"},
    {"id": "c", "condition": "blur", "total": 99, "date": "2099-01-05", "store": None},
]
RESULTS = [
    {"id": "a", "total": "１，２３４円", "date": "2099/01/04", "store": "店 A", "ms": 900},
    {"id": "b", "total": "500", "date": None, "store": "店X", "ms": 100},
    {"id": "c", "total": None, "date": "2099-01-05", "store": "店A", "ms": 300},
]


def _write_json(path, doc):
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(doc, fh, ensure_ascii=False)


def _write_jsonl(path, rows):
    with open(path, "w", encoding="utf-8") as fh:
        fh.write("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows))


def _make(base, samples=None, results=None, images=True):
    """外のディレクトリ・一覧・画像・結果を作り、(ディレクトリ, 結果のパス) を返す。"""
    samples = SAMPLES if samples is None else samples
    results = RESULTS if results is None else results
    d = os.path.join(base, "outside")
    os.makedirs(d)
    _write_json(os.path.join(d, "samples.json"), {"samples": samples})
    if images:
        for s in samples:
            if isinstance(s, dict) and isinstance(s.get("id"), str):
                with open(os.path.join(d, s["id"] + ".png"), "wb") as fh:
                    fh.write(b"fake")
    rp = os.path.join(base, "results.jsonl")
    _write_jsonl(rp, results)
    return d, rp


def _run(func, argv):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = func(argv)
    return code, out.getvalue(), err.getvalue()


def _external(d, rp):
    return _run(external._main, ["external.py", d, rp] + META)


class External(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.tmp, True)

    def test_TC_114_external_dir_gives_the_same_record_rows(self):
        d, rp = _make(self.tmp)
        code, out, err = _external(d, rp)
        self.assertEqual(code, 0, err)
        mcode, mout, _ = _run(metrics._main, ["metrics.py", os.path.join(d, "samples.json"), rp] + META)
        self.assertEqual(mcode, 0)
        self.assertEqual(out, mout)
        first = [c.strip() for c in out.splitlines()[0].strip("|").split("|")]
        self.assertEqual(len(first), 11)
        self.assertEqual(first[:5], ["2099-01-01", "OS-A", "機種A", "モデルA", "0000abc"])
        self.assertEqual(len(out.splitlines()), 3)  # 全体と条件 2 つ

    def test_TC_114_repo_paths_are_refused_without_reading(self):
        os.makedirs(os.path.join(ROOT, "test-results"), exist_ok=True)
        inside = tempfile.mkdtemp(dir=os.path.join(ROOT, "test-results"))
        self.addCleanup(shutil.rmtree, inside, True)
        repo_file = os.path.join(ROOT, "app", "tool", "ocr_samples", "README.md")

        def refuse_open(*a, **k):
            raise AssertionError("開いてはいけない: %r" % (a[:1],))

        # (a) ディレクトリがレポジトリの中
        d_in, rp = _make(inside)
        with mock.patch.object(builtins, "open", refuse_open):
            code, out, _ = _external(d_in, rp)
        self.assertEqual((code, out), (1, ""))

        # (b) 結果の JSONL がレポジトリの中
        d, _ = _make(self.tmp)
        rp_in = os.path.join(inside, "results.jsonl")
        _write_jsonl(rp_in, RESULTS)
        with mock.patch.object(builtins, "open", refuse_open):
            code, out, _ = _external(d, rp_in)
        self.assertEqual((code, out), (1, ""))

        # (c) 一覧がレポジトリの中へのリンク
        os.makedirs(os.path.join(self.tmp, "c"))
        d2, rp2 = _make(os.path.join(self.tmp, "c"))
        os.remove(os.path.join(d2, "samples.json"))
        os.symlink(os.path.join(ROOT, "app", "tool", "ocr_samples", "samples.json"), os.path.join(d2, "samples.json"))
        with mock.patch.object(builtins, "open", refuse_open):
            code, out, _ = _external(d2, rp2)
        self.assertEqual((code, out), (1, ""))

        # (d) 画像がレポジトリの中へのリンク
        os.makedirs(os.path.join(self.tmp, "e"))
        d3, rp3 = _make(os.path.join(self.tmp, "e"))
        os.remove(os.path.join(d3, "a.png"))
        os.symlink(repo_file, os.path.join(d3, "a.png"))
        code, out, err = _external(d3, rp3)
        self.assertEqual((code, out), (1, ""))
        self.assertIn("レポジトリの中", err)

    def test_TC_114_bad_list_missing_image_and_duplicate_id_stop(self):
        def bad_list(mutate):
            samples = json.loads(json.dumps(SAMPLES))
            mutate(samples)
            return samples

        cases = {
            "鍵がない": bad_list(lambda s: s[0].pop("store")),
            "id に /": bad_list(lambda s: s[0].update(id="../a")),
            "id が空": bad_list(lambda s: s[0].update(id="")),
            "total が負": bad_list(lambda s: s[0].update(total=-1)),
            "total が真偽値": bad_list(lambda s: s[0].update(total=True)),
            "total が文字": bad_list(lambda s: s[0].update(total="1")),
            "id が重なる": bad_list(lambda s: s[1].update(id="a")),
            "一覧が空": [],
        }
        for name, samples in cases.items():
            base = tempfile.mkdtemp(dir=self.tmp)
            d, rp = _make(base, samples=samples)
            code, out, err = _external(d, rp)
            self.assertEqual((code, out), (1, ""), name)
            self.assertIn("一覧", err, name)

        # 一覧の形そのものが違う
        base = tempfile.mkdtemp(dir=self.tmp)
        d, rp = _make(base)
        _write_json(os.path.join(d, "samples.json"), [1, 2])
        self.assertEqual(_external(d, rp)[0], 1)

        # 画像がない
        base = tempfile.mkdtemp(dir=self.tmp)
        d, rp = _make(base)
        os.remove(os.path.join(d, "b.png"))
        code, out, err = _external(d, rp)
        self.assertEqual((code, out), (1, ""))
        self.assertIn("画像がない: b", err)

        # 同じ id の画像が 2 つ
        base = tempfile.mkdtemp(dir=self.tmp)
        d, rp = _make(base)
        with open(os.path.join(d, "a.jpg"), "wb") as fh:
            fh.write(b"fake")
        code, out, err = _external(d, rp)
        self.assertEqual((code, out), (1, ""))
        self.assertIn("2 つ以上", err)

        # 結果の id が重なる
        base = tempfile.mkdtemp(dir=self.tmp)
        d, rp = _make(base, results=RESULTS + RESULTS[:1])
        self.assertEqual(_external(d, rp)[0], 1)

        # 引数がない
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertNotEqual(external._main(["external.py", d, rp]), 0)

    def test_TC_114_missing_and_unknown_results_are_reported(self):
        base = tempfile.mkdtemp(dir=self.tmp)
        d, rp = _make(base, results=RESULTS[:2])  # c の結果がない
        code, out, err = _external(d, rp)
        self.assertEqual(code, 1)
        self.assertEqual(len(out.splitlines()), 3)  # 行は出す
        self.assertIn("結果にない id（誤りに数えた）: c", err)

        base = tempfile.mkdtemp(dir=self.tmp)
        extra = RESULTS + [{"id": "zz", "total": None, "date": None, "store": None, "ms": 1}]
        d, rp = _make(base, results=extra)
        code, out, err = _external(d, rp)
        self.assertEqual(code, 1)
        self.assertEqual(len(out.splitlines()), 3)
        self.assertIn("一覧にない id（数えなかった）: zz", err)

    def test_TC_114_writes_nothing_and_does_not_network(self):
        d, rp = _make(self.tmp)
        real_open = builtins.open
        writes = []

        def spy(file, mode="r", *a, **k):
            if any(c in str(mode) for c in "wax+"):
                writes.append((file, mode))
            return real_open(file, mode, *a, **k)

        before = sorted(os.listdir(d))
        with mock.patch.object(builtins, "open", spy):
            code, _, err = _external(d, rp)
        self.assertEqual(code, 0, err)
        self.assertEqual(writes, [])
        self.assertEqual(sorted(os.listdir(d)), before)

        banned = {"socket", "urllib", "http", "ftplib", "smtplib", "requests", "ssl", "subprocess", "telnetlib"}
        for name in ("external.py", "metrics.py", "normalize.py"):
            with open(os.path.join(HERE, "..", name), encoding="utf-8") as fh:
                tree = ast.parse(fh.read())
            for node in ast.walk(tree):
                mods = []
                if isinstance(node, ast.Import):
                    mods = [a.name for a in node.names]
                elif isinstance(node, ast.ImportFrom) and node.module:
                    mods = [node.module]
                for m in mods:
                    self.assertNotIn(m.split(".")[0], banned, "%s が %s を読み込む" % (name, m))
                if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
                    self.assertNotIn(node.func.id, ("__import__", "eval", "exec"), name)

    def test_TC_114_repo_has_no_real_images_or_answers(self):
        allowed = (
            os.path.join(ROOT, "app", "test_resources", "ocr") + os.sep,
            os.path.join(ROOT, "app", "ios", "Runner", "Assets.xcassets") + os.sep,
            os.path.join(ROOT, "app", "android", "app", "src", "main", "res") + os.sep,
            os.path.join(ROOT, ".ai", "design") + os.sep,  # [assumed] 画面のモックの画像
        )
        # .flutter-sdk と .pub-cache は prepare.sh が入れるもの（git の外）
        skip = {".git", "test-results", ".venv", "node_modules", ".secretary-build", ".flutter-sdk", ".pub-cache"}
        exts = (".png", ".jpg", ".jpeg", ".heic", ".webp", ".gif", ".tif", ".tiff", ".bmp")
        stray, lists = [], []
        for dirpath, dirnames, filenames in os.walk(ROOT):
            dirnames[:] = [x for x in dirnames if x not in skip]
            for fn in filenames:
                path = os.path.join(dirpath, fn)
                if fn.lower().endswith(exts) and not path.startswith(allowed):
                    stray.append(os.path.relpath(path, ROOT))
                if fn == "samples.json":
                    lists.append(os.path.relpath(path, ROOT))
        self.assertEqual(stray, [])
        self.assertEqual(lists, [os.path.join("app", "tool", "ocr_samples", "samples.json")])


if __name__ == "__main__":
    unittest.main()
