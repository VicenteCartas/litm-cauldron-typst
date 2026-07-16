"""Dissolve one edge of an image into transparency with a torn watercolour mask.

This optional export CLI wraps `fade_art` (scripts/fade.py). The Typst templates
apply masks at compile time through `transition-art`; use this script only when
another application needs a pre-faded PNG. It multiplies the image's own alpha by
``(1 - mask)`` along an edge, so
when the PNG is placed over the page parchment the paper TEXTURE shows through the
fade. (A paper-coloured overlay -- a "scrim" -- is flat and never matches a texture.)

The MASK is a torn watercolour shape (e.g. the bundled ``assets/2 Transición.png``,
or your own): its coverage is the PAPER fraction -- 0 where the art shows, opaque
where it fully dissolves to paper -- and its ragged transition becomes the hand-torn
edge. Orient the mask for a RIGHT fade (its transition running across X); ``--edge``
rotates the art so one mask shape serves every edge.

Usage:
    python scripts/feather-image.py INPUT OUTPUT --mask MASK
        [--edge left|right|top|bottom] [--band-start 0.5] [--band-width F]

Examples:
    # Fade the RIGHT edge of a side image over its outer half (side-art style):
    python scripts/feather-image.py art.png assets/art-faded.png \\
        --mask "assets/2 Transición.png" --edge right --band-start 0.5
    # Fade a splash banner's BOTTOM edge (chapter-opener style):
    python scripts/feather-image.py banner.jpg assets/banner-faded.png \\
        --mask "assets/2 Transición.png" --edge bottom --band-start 0.48

then place it over the parchment (e.g. with art-page, or directly):
    #image("/assets/art-faded.png", width: 474pt)
"""
import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))   # so `fade` (scripts/fade.py) imports from any cwd
from fade import fade_art


def _coverage_mask(path):
    """Load `path` as a grayscale fade mask for fade_art (0 = art shows, 255 = paper):
    its ALPHA if it carries a varying one (a watercolour PNG on transparency), else its
    luminance (an opaque grey mask)."""
    im = Image.open(path).convert("RGBA")
    a = np.asarray(im).astype(np.float32)
    alpha = a[:, :, 3]
    cov = alpha if np.ptp(alpha) > 5 else a[:, :, :3].mean(axis=2)
    return Image.fromarray(cov.clip(0, 255).astype(np.uint8), "L")


def main():
    ap = argparse.ArgumentParser(
        description="Dissolve one edge of an image into transparency with a torn mask (via fade_art).")
    ap.add_argument("input")
    ap.add_argument("output")
    ap.add_argument("--mask", required=True,
                    help="torn watercolour mask PNG (e.g. \"assets/2 Transición.png\"); its coverage is the paper fraction")
    ap.add_argument("--edge", choices=["left", "right", "top", "bottom"], default="right",
                    help="which edge fades out (default: %(default)s)")
    ap.add_argument("--band-start", type=float, default=0.5,
                    help="where the fade band starts along the fade axis, as an art-fraction (default: %(default)s)")
    ap.add_argument("--band-width", type=float, default=None,
                    help="mask band width as a fraction of the fade axis (default: fill from --band-start to the edge)")
    args = ap.parse_args()

    art = Image.open(args.input).convert("RGBA")
    mask = _coverage_mask(args.mask)
    bw = args.band_width if args.band_width is not None else max(1e-3, 1.0 - args.band_start)
    out = fade_art(art, mask, edge=args.edge, band_frac=args.band_start, band_width_frac=bw)
    out.save(args.output)
    print(f"faded {args.input} -> {args.output} "
          f"(edge={args.edge}, mask={args.mask}, band {args.band_start:.2f}+{bw:.2f})")


if __name__ == "__main__":
    main()
