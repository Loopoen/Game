#!/usr/bin/env python3
"""
Tach mot anh nhieu do vat (nen trang) thanh tung sprite PNG nen trong suot.

Cach lam:
  1. Tim vung "gan trang" (nen) bang flood-fill tu vien anh -> chi xoa phong
     lien thong voi mep, giu lai cac mang trang BEN TRONG vat (chen, giay...).
  2. Xoa BO'NG xam da nen (mang trung tinh ~(183,183,183) phang, ke ca phan
     bi vat che khuat) va cac MANG TRANG bi kin (khe thanh go, o cham tro,
     vong quai am...) - nhan dien theo mau trung tinh + do phang.
  3. Gom cac manh roi (chen, den, vat dung tren ban...) thanh 1 do vat bang
     cach gian no (dilation) roi dan nhan connected-component.
  4. Cat tung hop bao, khu vien trang con sot lai (unmultiply), xuat PNG RGBA.
  5. Xuat them 1 ban toan anh da xoa phong + 1 bang preview.

Dung:
  python3 tools/split_sprites.py <anh_vao> <thu_muc_ra> [--names a,b,c]
                                 [--keep-shadow] [--debug]
"""

import argparse
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as ndi

WHITE_T = 246      # min(RGB) >= nguong nay duoc coi la "nen trang"
GROUP_R = 9        # ban kinh gian no de gom manh roi thanh 1 do vat
MIN_AREA = 900     # bo qua nhung manh qua nho (nhieu, hat bui webp)
PAD = 6            # le them quanh moi sprite

ST8 = np.ones((3, 3), bool)

# --- bong xam da nen: mau trung tinh ~(183,183,183)
NEUTRAL_TOL = 8        # max-min kenh <= nguong nay = mau trung tinh (xam)
SHADOW_GRAY = 183
SHADOW_LO = 170        # day chinh cua mang bong
SHADOW_HI = 194
SHADOW_FLAT_LO = 176   # phan "phang" dung de do ty le
SHADOW_FLAT_HI = 192
SHADOW_MIN = 80        # dien tich toi thieu cua 1 mang bong
SHADOW_FLAT_FRAC = 0.45  # ty le pixel phang toi thieu (loai vat lam bang da/xam)

# --- mang trang bi kin trong vat (khe ho, o cham tro...)
WHITE_MIN = 100        # dien tich toi thieu de coi la nen bi kin
WHITE_RIM_LO = 196     # vien sang giua bong va nen trang -> xoa luon

# --- vien khu rang cua con sot o ria sprite
SOFT_LO = 150          # duoi nguong nay coi la net ve dac, khong dung toi
SOFT_CONTRAST = 25     # phai sang hon pixel dac canh do it nhat chung nay
SOFT_REF_HI = 190      # mau "dac" dung lam moc unmultiply (chan tren)
MIN_SPEC = 16          # hat nhieu (px) duoi nguong nay -> bo han


def load_rgb(path):
    im = Image.open(path)
    im = im.convert("RGB")
    return im


def background_mask(rgb):
    """True o cac pixel nen trang noi voi mep anh."""
    near_white = rgb.min(axis=2) >= WHITE_T
    lab, n = ndi.label(near_white)
    if n == 0:
        return np.zeros(rgb.shape[:2], bool)
    border = np.concatenate([
        lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1],
    ])
    border_ids = set(int(v) for v in np.unique(border) if v != 0)
    if not border_ids:
        return np.zeros(rgb.shape[:2], bool)
    return np.isin(lab, list(border_ids))


def extras_mask(rgb, bg):
    """Mang BONG xam + mang TRANG bi kin -> cung coi la nen.

    Bong: cac mang mau trung tinh gan (183,183,183) va phang - dung do phang
    de khong xoa nham cac vat lam bang da (ghe dau da co mau xam dam + van).
    Trang bi kin: mang trang tinh khong noi voi mep anh (khe thanh go, o cham
    tro, long quai am...) - chi xoa khi du to, tranh xoa diem sang tren do su.
    """
    fg = ~bg
    mn = rgb.min(axis=2)
    mx = rgb.max(axis=2)
    neutral = (mx - mn) <= NEUTRAL_TOL
    out = np.zeros(bg.shape, bool)

    # 1) mang bong xam
    cand = fg & neutral & (mn >= SHADOW_LO) & (mn <= SHADOW_HI)
    lab, n = ndi.label(cand, ST8)
    if n:
        areas = np.bincount(lab.ravel(), minlength=n + 1)
        flat = (fg & neutral & (mn >= SHADOW_FLAT_LO) & (mn <= SHADOW_FLAT_HI))
        flat_n = np.bincount(lab[flat], minlength=n + 1)
        keep = [i for i in range(1, n + 1)
                if areas[i] >= SHADOW_MIN
                and flat_n[i] >= SHADOW_FLAT_FRAC * areas[i]]
        shadow = np.isin(lab, keep)
    else:
        shadow = np.zeros(bg.shape, bool)

    # 2) vien sang giua mang bong vua xoa va nen trang
    rim = (ndi.binary_dilation(shadow, ST8, 1) & ~shadow & fg & neutral
           & (mn >= WHITE_RIM_LO)
           & (mn > SHADOW_HI))
    shadow |= rim
    out |= shadow

    # 3) mang trang bi kin (bg da la phan trang noi voi mep; con lai la bi kin)
    white = fg & neutral & (mn >= WHITE_T)
    labw, nw = ndi.label(white, ST8)
    if nw:
        areasw = np.bincount(labw.ravel(), minlength=nw + 1)
        keepw = [i for i in range(1, nw + 1) if areasw[i] >= WHITE_MIN]
        out |= np.isin(labw, keepw)
    return out, int(shadow.sum())


def find_objects(fg, group_r=GROUP_R, min_area=MIN_AREA):
    """Gom cac manh foreground thanh cac do vat, tra ve list bbox."""
    st = ndi.generate_binary_structure(2, 2)
    grown = ndi.binary_dilation(fg, structure=st, iterations=group_r)
    lab, n = ndi.label(grown, structure=st)

    boxes = []
    for i in range(1, n + 1):
        mask_i = (lab == i) & fg          # chi tinh pixel that cua vat
        area = int(mask_i.sum())
        if area < min_area:
            continue
        ys, xs = np.nonzero(mask_i)
        boxes.append({
            "x0": int(xs.min()), "y0": int(ys.min()),
            "x1": int(xs.max()) + 1, "y1": int(ys.max()) + 1,
            "area": area,
        })

    # sap xep doc -> ngang, gom thanh tung "hang" theo tam y
    boxes.sort(key=lambda b: (b["y0"] + b["y1"]) / 2)
    rows = []
    for b in boxes:
        cy = (b["y0"] + b["y1"]) / 2
        if rows and abs(cy - rows[-1]["cy"]) < 120:
            rows[-1]["items"].append(b)
            rows[-1]["cy"] = np.mean([(i["y0"] + i["y1"]) / 2 for i in rows[-1]["items"]])
        else:
            rows.append({"cy": cy, "items": [b]})
    ordered = []
    for row in rows:
        ordered.extend(sorted(row["items"], key=lambda b: b["x0"]))
    return ordered


def cut_sprite(rgb, bg, box, pad=PAD):
    """Cat 1 sprite, tra ve mang RGBA da xoa phong + khu vien trang."""
    h, w = rgb.shape[:2]
    x0 = max(0, box["x0"] - pad)
    y0 = max(0, box["y0"] - pad)
    x1 = min(w, box["x1"] + pad)
    y1 = min(h, box["y1"] + pad)

    sub = rgb[y0:y1, x0:x1].astype(np.float32)
    bg_sub = bg[y0:y1, x0:x1]

    alpha = np.where(bg_sub, 0.0, 1.0).astype(np.float32)

    # Vien con sot: pixel canh nen (nen trang hoac vung bong vua xoa) ma sang
    # hon han net ve dac ngay canh -> la diem khu rang cua, cho alpha mem roi
    # unmultiply theo mau nen that (trang 255 hoac xam ~183 cua bong).
    near = ndi.binary_dilation(bg_sub, iterations=2) & ~bg_sub
    mn = sub.min(axis=2)
    mnd = ndi.minimum_filter(mn, size=5)       # mau dac (toi nhat) canh do
    soft = near & (mn >= SOFT_LO) & ((mn - mnd) >= SOFT_CONTRAST)
    ref = np.clip(mnd, 0.0, SOFT_REF_HI)
    a_soft = np.clip((255.0 - mn) / np.maximum(255.0 - ref, 1.0), 0.0, 1.0)
    alpha = np.where(soft, np.minimum(alpha, a_soft), alpha)

    safe = np.maximum(alpha, 1e-3)[..., None]
    color = (sub - 255.0 * (1.0 - safe)) / safe
    color = np.clip(color, 0.0, 255.0)

    out = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
    out[..., :3] = color.astype(np.uint8)
    out[..., 3] = (alpha * 255.0).round().astype(np.uint8)

    # bo cac hat nhieu ly ti roi rac trong vung da xoa
    lab, n = ndi.label(out[..., 3] > 8, ST8)
    if n:
        areas = np.bincount(lab.ravel(), minlength=n + 1)
        keep = np.isin(lab, np.nonzero(areas >= MIN_SPEC)[0].tolist())
        out[..., 3] = np.where(keep | (lab == 0), out[..., 3], 0)

    # cat bot vien trong suot thua (do dilation/pad)
    a = out[..., 3]
    ys, xs = np.nonzero(a > 2)
    if len(ys):
        out = out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return out


def make_sheet(sprites, cols=None, scale=0.55, bg=(240, 240, 240, 255)):
    """Bang preview cac sprite xep luoi."""
    if not sprites:
        return None
    cols = cols or min(4, len(sprites))
    thumbs = []
    for sp in sprites:
        im = Image.fromarray(sp)
        im = im.resize((max(1, int(im.width * scale)), max(1, int(im.height * scale))),
                       Image.LANCZOS)
        thumbs.append(im)
    cw = max(t.width for t in thumbs)
    ch = max(t.height for t in thumbs)
    rows = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cw + 20, rows * ch + 20), bg)
    for i, t in enumerate(thumbs):
        r, c = divmod(i, cols)
        sheet.alpha_composite(t, (10 + c * cw + (cw - t.width) // 2,
                                  10 + r * ch + (ch - t.height) // 2))
    return sheet


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("outdir")
    ap.add_argument("--names", default="", help="ten file, cach nhau bang dau phay")
    ap.add_argument("--prefix", default="")
    ap.add_argument("--keep-shadow", action="store_true",
                    help="giu lai bong xam + mang trang bi kin (mac dinh la xoa)")
    ap.add_argument("--debug", action="store_true")
    args = ap.parse_args()

    rgb = np.array(load_rgb(args.src))
    bg = background_mask(rgb)
    if not args.keep_shadow:
        extra, n_shadow = extras_mask(rgb, bg)
        bg |= extra
        print(f"da xoa {n_shadow} px bong xam + {int(extra.sum()) - n_shadow} px mang bi kin")
    boxes = find_objects(~bg)

    names = [n.strip() for n in args.names.split(",") if n.strip()]
    os.makedirs(args.outdir, exist_ok=True)

    info = []
    sprites = []
    for idx, box in enumerate(boxes, start=1):
        spr = cut_sprite(rgb, bg, box)
        if spr.size == 0 or spr[..., 3].max() == 0:
            continue
        name = names[idx - 1] if idx - 1 < len(names) else f"item_{idx:02d}"
        fname = f"{args.prefix}{idx:02d}_{name}.png" if not name[:2].isdigit() else f"{name}.png"
        Image.fromarray(spr).save(os.path.join(args.outdir, fname))
        sprites.append(spr)
        info.append({
            "file": fname, "w": int(spr.shape[1]), "h": int(spr.shape[0]),
            "bbox": [box["x0"], box["y0"], box["x1"], box["y1"]], "area": box["area"],
        })

    # ban toan anh da xoa phong
    h, w = rgb.shape[:2]
    full = np.zeros((h, w, 4), np.uint8)
    full[..., :3] = rgb
    full[..., 3] = np.where(bg, 0, 255)
    Image.fromarray(full).save(os.path.join(args.outdir, "background_removed.png"))

    sheet = make_sheet(sprites)
    if sheet:
        sheet.save(os.path.join(args.outdir, f"sprite_sheet_{len(sprites)}_furniture.png"))

    if args.debug:
        dbg = Image.open(args.src).convert("RGB")
        d = ImageDraw.Draw(dbg)
        for i, b in enumerate(boxes, start=1):
            d.rectangle([b["x0"] - 2, b["y0"] - 2, b["x1"] + 2, b["y1"] + 2],
                        outline=(255, 0, 0), width=3)
            d.text((b["x0"] + 6, b["y0"] + 4), str(i), fill=(255, 0, 0))
        dbg.save(os.path.join(args.outdir, "_debug_boxes.png"))

    with open(os.path.join(args.outdir, "sprites.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, ensure_ascii=False, indent=2)

    print(f"{len(info)} sprite -> {args.outdir}")
    for it in info:
        print(f'  {it["file"]:34s} {it["w"]:4d}x{it["h"]:<4d} bbox={it["bbox"]}')


if __name__ == "__main__":
    sys.exit(main())
