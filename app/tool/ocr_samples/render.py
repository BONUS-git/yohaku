"""samples.json から画像を描く（開発機だけで動かす。Pillow と Noto Sans JP が要る）。

準備: sh scripts/prepare.sh ocr-samples
使い方: .venv/bin/python app/tool/ocr_samples/render.py

描くのは `app/test_resources/ocr/<id>.png` と、描いた行の `lines.json`。劣化は sample の seed から決まるので、
同じ入力なら同じ画像になる（Pillow の版が変わると画素は少し変わりうる）。
check.sh（ネットワークなし）はこのファイルを動かさない。描いた画像を点検するだけ（validate.py）。
"""
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from lines import build_lines  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT_DIR = os.path.join(ROOT, "app", "test_resources", "ocr")
FONT_DIR = os.path.join(HERE, ".fonts")

NOTICE = """# OCR の計測の画像

`app/tool/ocr_samples/render.py` が `samples.json` から描いた画像（`<id>.png`）と、描いた行（`lines.json`）。
値はすべて作り物で、実在の店・人・団体・個人の情報はない（出どころ `synthetic`・許可 `CC0-1.0`）。
描き直し方は `app/tool/ocr_samples/README.md`。

フォント: Noto Sans CJK JP（SIL Open Font License 1.1。https://openfontlicense.org/ ）。
フォントの本体はコミットしない。
"""


def _font(doc, size):
    from PIL import ImageFont

    path = os.path.join(FONT_DIR, doc["font"]["file"])
    if not os.path.exists(path):
        raise SystemExit("フォントがない: %s（sh scripts/prepare.sh ocr-samples）" % os.path.relpath(path, ROOT))
    return ImageFont.truetype(path, size)


def _draw_base(sample, rows, doc):
    from PIL import Image, ImageDraw

    screenshot = sample["kind"] == "screenshot"
    size = 30 if screenshot else 26
    font = _font(doc, size)
    width = 720 if screenshot else 480
    line_h = int(size * 1.6)
    height = line_h * (len(rows) + 2)
    bg = (250, 250, 250) if screenshot else (244, 242, 236)
    img = Image.new("RGB", (width, height), bg)
    draw = ImageDraw.Draw(img)
    for i, text in enumerate(rows):
        draw.text((28, line_h // 2 + i * line_h), text, font=font, fill=(25, 25, 25))
    return img


def _degrade(img, condition, rng):
    from PIL import Image, ImageChops, ImageEnhance, ImageFilter

    bg = img.getpixel((2, 2))
    if condition == "tilt":
        angle = rng.choice([-5, -3, 3, 5]) + rng.uniform(-0.5, 0.5)
        img = img.rotate(angle, expand=True, resample=Image.BICUBIC, fillcolor=bg)
    elif condition == "blur":
        img = img.filter(ImageFilter.GaussianBlur(rng.uniform(1.2, 2.0)))
    elif condition == "uneven":
        w, h = img.size
        grad = Image.linear_gradient("L").resize((w, h))
        if rng.random() < 0.5:
            grad = grad.rotate(90, expand=True).resize((w, h))
        grad = grad.point(lambda v: 150 + v * 105 // 255)
        shade = Image.merge("RGB", (grad, grad, grad))
        img = ImageChops.multiply(img, shade)
    elif condition == "faded":
        img = ImageEnhance.Contrast(img).enhance(rng.uniform(0.35, 0.5))
        img = ImageEnhance.Brightness(img).enhance(1.15)
        img = img.filter(ImageFilter.GaussianBlur(0.6))
    elif condition == "wrinkle":
        w, h = img.size
        shade = Image.new("L", (w, h), 255)
        px = shade.load()
        folds = [(rng.uniform(0.1, 0.9) * h, rng.uniform(10, 24)) for _ in range(4)]
        slope = rng.uniform(-0.15, 0.15)
        for x in range(w):
            for y in range(h):
                v = 255
                for cy, half in folds:
                    d = abs(y - (cy + slope * x))
                    if d < half:
                        v = min(v, int(185 + 70 * d / half))
                px[x, y] = v
        img = ImageChops.multiply(img, Image.merge("RGB", (shade, shade, shade)))
        img = img.rotate(rng.uniform(-1.5, 1.5), expand=True, resample=Image.BICUBIC, fillcolor=bg)
    return img


def main():
    try:
        import PIL  # noqa: F401
    except ImportError:
        raise SystemExit("Pillow がない（sh scripts/prepare.sh ocr-samples）")
    with open(os.path.join(HERE, "samples.json"), encoding="utf-8") as fh:
        doc = json.load(fh)
    os.makedirs(OUT_DIR, exist_ok=True)
    saved = {}
    for sample in doc["samples"]:
        rows = build_lines(sample)
        saved[sample["id"]] = rows
        rng = random.Random(sample["seed"])
        img = _draw_base(sample, rows, doc)
        img = _degrade(img, sample["condition"], rng)
        img.save(os.path.join(OUT_DIR, sample["id"] + ".png"), optimize=True)
    with open(os.path.join(OUT_DIR, "lines.json"), "w", encoding="utf-8") as fh:
        json.dump(saved, fh, ensure_ascii=False, indent=1, sort_keys=True)
        fh.write("\n")
    with open(os.path.join(OUT_DIR, "README.md"), "w", encoding="utf-8") as fh:
        fh.write(NOTICE)
    print("render: %d 枚を %s に描いた" % (len(saved), os.path.relpath(OUT_DIR, ROOT)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
