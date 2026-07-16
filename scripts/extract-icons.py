"""Extract the small vector icons from the licensed LitM template PDF.

Each icon on the reference page 6 ("Tags and Icons" row + the sidebar
"Icons Legend") is custom vector art drawn straight onto the parchment. We
render each icon's region at high resolution and key the parchment background
out to transparency (distance-from-parchment-colour), producing clean PNGs.

Output goes to assets/icons/ which is gitignored -- these are the user's own
licensed assets and are never committed.

Usage:
    python scripts/extract-icons.py [path-to-licensed.pdf]
"""

from __future__ import annotations

import sys
from pathlib import Path

import fitz  # PyMuPDF
import numpy as np
from PIL import Image
from scipy import ndimage

SRC = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("references/LitM Templates v4.pdf")
OUT = Path("assets/icons")
PAGE_INDEX = 5  # page 6, zero-indexed
SCALE = 14.0  # ~1000 DPI so 16pt icons render crisp

# Icon name -> region on the page in PDF points (x0, y0, x1, y1).
# Boxes were located from the page's vector-drawing bounding boxes.
ICONS: dict[str, tuple[float, float, float, float]] = {
    # main column -- inline tag badge. It sits on the "limit" marker, so it is
    # isolated by its red silhouette (isolate_red_badge) rather than parchment
    # keying; the box is padded to hold the whole shield (point + side lobes).
    "limit-badge": (196.5, 588.0, 210.6, 606.6),
    # main column -- "Success / Consequence" row
    "success": (50.5, 607.5, 68.5, 624.8),
    "success-consequence": (112.5, 607.5, 130.0, 624.8),
    "consequence": (251.5, 607.5, 269.0, 624.8),
    # main column -- "Backpack / Scratch" row
    "backpack": (50.5, 627.5, 64.0, 642.5),
    "scratch": (116.5, 626.5, 131.0, 643.0),
    # main column -- "Origin / Adventure / Greatness" row
    "origin": (50.0, 644.0, 63.0, 661.5),
    "adventure": (99.5, 646.5, 114.5, 660.5),
    "greatness": (171.0, 647.0, 186.0, 660.5),
    # main column -- dice row (extract as one strip)
    "dice": (50.5, 662.5, 115.0, 677.0),
    # sidebar "Icons Legend"
    "skippable": (402.5, 305.0, 417.5, 322.5),
    "solo-coop": (402.0, 365.0, 414.0, 390.0),
    "core-revelation": (402.5, 419.5, 417.5, 440.0),
    "lore-revelation": (401.0, 469.0, 418.0, 491.5),
}

# Keying thresholds (RGB distance, 0-255). Below LO -> fully transparent
# (parchment + its texture); above HI -> fully opaque (icon); between -> soft
# anti-aliased edge.
LO = 30.0
HI = 72.0


def key_out_parchment(pix: fitz.Pixmap) -> Image.Image:
    arr = np.frombuffer(pix.samples, dtype=np.uint8)
    arr = arr.reshape(pix.height, pix.width, pix.n).astype(np.float32)
    rgb = arr[..., :3]

    # Parchment colour = median of a thin border frame around the crop.
    b = max(2, pix.width // 20)
    frame = np.concatenate([
        rgb[:b].reshape(-1, 3),
        rgb[-b:].reshape(-1, 3),
        rgb[:, :b].reshape(-1, 3),
        rgb[:, -b:].reshape(-1, 3),
    ])
    parch = np.median(frame, axis=0)

    dist = np.sqrt(((rgb - parch) ** 2).sum(axis=-1))
    alpha = np.clip((dist - LO) / (HI - LO), 0.0, 1.0)
    alpha[dist < LO] = 0.0

    out = np.dstack([rgb, alpha * 255.0]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def isolate_red_badge(pix: fitz.Pixmap) -> Image.Image:
    """Isolate the solid-red "limit" shield from parchment + marker background.

    The badge sits on the "limit" tag's coloured marker, so plain parchment
    keying would leave a pink halo. Instead we keep the saturated-red
    silhouette, fill its interior (recovering the enclosed numeral), and drop
    everything border-connected (parchment, the marker, and neighbouring glyphs).
    """
    arr = np.frombuffer(pix.samples, dtype=np.uint8)
    arr = arr.reshape(pix.height, pix.width, pix.n).astype(int)
    rgb = arr[..., :3]
    redness = rgb[..., 0] - rgb[..., 2]

    core = redness > 85
    core = ndimage.binary_opening(core, iterations=1)
    labels, n = ndimage.label(core)
    if n > 1:  # keep only the largest red blob (the shield)
        sizes = ndimage.sum(np.ones_like(labels), labels, range(1, n + 1))
        core = labels == (int(np.argmax(sizes)) + 1)
    shield = ndimage.binary_dilation(ndimage.binary_fill_holes(core), iterations=1)

    alpha = ndimage.gaussian_filter(shield * 255.0, sigma=0.8)
    out = np.dstack([rgb, np.clip(alpha, 0.0, 255.0)]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def main() -> None:
    if not SRC.exists():
        raise SystemExit(f"Licensed PDF not found: {SRC}")
    OUT.mkdir(parents=True, exist_ok=True)

    doc = fitz.open(SRC)
    page = doc[PAGE_INDEX]
    mat = fitz.Matrix(SCALE, SCALE)

    for name, box in ICONS.items():
        clip = fitz.Rect(*box)
        pix = page.get_pixmap(matrix=mat, clip=clip, alpha=False)
        img = isolate_red_badge(pix) if name == "limit-badge" else key_out_parchment(pix)
        # Trim fully-transparent margins so the glyph sits tight in its box.
        bbox = img.getbbox()
        if bbox:
            img = img.crop(bbox)
        img.save(OUT / f"{name}.png")
        print(f"saved {name:20s} {img.width}x{img.height}")

    # Cream variants of the might glyphs, for the coloured theme badges and kit
    # headers (a light glyph reads best on a filled might-colour disc / bar).
    for name in ("origin", "adventure", "greatness"):
        src = OUT / f"{name}.png"
        if src.exists():
            a = np.array(Image.open(src).convert("RGBA"))
            a[..., 0], a[..., 1], a[..., 2] = 240, 236, 226  # cream, keep alpha
            Image.fromarray(a, "RGBA").save(OUT / f"{name}-light.png")
            print(f"saved {name}-light")

    # Might-COLOUR variants (green / red / purple = the might colours), for the page-16
    # story-theme header glyph which sits on the parchment (no bar), so it reads as the
    # might colour rather than cream.
    might_rgb = {"origin": (77, 128, 97), "adventure": (125, 60, 61), "greatness": (92, 92, 146)}
    for name, (r, g, b) in might_rgb.items():
        src = OUT / f"{name}.png"
        if src.exists():
            a = np.array(Image.open(src).convert("RGBA"))
            a[..., 0], a[..., 1], a[..., 2] = r, g, b  # might colour, keep alpha
            Image.fromarray(a, "RGBA").save(OUT / f"{name}-color.png")
            print(f"saved {name}-color")

    # Split the six-face dice strip into individual faces die-1 .. die-6, so a
    # single die result can be dropped inline anywhere (icon("die-3")).
    dice_path = OUT / "dice.png"
    if dice_path.exists():
        strip = Image.open(dice_path).convert("RGBA")
        alpha = np.asarray(strip)[:, :, 3].astype(int)
        cols = alpha.sum(axis=0) > alpha.sum(axis=0).max() * 0.03
        runs, x = [], 0
        while x < len(cols):
            if cols[x]:
                x0 = x
                while x < len(cols) and cols[x]:
                    x += 1
                runs.append((x0, x))
            else:
                x += 1
        rows = np.where(alpha.sum(axis=1) > alpha.sum(axis=1).max() * 0.03)[0]
        y0, y1, pad = int(rows[0]), int(rows[-1]) + 1, 2
        for i, (x0, x1) in enumerate(runs, start=1):
            face = strip.crop((max(0, x0 - pad), max(0, y0 - pad),
                               min(strip.width, x1 + pad), min(strip.height, y1 + pad)))
            face.save(OUT / f"die-{i}.png")
        print(f"saved die-1..die-{len(runs)} (split from dice strip)")

    # Page 23 (Challenge) inline art: the secret torch and the countdown-limit
    # arrow (keyed off parchment), plus a NUMBERLESS limit shield (isolate the
    # red silhouette + fill the numeral hole) -- the tier numeral is drawn in
    # Typst so one shield serves any tier.
    page23 = doc[22]
    for nm, bx in {"secret-torch": (70, 676, 78, 692), "countdown-limit": (54, 512, 66, 527)}.items():
        pix = page23.get_pixmap(matrix=mat, clip=fitz.Rect(*bx), alpha=False)
        img = key_out_parchment(pix)
        bb = img.getbbox()
        if bb:
            img = img.crop(bb)
        img.save(OUT / f"{nm}.png")
        print(f"saved {nm:20s} {img.width}x{img.height}")
    pix = page23.get_pixmap(matrix=mat, clip=fitz.Rect(116, 480, 132, 498), alpha=False)
    shield = isolate_red_badge(pix)
    sa = np.array(shield)  # flatten to the flat shield red (numeral drawn in Typst)
    op = sa[..., 3] > 0
    sa[op, 0], sa[op, 1], sa[op, 2] = 0xA1, 0x3E, 0x29
    sa[~op] = 0
    shield = Image.fromarray(sa, "RGBA")
    bb = shield.getbbox()
    if bb:
        shield = shield.crop(bb)
    shield.save(OUT / "limit-shield.png")
    print(f"saved {'limit-shield':20s} {shield.width}x{shield.height}")

    # Page 23 section separators (thin hand-drawn flourishes flanking the section
    # headers) + the cross-bottony dingbats after the challenge name -- all keyed
    # off parchment. The short flourish is mirrored in Typst for the right side;
    # the wide one trails the "Threats & Consequences" header.
    # A SINGLE cross-bottony dingbat -- the difficulty mark after the challenge
    # name. It is a vector glyph on the parchment; key it off the parchment. The
    # challenge() block repeats it once per difficulty step (configurable).
    pix = page23.get_pixmap(matrix=mat, clip=fitz.Rect(385, 373, 400, 391), alpha=False)
    img = key_out_parchment(pix)
    bb = img.getbbox()
    if bb:
        img = img.crop(bb)
    img.save(OUT / "challenge-cross.png")
    print(f"saved {'challenge-cross':20s} {img.width}x{img.height}")

    # The section / threats / action separator RULES are EMBEDDED images in the
    # PDF (RGB + a soft-mask alpha), NOT vector art -- extract them directly so the
    # hand-drawn flourish and full line weight survive (keying thinned them and my
    # earlier wide crop clipped the flourish). Found by placement so a moved xref
    # still resolves.
    def _img_at(page, bbox, tol=4.0):
        for im in page.get_image_info(xrefs=True):
            b = im["bbox"]
            if all(abs(b[i] - bbox[i]) < tol for i in range(4)):
                return im["xref"]
        return None

    for nm, bbox in {
        "section-rule": (48, 470, 92, 474),
        "section-rule-wide": (318, 422, 432, 425),
        "action-rule": (208, 483, 383, 487),
    }.items():
        xref = _img_at(page23, bbox)
        if xref is None:
            print(f"  !! no embedded image at {bbox} for {nm}")
            continue
        info = doc.extract_image(xref)
        pm = fitz.Pixmap(doc, xref)
        if info.get("smask"):
            pm = fitz.Pixmap(pm, fitz.Pixmap(doc, info["smask"]))
        pm.save(str(OUT / f"{nm}.png"))
        print(f"saved {nm:20s} {pm.width}x{pm.height} (embedded xref {xref})")

    # Challenge art frame: a hand-drawn GOLD (#8a784b) organic frame -- full left +
    # right + bottom sides with short top-corner marks -- baked into the art texture
    # (no separate asset). It overlaps the creature, so key the gold but keep only
    # the edge bands + top corners (the creature sits in the centre).
    fsc = 6
    fp = page23.get_pixmap(matrix=fitz.Matrix(fsc, fsc), clip=fitz.Rect(48, 100, 560, 356))
    fa = np.frombuffer(fp.samples, np.uint8).reshape(fp.height, fp.width, 3).astype(int)
    fmask = np.sqrt(((fa - np.array([138, 120, 75])) ** 2).sum(2)) < 48
    fh, fw = fmask.shape
    xs = np.arange(fw)[None, :]
    ys = np.arange(fh)[:, None]
    band = int(26 * fsc)
    tcy = int(46 * fsc)
    tcx = int(78 * fsc)
    keep = (xs < band) | (xs > fw - band) | (ys > fh - band) | ((ys < tcy) & ((xs < tcx) | (xs > fw - tcx)))
    fmask = fmask & keep
    fout = np.zeros((fh, fw, 4), np.uint8)
    fout[fmask] = (0x8A, 0x78, 0x4B, 255)
    Image.fromarray(fout, "RGBA").save(OUT / "challenge-frame.png")
    print(f"saved {'challenge-frame':20s} {fw}x{fh}")

    # White column divider between the challenge's side and main columns -- a
    # hand-painted vertical stroke. It is white-on-off-white, so it is keyed by
    # BRIGHTNESS over the parchment (not colour distance) and re-coloured pure white.
    pix = page23.get_pixmap(matrix=mat, clip=fitz.Rect(190, 424, 200, 612), alpha=False)
    a = np.frombuffer(pix.samples, np.uint8).reshape(pix.height, pix.width, 3).astype(float)
    bright = a.mean(axis=2)
    parch = float(np.median(bright))
    alpha = np.clip((bright - (parch + 9)) / (255 - (parch + 9)), 0.0, 1.0)
    div = np.dstack([np.full((pix.height, pix.width, 3), 255.0), alpha * 255]).astype(np.uint8)
    div = Image.fromarray(div, "RGBA")
    bb = div.getbbox()
    if bb:
        div = div.crop(bb)
    div.save(OUT / "column-divider.png")
    print(f"saved {'column-divider':20s} {div.width}x{div.height}")

    # Page 24 middle divider between the two stacked challenges: an organic
    # hand-painted horizontal rule (VECTOR fill #b8ab96, ~510pt wide, ~4pt thick),
    # NOT a straight line. Render and key off parchment. Because it is thin and
    # full-width, sample the parchment from the TOP/BOTTOM padding rows only -- a
    # full border frame (key_out_parchment) would eat the rule's own ink.
    page24 = doc[23]
    pix = page24.get_pixmap(matrix=mat, clip=fitz.Rect(49.0, 382.0, 561.0, 391.5), alpha=False)
    a = np.frombuffer(pix.samples, np.uint8).reshape(pix.height, pix.width, 3).astype(np.float32)
    prow = max(2, int(1.0 * SCALE))
    parch = np.median(np.concatenate([a[:prow], a[-prow:]]).reshape(-1, 3), axis=0)
    dist = np.sqrt(((a - parch) ** 2).sum(axis=-1))
    alpha = np.clip((dist - 30.0) / (90.0 - 30.0), 0.0, 1.0)
    alpha[dist < 30.0] = 0.0
    # Drop faint parchment-texture speckle: keep only sizeable alpha blobs. The
    # rule is one long connected band; speckle is a few stray pixels. This also
    # lets getbbox trim the transparent padding tight to the rule.
    lbl, n = ndimage.label(alpha > 0.25)
    if n:
        sizes = ndimage.sum(np.ones_like(lbl), lbl, range(1, n + 1))
        big = [i + 1 for i, s in enumerate(sizes) if s >= 40]
        alpha = np.where(np.isin(lbl, big), alpha, 0.0)
    dv = np.dstack([a, alpha * 255.0]).astype(np.uint8)
    dv[alpha <= 0] = 0  # zero fully-transparent pixels (no colour fringe)
    dv = Image.fromarray(dv, "RGBA")
    bb = dv.getbbox()
    if bb:
        dv = dv.crop(bb)
    dv.save(OUT / "challenge-divider.png")
    print(f"saved {'challenge-divider':20s} {dv.width}x{dv.height}")

    # Page 17 (Action Grimoire) section banners + chevron badges. The POWER /
    # SUCCESS / CONSEQUENCES ribbons are decorative graphics -- a bevelled ribbon
    # with pointed-notched ends, plus (for SUCCESS / CONSEQUENCES) a white diamond
    # holding a BARE star / skull -- with the cream label baked in; NOT the flat
    # polygon + doubled diamond we had drawn. The positive/negative tag markers
    # are hand-drawn double chevrons in a rounded colour square, NOT the "»" glyph.
    # Delete the page parchment (xref 3626) + footer blob (3686) so each renders on
    # transparency, then crop tight. Labels are baked (the three banners are fixed).
    page17 = doc[16]
    for xref in (3626, 3686):
        try:
            page17.delete_image(xref)
        except Exception:
            pass

    def _render_alpha(page, clip, name):
        pix = page.get_pixmap(matrix=mat, clip=fitz.Rect(*clip), alpha=True)
        img = Image.frombytes("RGBA", (pix.width, pix.height), pix.samples)
        bb = img.getbbox()
        if bb:
            img = img.crop(bb)
        img.save(OUT / f"{name}.png")
        print(f"saved {name:20s} {img.width}x{img.height}")

    for name, clip in {
        "section-banner-power": (97, 239, 250, 257),
        "section-banner-success": (97, 405, 251, 427),
        "section-banner-consequence": (97, 591, 251, 613),
        "chevron-up": (50, 260.5, 63, 275),
        "chevron-down": (50, 344, 63, 359),
    }.items():
        _render_alpha(page17, clip, name)

    # Page 28 sidebar rule: the hand-drawn vertical ink stroke (VECTOR fill
    # #b8ab96, ~4pt wide, ~209pt tall) down the left of each handwritten sidebar.
    # Delete the page background + parchment-card images so the vector renders on
    # transparency, then crop tight -- it stretches to the section height in Typst.
    page28 = doc[27]
    for xref in (3626, 2926, 3686):
        try:
            page28.delete_image(xref)
        except Exception:
            pass
    pix = page28.get_pixmap(matrix=mat, clip=fitz.Rect(389, 69, 398, 281), alpha=True)
    sr = Image.frombytes("RGBA", (pix.width, pix.height), pix.samples)
    bb = sr.getbbox()
    if bb:
        sr = sr.crop(bb)
    sr.save(OUT / "sidebar-rule.png")
    print(f"saved {'sidebar-rule':20s} {sr.width}x{sr.height}")

    # Page 30 footer rule: the faint white hand-drawn brush line (VECTOR white
    # fill, ~269x2.6pt) that runs from just right of the running-footer text out
    # to the right margin. Delete the page background + parchment overlay +
    # watermark rasters so the white vector renders on transparency, crop tight.
    page30 = doc[29]
    for xref in (3626, 4068, 3686):
        try:
            page30.delete_image(xref)
        except Exception:
            pass
    pix = page30.get_pixmap(matrix=mat, clip=fitz.Rect(287, 759, 559, 768), alpha=True)
    fr = np.frombuffer(pix.samples, dtype=np.uint8).reshape(pix.height, pix.width, 4).copy()
    # PyMuPDF returns the coverage premultiplied into RGB (a white stroke at 70%
    # coverage comes back as grey #a9a9a9, a9), which Typst then composites as
    # straight alpha -> a grey line. The stroke is white by definition, so force
    # pure white and keep only the coverage alpha for a clean faint-white rule.
    fr[:, :, 0:3] = 255
    fr[fr[:, :, 3] == 0] = 0
    fr_img = Image.fromarray(fr, "RGBA")
    bb = fr_img.getbbox()
    if bb:
        fr_img = fr_img.crop(bb)
    fr_img.save(OUT / "footer-rule.png")
    print(f"saved {'footer-rule':20s} {fr_img.width}x{fr_img.height}")

    print(f"\n{len(ICONS)} icons written to {OUT}/ (gitignored)")


if __name__ == "__main__":
    main()
