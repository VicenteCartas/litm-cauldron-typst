"""Offline helper for exporting an image with a transparent edge.

The Typst templates apply their reusable masks at compile time through
`transition-art`; they do not call this module. `feather-image.py` keeps this
primitive for users who specifically need a pre-faded PNG outside the template.
It multiplies an image's
alpha by ``(1 - a torn mask)`` along one edge, so the page parchment shows through
a real alpha channel (a paper-coloured overlay is flat and never matches a texture).

The torn mask is just a PARAMETER -- supply the reference's hand-torn watercolour
shape, or invent your own. A mask is a grayscale image oriented for a RIGHT fade:
its value is the PAPER fraction (0 = art shows, 255 = fully dissolved to paper), and
its torn transition runs across X (a roughly-vertical deckled edge). `fade_art`
rotates the ART for the other edges, so ONE mask shape serves every edge.
"""
from __future__ import annotations

# The reference side-art mask band spans 256pt of a 263pt-wide column; that ratio is
# the default band width for a mask that already fills its own fade region.
_DEFAULT_BAND_WIDTH_FRAC = 256.0 / 263.0


def fade_art(art_rgba, mask_L, edge="right", band_frac=0.5, band_width_frac=_DEFAULT_BAND_WIDTH_FRAC):
    """Return a copy of `art_rgba` (a PIL RGBA image) dissolved into transparency along
    `edge` by the torn `mask_L` (a PIL grayscale image; 0 = art shows, 255 = paper).

    `band_frac` is where the fade band starts along the fade axis (as an art-fraction);
    `band_width_frac` is the mask band's width as a fraction of that axis. The art is
    rotated so `edge` faces right, the mask is applied, then it is rotated back -- so
    left/top/bottom all reuse the same right-fade code with the same mask.
    """
    import numpy as np
    from PIL import Image
    rot = {"right": 0, "bottom": 90, "left": 180, "top": 270}[edge]   # CCW degrees: bring edge to the right
    a = art_rgba.rotate(rot, expand=True)
    sw, sh = a.size
    m = np.asarray(mask_L.resize((max(1, round(band_width_frac * sw)), sh))).astype(np.float32) / 255.0
    band_start = round(band_frac * sw)
    n = min(m.shape[1], sw - band_start)
    P = np.asarray(a).astype(np.float32)
    P[:, band_start:band_start + n, 3] *= (1 - m[:, :n])   # art fades exactly where the mask fades in
    return Image.fromarray(P.clip(0, 255).astype(np.uint8), "RGBA").rotate(-rot, expand=True)


def linear_mask(width=512, height=2):
    """A SMOOTH linear ramp mask for `fade_art` -- the counterpart to a torn watercolour band.

    Not every source fade is hand-torn: InDesign's "Gradient Feather" effect (e.g. the page-25
    journey banner) dissolves an edge with a straight, even alpha gradient. Passing this ramp to
    `fade_art` reproduces that -- 0 (art shows) on the near side of the band -> 255 (fully
    dissolved to paper) at the fade edge. `fade_art` resizes it to the band, so the pixel size
    only sets the ramp's smoothness, not its extent. Direction + band are still `fade_art`'s job.
    """
    import numpy as np
    from PIL import Image
    ramp = np.linspace(0, 255, width, dtype=np.float32)
    return Image.fromarray(np.tile(ramp, (height, 1)).astype(np.uint8), "L")
