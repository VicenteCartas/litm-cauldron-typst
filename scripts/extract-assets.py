"""Extract reusable art from the licensed Legend in the Mist / Cauldron of Mist
template PDF and its linked source files — no InDesign or Photoshop needed.

The logos and the heading rule are vector art inside the PDF (not separate
image files). This renders them onto transparent backgrounds and crops them out:

    assets/Cauldron of Mist logo.png         (title-page banner)
    assets/Legend in the Mist logo.png       (title-page wordmark)
    assets/heading-rule-red.png              (the hand-drawn H3 inline rule)
    assets/heading-rule-h2.png               (the delicate tapered H2 underline)
    assets/disclaimer-rule.png               (faint organic separator rule)
    assets/Cover background.png              (full-bleed cover background)
    assets/Cover frame.png                   (ornate vine frame + book, from 1 Cover Template.psd)
    assets/Cauldron of Mist logo white.png   (white cover banner)
    assets/Legend in the Mist logo white.png (white cover wordmark)
    assets/magic-divider.png                 (flourished rule under a magic-theme title)
    assets/magic-paper.jpg                   (warmer parchment for magic-theme pages)
    assets/underline 3 <colour>.png          (themebook name-border flourish, per might)
    assets/icons/weakness-chevron.png        (hand-drawn weakness-tag double-chevron)
    assets/journey-paper.jpg                 (dark inverted-brown parchment for Journey pages)
    assets/notes-paper.png                   (folded-parchment "notes" sheet for the Journey stat block)
    assets/vignette-card.png                 (torn-paper card behind each Journey vignette, page 26)
    assets/narration-box.png                 (aged framed-parchment narration note, page 29)
    assets/decorations/*.png                 (stains, textures, botanical art, blood, coffee; pages 42-45)

The central cover illustration and its ornate frame are the artist's cover art
(one composited image in the PDF) and are not extracted: those are the parts you
replace with your own art via the cover-page `central-art` / `frame` parameters.

The PDF is your own licensed copy and the outputs land in the git-ignored
assets/ folder; nothing copyrighted is committed or redistributed.

Usage:
    python scripts/extract-assets.py [path/to/LitM Templates v4.pdf]

Requires:
    python -m pip install -r requirements.txt

Note: page numbers and the "Disclaimer" anchor below target the v4 template;
adjust them if the official template layout changes.
"""

import io
import os
import shutil
import sys

import fitz  # pymupdf
import numpy as np
from PIL import Image

PDF = sys.argv[1] if len(sys.argv) > 1 else "references/LitM Templates v4.pdf"
ASSETS = "assets"
SCALE = 4  # render scale for crisp output


def page_without_parchment(doc, n):
    """Page `n` with its full-page background image removed (keeps the vectors)."""
    page = doc[n]
    info = page.get_image_info(xrefs=True)
    if info:
        try:
            page.delete_image(info[0]["xref"])
        except Exception:
            page.add_redact_annot(fitz.Rect(info[0]["bbox"]))
            page.apply_redactions(
                images=fitz.PDF_REDACT_IMAGE_REMOVE,
                graphics=fitz.PDF_REDACT_LINE_ART_NONE,
                text=fitz.PDF_REDACT_TEXT_NONE,
            )
    return page


def render(page, scale=SCALE, clip=None):
    pix = page.get_pixmap(matrix=fitz.Matrix(scale, scale), alpha=True, clip=clip)
    return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")


def crop_band(img, pt0, pt1, scale=SCALE, pad=6):
    """Crop a vertical band (in PDF points) and trim to the artwork."""
    band = img.crop((0, int(pt0 * scale), img.width, int(pt1 * scale)))
    bb = band.getbbox()
    if not bb:
        return None
    x0, t, x1, b = bb
    return band.crop((max(0, x0 - pad), max(0, t - pad),
                      min(img.width, x1 + pad), b + pad))


def extract_logos(doc):
    img = render(page_without_parchment(doc, 2))  # title page
    banner = crop_band(img, 135, 220)
    wordmark = crop_band(img, 220, 410)
    if banner:
        banner.save(os.path.join(ASSETS, "Cauldron of Mist logo.png"))
        print("  Cauldron of Mist logo.png", banner.size)
    if wordmark:
        wordmark.save(os.path.join(ASSETS, "Legend in the Mist logo.png"))
        print("  Legend in the Mist logo.png", wordmark.size)


def extract_rule(doc):
    # Find the faint separator path before stripping the background image
    # (get_drawings reads vector paths, which the parchment removal leaves alone).
    sep = next((d["rect"] for d in doc[1].get_drawings()
                if d["rect"].width > 400 and d["rect"].height < 10), None)

    page = page_without_parchment(doc, 1)  # disclaimer page

    # Red H2/H3 heading rule: the hand-drawn taper to the right of "Disclaimer".
    hits = page.search_for("Disclaimer")
    if hits:
        r = hits[0]
        img = render(page, scale=10, clip=fitz.Rect(r.x1 + 3, r.y0 - 6, 295, r.y1 + 6))
        a = np.array(img).astype(int)
        red, grn, blu, alpha = a[:, :, 0], a[:, :, 1], a[:, :, 2], a[:, :, 3]
        mask = (alpha > 20) & (red > grn + 25) & (red > blu + 25)  # keep red, drop text
        out = np.zeros_like(a)
        out[mask] = a[mask]
        rule = Image.fromarray(out.astype("uint8"), "RGBA")
        bb = rule.getbbox()
        if bb:
            rule.crop(bb).save(os.path.join(ASSETS, "heading-rule-red.png"))
            print("  heading-rule-red.png", rule.crop(bb).size)
    else:
        print("  (could not find 'Disclaimer' heading; skipping red rule)")

    # H2 heading rule: the DELICATE tapered stroke drawn BELOW an H2 title -- a
    # thinner, far more gradually tapered brush than the H3 inline rule above
    # (heading-rule-red.png reads as a thick uniform bar at H2 size). Extract the
    # "THEME KITS" rule on page 16 (idx 15): dark-red vector at x50-308, y~78.6.
    p16 = page_without_parchment(doc, 15)
    h2img = render(p16, scale=10, clip=fitz.Rect(49, 77, 311, 86))
    a = np.array(h2img).astype(int)
    red, grn, blu, alpha = a[:, :, 0], a[:, :, 1], a[:, :, 2], a[:, :, 3]
    mask = (alpha > 20) & (red > grn + 25) & (red > blu + 25)
    out = np.zeros_like(a)
    out[mask] = a[mask]
    h2rule = Image.fromarray(out.astype("uint8"), "RGBA")
    bb = h2rule.getbbox()
    if bb:
        h2rule.crop(bb).save(os.path.join(ASSETS, "heading-rule-h2.png"))
        print("  heading-rule-h2.png", h2rule.crop(bb).size)
    else:
        print("  (H2 heading rule not found on page 16; skipping)")

    # Faint organic separator: a wide, very thin tan path above the headings.
    if sep is not None:
        img = render(page, scale=10, clip=fitz.Rect(
            sep.x0 - 1, sep.y0 - 1, sep.x1 + 1, sep.y1 + 1))
        bb = img.getbbox()
        if bb:
            img.crop(bb).save(os.path.join(ASSETS, "disclaimer-rule.png"))
            print("  disclaimer-rule.png", img.crop(bb).size)
    else:
        print("  (faint separator rule not found; skipping)")


def _full_page_image_xref(page):
    """xref of the largest full-page background image on a page."""
    best, best_area = None, 0
    for im in page.get_image_info(xrefs=True):
        x0, y0, x1, y1 = im["bbox"]
        area = (x1 - x0) * (y1 - y0)
        if im.get("xref", 0) > 0 and area > best_area:
            best, best_area = im["xref"], area
    return best


def extract_cover(doc):
    # Full-bleed cover background (the reusable Celtic-knotwork border).
    page = doc[0]
    bg_xref = _full_page_image_xref(page)
    if bg_xref:
        pix = fitz.Pixmap(doc, bg_xref)
        if pix.n > 4:
            pix = fitz.Pixmap(fitz.csRGB, pix)
        pix.save(os.path.join(ASSETS, "Cover background.png"))
        print("  Cover background.png", f"{pix.width}x{pix.height}")

    # White cover logos: recolour the clean dark title-page logos to cream.
    # (Recolouring keeps the whole artwork; cropping the white logos straight
    # off the cover clipped the banner's pennant top and caught a stray mark.)
    for dark_name, white_name in (
        ("Cauldron of Mist logo.png", "Cauldron of Mist logo white.png"),
        ("Legend in the Mist logo.png", "Legend in the Mist logo white.png"),
    ):
        dark_path = os.path.join(ASSETS, dark_name)
        if os.path.exists(dark_path):
            a = np.array(Image.open(dark_path).convert("RGBA"))
            a[:, :, 0], a[:, :, 1], a[:, :, 2] = 222, 216, 203  # cream, keep alpha
            Image.fromarray(a, "RGBA").save(os.path.join(ASSETS, white_name))
            print(" ", white_name, "(recoloured)")


def extract_cover_frame():
    # The cover's ornate vine border + book element is the "Frame" LAYER inside the
    # source "1 Cover Template.psd": there the frame and the central illustration are
    # SEPARATE layers, but the PDF export flattens them into one image, so a clean,
    # transparent-centre frame can only come from the PSD. Composite just that layer
    # onto the full PSD canvas -> the cover-page `frame` slot places it (width 565.6pt,
    # dy 45.4pt) exactly where InDesign puts the template, over the central art /
    # placeholder. Optional: needs psd-tools + the source PSD in references/Links/.
    links = os.path.join(os.path.dirname(PDF) or ".", "Links")
    psd_path = os.path.join(links, "1 Cover Template.psd")
    if not os.path.exists(psd_path):
        print("  (Cover frame skipped -- 1 Cover Template.psd not in references/Links/)")
        return
    try:
        from psd_tools import PSDImage
    except ImportError:
        print("  (Cover frame skipped -- pip install psd-tools to extract it)")
        return
    psd = PSDImage.open(psd_path)
    frame = next((l for l in psd if l.name == "Frame"), None)
    if frame is None:
        print("  (Cover frame skipped -- no 'Frame' layer in the PSD)")
        return
    canvas = Image.new("RGBA", psd.size, (0, 0, 0, 0))
    canvas.alpha_composite(frame.composite().convert("RGBA"), (frame.offset[0], frame.offset[1]))
    canvas.save(os.path.join(ASSETS, "Cover frame.png"))
    print(f"  Cover frame.png {canvas.size} (vine frame + book, transparent centre)")


def extract_trope_texture(doc):
    # The trope cards on page 7 are torn-paper scraps. Each card's parchment
    # fill is a single embedded raster (~262x207 pt as placed) paired with a
    # soft mask for its deckled edges; combine the two into an RGBA PNG so the
    # torn edges stay transparent and blend onto whatever sits behind the card
    # (the placeholder text is drawn on top as vectors, not baked in).
    page = doc[6]  # page 7, zero-indexed
    for im in page.get_image_info(xrefs=True):
        x0, y0, x1, y1 = im["bbox"]
        w, h = x1 - x0, y1 - y0
        if im.get("xref", 0) > 0 and 255 < w < 272 and 198 < h < 214:
            xref = im["xref"]
            pix = fitz.Pixmap(doc, xref)
            if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
                pix = fitz.Pixmap(fitz.csRGB, pix)
            smask = doc.extract_image(xref).get("smask", 0)
            if smask:
                pix = fitz.Pixmap(pix, fitz.Pixmap(doc, smask))
            path = os.path.join(ASSETS, "trope-card-paper.png")
            # Flip vertically so the torn deckle lands at the TOP of the card
            # (this texture's straight cut edge is the top); the straight edge
            # then falls at the bottom, where it reads far less harshly.
            img = Image.open(io.BytesIO(pix.tobytes("png"))).transpose(Image.FLIP_TOP_BOTTOM)
            img.save(path)
            print("  trope-card-paper.png", f"{img.width}x{img.height}")
            return
    print("  (trope card texture not found on page 7; skipping)")


def extract_magic_divider(doc):
    # The flourished rule under the "Way of Magic" title on page 19 is two
    # transparent PNG halves (left + right); stitch them into one asset.
    page = doc[18]  # page 19, zero-indexed
    pieces = []
    for im in page.get_image_info(xrefs=True):
        x0, y0, x1, y1 = im["bbox"]
        if im.get("xref", 0) > 0 and (y1 - y0) < 40 and 85 < y0 < 130 and (x1 - x0) > 60:
            pieces.append((x0, x1 - x0, im["xref"]))
    if not pieces:
        print("  (magic divider not found on page 19; skipping)")
        return
    pieces.sort()
    x_min = pieces[0][0]
    loaded = []
    for x0, wpt, xref in pieces:
        pix = fitz.Pixmap(doc, xref)
        smask = doc.extract_image(xref).get("smask", 0)
        if smask:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, smask))
        img = Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")
        loaded.append((round((x0 - x_min) * img.width / wpt), img))
    W = max(off + img.width for off, img in loaded)
    H = max(img.height for _, img in loaded)
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for off, img in loaded:
        canvas.alpha_composite(img, (off, 0))
    canvas.save(os.path.join(ASSETS, "magic-divider.png"))
    print("  magic-divider.png", canvas.size)


def extract_magic_paper(doc):
    # Magic-theme pages (page 19+) use a warmer, aged parchment than the
    # default. Grab the warmest full-page background image on page 19.
    page = doc[18]
    best, best_warmth = None, -1e9
    for im in page.get_image_info(xrefs=True):
        x0, y0, x1, y1 = im["bbox"]
        xref = im.get("xref", 0)
        if xref <= 0 or (x1 - x0) < 500 or (y1 - y0) < 700:
            continue  # full-page backgrounds only
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        a = np.array(Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGB").resize((32, 32))).astype(int)
        warmth = a[:, :, 0].mean() - a[:, :, 2].mean()  # R - B
        if warmth > best_warmth:
            best, best_warmth = pix, warmth
    if best is None:
        print("  (magic parchment not found on page 19; skipping)")
        return
    Image.open(io.BytesIO(best.tobytes("png"))).convert("RGB").save(
        os.path.join(ASSETS, "magic-paper.jpg"), quality=90)
    print("  magic-paper.jpg", f"{best.width}x{best.height}")


def extract_name_borders(doc):
    # The themebook name-border under "[Theme Name]" is two pieces: a flat wide
    # line (with a right up-arrow) plus a taller scroll that wraps up and around
    # the left of the might badge. Both are stored mirrored, so flip each and
    # composite them at their page positions into one "underline 3 <colour>.png".
    pages = {7: "green", 9: "red", 11: "blue", 13: "mustard"}  # ref 8/10/12/14

    def load(xref):
        pix = fitz.Pixmap(doc, xref)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        img = Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")
        return img.transpose(Image.FLIP_LEFT_RIGHT)

    for idx, colour in pages.items():
        page = doc[idx]
        line = wrap = None
        for im in page.get_image_info(xrefs=True):
            x0, y0, x1, y1 = im["bbox"]
            w, h = x1 - x0, y1 - y0
            xref = im.get("xref", 0)
            if xref <= 0 or y0 > 210:
                continue
            if w > 200 and h < 60 and w / max(h, 1) > 4:
                if line is None or w > line[1][2] - line[1][0]:
                    line = (xref, (x0, y0, x1, y1))
            elif x0 < 265 and 70 < w < 145 and 90 < h < 160:
                wrap = (xref, (x0, y0, x1, y1))
        if line is None:
            print(f"  (name border not found on page {idx + 1}; skipping)")
            continue
        parts = [(load(line[0]), line[1])]
        if wrap is not None:
            parts.append((load(wrap[0]), wrap[1]))
        dpi = parts[0][0].width / (line[1][2] - line[1][0])
        cx0 = min(b[0] for _, b in parts)
        cy0 = min(b[1] for _, b in parts)
        cx1 = max(b[2] for _, b in parts)
        cy1 = max(b[3] for _, b in parts)
        canvas = Image.new("RGBA", (round((cx1 - cx0) * dpi), round((cy1 - cy0) * dpi)), (0, 0, 0, 0))
        for img, b in parts:
            img = img.resize((round((b[2] - b[0]) * dpi), round((b[3] - b[1]) * dpi)))
            canvas.alpha_composite(img, (round((b[0] - cx0) * dpi), round((b[1] - cy0) * dpi)))
        canvas.save(os.path.join(ASSETS, f"underline 3 {colour}.png"))
        print(f"  underline 3 {colour}.png {canvas.size} (wrap={'y' if wrap else 'n'})")


def extract_thaumaturgy(doc):
    # Page 22 (Thaumaturgical Art) card assets. The frame / banner / separator are
    # raster images embedded in the PDF (xrefs target the v4 template); the
    # constellation is the transparent "Shepherds Crook Stars" source PNG, which
    # is cleaner than the composited PDF copy, so copy it from the Links folder.
    def save_xref(xref, name):
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        pix.save(os.path.join(ASSETS, name))
        print(f"  {name} {pix.width}x{pix.height}")

    def load_rgba(xref):
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")

    # The card frame is placed as two overlapping raster pieces: a top piece with
    # the top border (xref 2311, page y63) and a bottom piece with the bottom
    # border (xref 2324, page y328). Composite them into one full frame.
    top, bot = load_rgba(2311), load_rgba(2324)
    scale = top.width / (555 - 318)  # px per pt
    frame = Image.new("RGBA", (top.width, round((538 - 63) * scale)), (0, 0, 0, 0))
    frame.alpha_composite(top, (0, 0))
    frame.alpha_composite(bot, (0, round((328 - 63) * scale)))
    frame.save(os.path.join(ASSETS, "card-frame.png"))
    print(f"  card-frame.png {frame.size} (top+bottom composited)")
    save_xref(2347, "banner-adventure.png")  # might-type header banner
    save_xref(3838, "separator.png")         # wavy quest separator
    src = os.path.join(os.path.dirname(PDF) or ".", "Links", "Shepherds Crook Stars t a.png")
    if os.path.exists(src):
        shutil.copy(src, os.path.join(ASSETS, "constellation.png"))
        print("  constellation.png (copied from Links)")
    else:
        print("  (constellation source PNG not found in Links; skipping)")


def extract_weakness_chevron(doc):
    # The weakness-tag down double-chevron is HAND-DRAWN brown (#946434) art on
    # the orange tag fill (#ecb985). Render its exact bbox on page 6 and un-blend
    # the brown from the orange (pixel = a*brown + (1-a)*orange) to recover a
    # clean transparent glyph with the organic edges intact.
    icons = os.path.join(ASSETS, "icons")
    os.makedirs(icons, exist_ok=True)
    clip = fitz.Rect(71.37, 594.81, 77.57, 601.59)
    src = Image.open(
        io.BytesIO(doc[5].get_pixmap(matrix=fitz.Matrix(48, 48), clip=clip).tobytes("png"))
    ).convert("RGB")
    brown = np.array([0x94, 0x64, 0x34], dtype=float)
    orange = np.array([0xEC, 0xB9, 0x85], dtype=float)
    arr = np.asarray(src, dtype=float)
    alpha = np.clip(((orange - arr) / (orange - brown)).mean(axis=2), 0, 1)
    out = np.zeros((arr.shape[0], arr.shape[1], 4), dtype=np.uint8)
    out[..., :3] = brown.astype(np.uint8)
    out[..., 3] = (alpha * 255).round().astype(np.uint8)
    Image.fromarray(out, "RGBA").save(os.path.join(icons, "weakness-chevron.png"))
    print(f"  icons/weakness-chevron.png {src.size}")


def extract_journey_paper(doc):
    # Page 25 (Journey) uses a DARK inverted-brown parchment as its full-page
    # background (not the regular light parchment) -- xref 4046.
    pix = fitz.Pixmap(doc, 4046)
    if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
        pix = fitz.Pixmap(fitz.csRGB, pix)
    Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGB").save(
        os.path.join(ASSETS, "journey-paper.jpg"), quality=90)
    print(f"  journey-paper.jpg {pix.width}x{pix.height}")


def extract_notes_paper(doc):
    # Page 25 (Journey) stat section sits on a light "folded parchment": a darker
    # back sheet (xref 2682) behind a lighter front sheet (xref 2686), plus a
    # bottom-left flap (xref 2652). Each is RGB + a soft mask for the torn edges.
    # The front sheet bleeds off the page's LEFT + BOTTOM with its rough/torn edges
    # on the TOP + RIGHT; the back sheet peeks past the front's right edge. The
    # back sheet is placed SKEWED/tilted in the PDF (its transform has rotation
    # terms) -- that is what makes its top sit LOWER than the front's and its right
    # edge angle inward -- so we warp it by its real affine transform, not a crop.
    page = doc[24]

    def load(xref):
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")

    s = 2.0  # output px per pt
    ox, oy = -26.0, 608.0  # canvas origin in page points
    CW, CH = round(552 * s), round(210 * s)
    canvas = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))

    # Back sheet (2682): warp by its real affine transform (maps image unit square
    # -> the skewed parallelogram it occupies on the page).
    a, b, c, d, e, f = next(
        i["transform"] for i in page.get_image_info(xrefs=True) if i["xref"] == 2682)
    im = load(2682)
    wi, hi = im.size
    o_x, o_y = (e - ox) * s, (f - oy) * s     # image (0,0) on the canvas
    ux, uy = a * s, b * s                     # (1,0) direction (canvas px)
    vx, vy = c * s, d * s                     # (0,1) direction (canvas px)
    det = ux * vy - vx * uy
    ia, ib = vy / det, -vx / det              # inverse-matrix rows (canvas -> unit)
    ic, id_ = -uy / det, ux / det
    coeffs = (
        wi * ia, wi * ib, wi * (-ia * o_x - ib * o_y),
        hi * ic, hi * id_, hi * (-ic * o_x - id_ * o_y),
    )
    warped = im.transform((CW, CH), Image.AFFINE, coeffs,
                          resample=Image.BILINEAR, fillcolor=(0, 0, 0, 0))
    canvas.alpha_composite(warped, (0, 0))

    # Front sheet (2686, flipped 180 per its transform) + bottom-left flap (2652),
    # both axis-aligned; drawn on top of the back sheet.
    for xref, x0, y0, w, h, flip in (
        (2686, -1, 609, 505, 184, True),
        (2652, -26, 711, 356, 93, False),
    ):
        im = load(xref)
        if flip:
            im = im.transpose(Image.ROTATE_180)
        im = im.resize((round(w * s), round(h * s)), Image.LANCZOS)
        canvas.alpha_composite(im, (round((x0 - ox) * s), round((y0 - oy) * s)))
    canvas.save(os.path.join(ASSETS, "notes-paper.png"))
    print(f"  notes-paper.png {canvas.size} (folded parchment: skewed back sheet)")


def extract_vignette_card(doc):
    # Page 26 vignette cards: a light torn-paper card composited from a top piece
    # (xref 2811) + a bottom piece (xref 2798) that overlap in the middle. Both
    # are placed flipped 180 in the PDF (transform a<0,d<0), so rotate each. RGB +
    # a soft mask for the torn edges. One texture, reused for all six cards.
    def load(xref):
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")

    s = 2.0  # output px per pt
    ox, oy = 38.0, 53.0  # card origin (page pt)
    canvas = Image.new("RGBA", (round(270 * s), round(204 * s)), (0, 0, 0, 0))
    for xref, x0, y0, w, h in ((2811, 38, 53, 270, 108), (2798, 38, 103, 270, 154)):
        im = load(xref).transpose(Image.ROTATE_180).resize((round(w * s), round(h * s)), Image.LANCZOS)
        canvas.alpha_composite(im, (round((x0 - ox) * s), round((y0 - oy) * s)))
    canvas.save(os.path.join(ASSETS, "vignette-card.png"))
    print(f"  vignette-card.png {canvas.size} (torn-paper card: 2811+2798)")


def extract_narration_box(doc):
    # Page 29 narration box: an aged framed-parchment note, composited from a top
    # piece (xref 2979) + a bottom piece (xref 2974) that overlap in the middle.
    # Both are placed flipped 180 (transform a<0,d<0), so rotate each. RGB + a
    # soft mask carries the hand-drawn frame and torn corners.
    def load(xref):
        pix = fitz.Pixmap(doc, xref)
        if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
            pix = fitz.Pixmap(fitz.csRGB, pix)
        sm = doc.extract_image(xref).get("smask", 0)
        if sm:
            pix = fitz.Pixmap(pix, fitz.Pixmap(doc, sm))
        return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")

    s = 4.0
    ox, oy = 44.0, 107.0
    canvas = Image.new("RGBA", (round(355 * s), round(169 * s)), (0, 0, 0, 0))
    for xref, x0, y0, w, h in ((2979, 44, 107, 355, 127), (2974, 44, 148, 355, 128)):
        im = load(xref).transpose(Image.ROTATE_180).resize((round(w * s), round(h * s)), Image.LANCZOS)
        canvas.alpha_composite(im, (round((x0 - ox) * s), round((y0 - oy) * s)))
    canvas.save(os.path.join(ASSETS, "narration-box.png"))
    print(f"  narration-box.png {canvas.size} (framed parchment: 2979+2974)")


def extract_narration_tall(doc):
    # Page 33's narration box is a TALLER aged parchment, composited in the layout
    # from 4 clipped pieces (left/right x top/bottom: xref 3169/3134/3164/3159).
    # Keep only those, strip the Kalam text, and render the box on transparency --
    # a near-square parchment for the 2-paragraph narration (vs the wide 2-piece
    # narration-box.png). Used via narration(bg: ...) so it is not stretched square.
    page = doc[32]
    keep = {3169, 3134, 3164, 3159}
    for im in page.get_images(full=True):
        if im[0] not in keep:
            try:
                page.delete_image(im[0])
            except Exception:
                pass
    page.add_redact_annot(page.rect)
    page.apply_redactions(images=fitz.PDF_REDACT_IMAGE_NONE,
                          graphics=fitz.PDF_REDACT_LINE_ART_NONE)
    nb = render(page, scale=4, clip=fitz.Rect(31, 108, 315, 382))
    bb = nb.getbbox()
    if bb:
        nb = nb.crop(bb)
    nb.save(os.path.join(ASSETS, "narration-box-tall.png"))
    print(f"  narration-box-tall.png {nb.size} (4-piece tall parchment: 3169/3134/3164/3159)")


def extract_challenge_card(doc):
    # Page 31's bottom vignette sits on a neutral torn-paper card
    # ("3 BG Challenge Card Neutral.psd"), built in the layout from 4 CLIPPED
    # image pieces (xrefs 3053/3057/3030/3034) that overlap into one card. Rather
    # than un-clip them by hand, keep ONLY those bg pieces (delete every other
    # image) and strip all text + line art, then let MuPDF render the card region
    # on transparency -- it applies each piece's clip, so the torn edges come out
    # transparent and the skull/section content is gone.
    page = doc[30]
    keep = {3053, 3057, 3030, 3034}
    for im in page.get_images(full=True):
        if im[0] not in keep:
            try:
                page.delete_image(im[0])
            except Exception:
                pass
    page.add_redact_annot(page.rect)
    page.apply_redactions(
        images=fitz.PDF_REDACT_IMAGE_NONE,
        graphics=fitz.PDF_REDACT_LINE_ART_REMOVE_IF_TOUCHED,
    )
    card = render(page, scale=4, clip=fitz.Rect(38, 396, 575, 619))
    bb = card.getbbox()
    if bb:
        card = card.crop(bb)
    card.save(os.path.join(ASSETS, "challenge-card.png"))
    print(f"  challenge-card.png {card.size} (torn parchment card: 3053/3057/3030/3034)")


def extract_theme_separator(doc):
    # The theme-kit section separators are the same wavy rule as the Quest dividers
    # (xref 3838 -> separator.png), but the source draws them at reduced opacity so
    # they read as faint. separator.png is full-opacity; make a faded copy for the
    # theme card. (Depends on separator.png, produced earlier by extract_thaumaturgy.)
    src = Image.open(os.path.join(ASSETS, "separator.png")).convert("RGBA")
    r, g, b, a = src.split()
    a = a.point(lambda v: int(v * 0.4))
    Image.merge("RGBA", (r, g, b, a)).save(os.path.join(ASSETS, "theme-separator.png"))
    print("  theme-separator.png (faded separator for theme-kit sections)")


def _extract_card_frames(specs, prefix):
    # Render each ornate card frame on transparency: keep only its image pieces, strip
    # text AND vector fills (tag highlights / checkbox / chevron / glyph are line art),
    # crop tight. A fresh doc per frame keeps the delete/redact off the shared doc.
    for name, (idx, keep, clip) in specs.items():
        page = fitz.open(PDF)[idx]
        for im in page.get_images(full=True):
            if im[0] not in keep:
                try:
                    page.delete_image(im[0])
                except Exception:
                    pass
        page.add_redact_annot(page.rect)
        page.apply_redactions(images=fitz.PDF_REDACT_IMAGE_NONE,
                              graphics=fitz.PDF_REDACT_LINE_ART_REMOVE_IF_TOUCHED)
        fr = render(page, scale=6, clip=clip)
        bb = fr.getbbox()
        if bb:
            fr = fr.crop(bb)
        fr.save(os.path.join(ASSETS, f"{prefix}-{name}.png"))
        print(f"  {prefix}-{name}.png {fr.size}")


def extract_theme_frame(doc):
    # Each theme-kit card sits in an ornate frame -- a coloured header BAR + double-line
    # border + torn parchment -- in its MIGHT's colour, composited from three shared image
    # pieces (header + upper + lower panel). The mights share their art wherever a card of
    # that colour appears, so pull each off a kit page: origin p35, adventure p11, greatness p13.
    _extract_card_frames({
        "origin":    (34, {3806, 3850, 3811}, fitz.Rect(41, 353, 219, 599)),
        "adventure": (10, {3858, 3864, 3865}, fitz.Rect(42, 260, 220, 503)),
        "greatness": (12, {3880, 3874, 3869}, fitz.Rect(42, 252, 220, 499)),
    }, "theme-frame")


def extract_story_frame(doc):
    # The page-16 "Pre-made Story Themes" cards use a LIGHTER ornate frame -- ornate border
    # + torn parchment, NO coloured header bar (the "[X THEME]" label is might-coloured text
    # on the parchment). Two image pieces per card; the fourth card is neutral grey.
    _extract_card_frames({
        "origin":    (15, {1780, 1793}, fitz.Rect(42, 452, 218, 573)),
        "adventure": (15, {1947, 1960}, fitz.Rect(219, 452, 394, 571)),
        "greatness": (15, {1975, 1765}, fitz.Rect(395, 452, 571, 571)),
        "neutral":   (15, {1905, 1932}, fitz.Rect(42, 577, 217, 682)),
    }, "story-frame")


def extract_location_flourish(doc):
    # Page 35 "Location Name" title sits over a decorative flourish underline built
    # from two embedded image halves (left xref 3299 x141-274, right xref 3295
    # x272-481). Keep only those two, strip text, and render the band on
    # transparency so the ornament comes out cleanly (its placement/flip is applied
    # by MuPDF, so we don't have to un-transform the pieces by hand).
    page = doc[34]
    keep = {3299, 3295}
    for im in page.get_images(full=True):
        if im[0] not in keep:
            try:
                page.delete_image(im[0])
            except Exception:
                pass
    page.add_redact_annot(page.rect)
    page.apply_redactions(images=fitz.PDF_REDACT_IMAGE_NONE,
                          graphics=fitz.PDF_REDACT_LINE_ART_NONE)
    fl = render(page, scale=8, clip=fitz.Rect(139, 91, 483, 127))
    bb = fl.getbbox()
    if bb:
        fl = fl.crop(bb)
    fl.save(os.path.join(ASSETS, "location-flourish.png"))
    print(f"  location-flourish.png {fl.size} (title flourish: 3299+3295)")

    # Page 37 uses a LIGHT (cream) variant of the SAME title ornament over its dark
    # top banner. The page-37 flourish images (3408/3412) BAKE a black background
    # behind the cream ornament (built to sit on the dark banner), so rendering them
    # in isolation yields an opaque black box. Instead recolor the clean transparent
    # dark flourish to the reference cream #f6f3ea (sampled off base image 3408),
    # keeping its alpha/shape -> location-flourish-light.png.
    dark = Image.open(os.path.join(ASSETS, "location-flourish.png")).convert("RGBA")
    light = Image.new("RGBA", dark.size, (246, 243, 234, 255))
    light.putalpha(dark.getchannel("A"))
    light.save(os.path.join(ASSETS, "location-flourish-light.png"))
    print(f"  location-flourish-light.png {light.size} (dark ornament recolored cream #f6f3ea)")


def extract_oracle_header(doc):
    # Page 39 oracle table: the header row background is a tan textured bar with
    # subtly tabbed ends (xref 3453, x23-587 y55-91). It sits on the light parchment
    # (its outside is transparent), so a plain isolated render comes out clean.
    page = doc[38]
    keep = {3453}
    for im in page.get_images(full=True):
        if im[0] not in keep:
            try:
                page.delete_image(im[0])
            except Exception:
                pass
    page.add_redact_annot(page.rect)
    page.apply_redactions(images=fitz.PDF_REDACT_IMAGE_NONE,
                          graphics=fitz.PDF_REDACT_LINE_ART_NONE)
    hp = render(page, scale=8, clip=fitz.Rect(23, 55, 587, 91))
    bb = hp.getbbox()
    if bb:
        hp = hp.crop(bb)
    hp.save(os.path.join(ASSETS, "oracle-header.png"))
    print(f"  oracle-header.png {hp.size} (table header bar: 3453)")


def extract_alt_title_bg(doc):
    # Page 34 (Alternative Adventure Title) is a DARK full-bleed opener: a dark
    # watercolor field (xref 4046) with a central amulet illustration + white
    # watercolor stain composited on top. Rather than un-blend those layered
    # watercolors by hand, render the WHOLE page with only the text + footer rule
    # stripped (keep every image), giving one flat background the Typst title,
    # dropcap and body are overlaid on.
    page = doc[33]
    page.add_redact_annot(page.rect)
    page.apply_redactions(
        text=fitz.PDF_REDACT_TEXT_REMOVE,
        images=fitz.PDF_REDACT_IMAGE_NONE,
        graphics=fitz.PDF_REDACT_LINE_ART_REMOVE_IF_TOUCHED,
    )
    pix = page.get_pixmap(matrix=fitz.Matrix(2.5, 2.5), alpha=False)
    pix.save(os.path.join(ASSETS, "alt-title-bg.jpg"), jpg_quality=92)
    print(f"  alt-title-bg.jpg {pix.width}x{pix.height} (dark watercolor + amulet, text stripped)")


# Reusable source artwork catalogued on reference pages 42-45. Prefer the original
# InDesign link beside the PDF; fall back to its embedded PDF image + soft mask.
# JPG sheets are placed with Multiply in InDesign, which Typst cannot apply to an
# image, so white is converted to alpha for a practical transparent PNG.
_DECORATION_SPECS = (
    # output name, linked source, PDF page index, fallback xref, white-key JPG
    ("stain-speckles.png", "Stain 2.psd", 41, 3522, False),
    ("stain-cloud.png", "Stain 5.psd", 41, 3526, False),
    ("stain-sweat.png", "sudor saliva seca.jpg", 41, 3504, True),
    ("watercolor-wash-11.png", "All Watercolor round 3 11.psd", 41, 3517, False),
    ("paper-texture-corners.png", "paper texture corner 2 desat.psd", 42, 4068, False),
    ("watercolor-streak.png", "1 watercolor.psd", 42, 3543, False),
    ("stains-light-brown.png", "Stains light brown.psd", 42, 3556, False),
    ("watercolor-speckled.png", "All Watercolor round 3 14.psd", 42, 3561, False),
    ("bottom-branch.png", "Bottom branch.png", 43, 3566, False),
    ("flowers-top.png", "Flowers top.png", 43, 3568, False),
    ("single-flower.png", "Single Flower.png", 43, 3570, False),
    ("top-feather.png", "Top feather.png", 43, 3572, False),
    ("top-frame-branches.png", "Top frame branches.png", 43, 3574, False),
    ("top-leaves.png", "Top leaves.png", 43, 3576, False),
    ("blood-drops.png", "gotas 2 legend.jpg", 44, 3585, True),
    ("blood-splatters.png", "manchas sangre jevi TODAS.jpg", 44, 3589, True),
    ("blood-droplets-row.png", "gotas sangre TODAS_1.jpg", 44, 3597, True),
    ("coffee-stains.png", "6 coffee stains.psd", 44, 3610, False),
)


def _white_to_alpha(image, threshold=3):
    """Recover a transparent coloured mark from a white-backed Multiply sheet.

    Per-pixel alpha is the strongest channel's distance from white. RGB is then
    unblended so compositing the result over white reconstructs the source pixel.
    Tiny JPEG noise (<= `threshold`) becomes fully transparent.
    """
    rgb = np.asarray(image.convert("RGB"), dtype=np.float32)
    alpha = 255.0 - rgb.min(axis=2)
    alpha[alpha <= threshold] = 0
    a = alpha / 255.0
    straight = np.zeros_like(rgb)
    visible = alpha > 0
    straight[visible] = (
        rgb[visible] - 255.0 * (1.0 - a[visible, None])
    ) / a[visible, None]
    rgba = np.dstack((np.clip(straight, 0, 255), alpha))
    return Image.fromarray(np.round(rgba).astype(np.uint8), "RGBA")


def _pdf_image_rgba(doc, xref):
    """Load one embedded PDF image, combining its soft mask when present."""
    pix = fitz.Pixmap(doc, xref)
    if pix.colorspace and pix.colorspace.name == "DeviceCMYK":
        pix = fitz.Pixmap(fitz.csRGB, pix)
    smask = doc.extract_image(xref).get("smask", 0)
    if smask:
        pix = fitz.Pixmap(pix, fitz.Pixmap(doc, smask))
    return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGBA")


def _trim_transparent(image):
    bbox = image.getchannel("A").getbbox()
    return image.crop(bbox) if bbox else image


def extract_decorations(doc):
    """Extract the reusable art catalogued on reference pages 42-45.

    Linked PSD/PNG/JPG files are the authoritative InDesign sources and retain
    more artwork than layout-cropped PDF xrefs. If a link or psd-tools is missing,
    the embedded PDF image provides a lower-resolution but usable fallback.
    """
    out_dir = os.path.join(ASSETS, "decorations")
    links_dir = os.path.join(os.path.dirname(PDF) or ".", "Links")
    os.makedirs(out_dir, exist_ok=True)
    try:
        from psd_tools import PSDImage
    except ImportError:
        PSDImage = None

    print("  decorations/ (reference pages 42-45)")
    for output, source, page_idx, xref, white_key in _DECORATION_SPECS:
        source_path = os.path.join(links_dir, source)
        image = None
        origin = "PDF fallback"
        if os.path.exists(source_path):
            try:
                if source_path.lower().endswith(".psd"):
                    if PSDImage is not None:
                        image = PSDImage.open(source_path).composite().convert("RGBA")
                        origin = "linked PSD"
                else:
                    image = Image.open(source_path).convert("RGBA")
                    origin = "linked " + os.path.splitext(source_path)[1][1:].upper()
            except Exception as exc:
                print(f"    ! {source}: linked source failed ({exc}); using PDF fallback")
        if image is None:
            page_xrefs = {item[0] for item in doc[page_idx].get_images(full=True)}
            if xref not in page_xrefs:
                print(f"    ! {output}: fallback xref {xref} not found on page {page_idx + 1}; skipping")
                continue
            image = _pdf_image_rgba(doc, xref)
        if white_key:
            image = _white_to_alpha(image)
        image = _trim_transparent(image)
        image.save(os.path.join(out_dir, output), optimize=True)
        print(f"    + {output} {image.width}x{image.height} ({origin}: {source})")


def main():
    if not os.path.exists(PDF):
        sys.exit(f"PDF not found: {PDF}\n"
                 f"Pass the path: python scripts/extract-assets.py \"<pdf>\"")
    os.makedirs(ASSETS, exist_ok=True)
    doc = fitz.open(PDF)
    print(f"Extracting assets from {PDF} -> {ASSETS}/")
    extract_logos(doc)
    extract_rule(doc)
    extract_name_borders(doc)
    extract_cover(doc)
    extract_cover_frame()
    extract_trope_texture(doc)
    extract_magic_divider(doc)
    extract_magic_paper(doc)
    extract_thaumaturgy(doc)
    extract_weakness_chevron(doc)
    extract_journey_paper(doc)
    extract_notes_paper(doc)
    extract_vignette_card(doc)
    extract_narration_box(doc)
    extract_challenge_card(doc)
    extract_narration_tall(doc)
    extract_location_flourish(doc)
    extract_theme_frame(doc)
    extract_story_frame(doc)
    extract_theme_separator(doc)
    extract_alt_title_bg(doc)
    extract_oracle_header(doc)
    extract_decorations(doc)
    print("Done.")

if __name__ == "__main__":
    main()
