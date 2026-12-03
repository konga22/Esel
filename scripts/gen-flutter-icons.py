"""docs/design-system/icons/esel-*.svg 를 Flutter 코드(esel_icons.g.dart)로 바꾼다.

새 패키지(flutter_svg) 없이 그리려고 SVG 도형을 path 문자열로 모은다.
circle·rect는 path로 바꾸고, g의 fill·stroke는 자식에게 물려준다.
mask(체크 원 채움)는 흰 칸은 그대로, 검은 선은 knockout(지우기)으로 바꾼다.

사용법: python scripts/gen-flutter-icons.py
"""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "docs" / "design-system" / "icons"
OUT = ROOT / "flutter_app" / "lib" / "core" / "ui" / "esel_icons.g.dart"
NS = "{http://www.w3.org/2000/svg}"


def num(v):
    s = f"{float(v):.3f}".rstrip("0").rstrip(".")
    return s if s not in ("-0", "") else "0"


def circle_d(a):
    cx, cy, r = float(a["cx"]), float(a["cy"]), float(a["r"])
    return (f"M{num(cx - r)} {num(cy)}a{num(r)} {num(r)} 0 1 0 {num(2 * r)} 0"
            f"a{num(r)} {num(r)} 0 1 0 {num(-2 * r)} 0z")


def rect_d(a):
    x, y = float(a.get("x", 0)), float(a.get("y", 0))
    w, h = float(a["width"]), float(a["height"])
    rx = float(a.get("rx", 0))
    if rx <= 0:
        return f"M{num(x)} {num(y)}h{num(w)}v{num(h)}h{num(-w)}z"
    r = num(rx)
    return (f"M{num(x + rx)} {num(y)}h{num(w - 2 * rx)}a{r} {r} 0 0 1 {r} {r}"
            f"v{num(h - 2 * rx)}a{r} {r} 0 0 1 -{r} {r}h{num(-(w - 2 * rx))}"
            f"a{r} {r} 0 0 1 -{r} -{r}v{num(-(h - 2 * rx))}a{r} {r} 0 0 1 {r} -{r}z")


def shape_d(el):
    tag = el.tag.replace(NS, "")
    if tag == "path":
        return re.sub(r"\s+", " ", el.attrib["d"]).strip()
    if tag == "circle":
        return circle_d(el.attrib)
    if tag == "rect":
        return rect_d(el.attrib)
    return None


def walk(el, inherited, out, masks):
    attrs = dict(inherited)
    for k in ("fill", "stroke", "stroke-width", "fill-rule"):
        if k in el.attrib:
            attrs[k] = el.attrib[k]
    tag = el.tag.replace(NS, "")
    if tag in ("defs", "mask"):
        return
    d = shape_d(el)
    if d is not None:
        mask_ref = el.attrib.get("mask")
        out.append(make_shape(d, attrs))
        if mask_ref:
            mid = re.search(r"#(\w+)", mask_ref).group(1)
            for child in masks.get(mid, []):
                cattrs = {k: child.attrib.get(k) for k in ("fill", "stroke", "stroke-width")}
                if cattrs.get("stroke") in ("#000", "#000000"):
                    out.append(make_shape(shape_d(child), {"stroke": "x", "stroke-width": cattrs["stroke-width"], "fill": "none"}, knockout=True))
        return
    for child in el:
        walk(child, attrs, out, masks)


def make_shape(d, attrs, knockout=False):
    fill = attrs.get("fill", "currentColor") not in ("none",)
    stroke = attrs.get("stroke", "none") not in ("none",)
    sw = float(attrs.get("stroke-width", 1.75)) if stroke else 0
    even = attrs.get("fill-rule") == "evenodd"
    return (d, fill, sw, even, knockout)


def camel(name):
    parts = name.removeprefix("esel-").split("-")
    return parts[0] + "".join(p.title() for p in parts[1:])


def main():
    rows = []
    for svg in sorted(SRC.glob("esel-*.svg")):
        root = ET.parse(svg).getroot()
        masks = {m.attrib["id"]: list(m) for m in root.iter(NS + "mask")}
        shapes = []
        walk(root, {}, shapes, masks)
        rows.append((camel(svg.stem), svg.stem, shapes))

    lines = [
        "// 생성 파일. 고치지 말 것. scripts/gen-flutter-icons.py가 docs/design-system/icons에서 만든다.",
        "import 'esel_icon.dart';",
        "",
        "/// Esel 아이콘 59개(2026-12-03 직접 그림). 24 격자, 1.75 선, 둥근 끝.",
        "abstract final class EselIcons {",
    ]
    for name, stem, shapes in rows:
        parts = []
        for d, fill, sw, even, knock in shapes:
            args = [f"'{d}'"]
            if fill:
                args.append("fill: true")
            if sw:
                args.append(f"stroke: {num(sw)}")
            if even:
                args.append("evenOdd: true")
            if knock:
                args.append("knockout: true")
            parts.append(f"EselIconShape({', '.join(args)})")
        lines.append(f"  /// {stem}.svg")
        lines.append(f"  static const {name} = EselIconData([{', '.join(parts)}]);")
    lines.append("}")
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{len(rows)} icons -> {OUT}")


if __name__ == "__main__":
    sys.exit(main())
