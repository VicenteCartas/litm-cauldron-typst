#!/usr/bin/env python
"""One-command asset setup: reproduce every asset the templates need into the
git-ignored ``assets/`` folder, from your local copy of the licensed reference
material under ``references/``.

It runs the whole pipeline in order:

  1. Copy the raw drop-in art the templates reference directly (parchment
     background, sample page art, the watercolour edge shape, and the two
     character portraits the showcase uses) out of ``references/Links/`` and
     ``references/Art (logo free)/`` into ``assets/``.
  2. Extract ordinary source art plus reusable transition masks/details. Typst's one
      ``transition-art`` compositor applies those masks to any user-provided art at
      compile time; no illustration is pre-faded or flattened with its transition.
  3. Run ``scripts/extract-assets.py`` -- vector/page assets plus the source-linked
      stains, textures, and decorations catalogued on reference pages 42-45.
  4. Run ``scripts/extract-icons.py``  -- icons + hand-drawn rules from the PDF.
  5. Write ``assets/full.typ`` -- the complete project-owned Typst 0.15 asset
      provider, using paths resolved from the generated assets directory.

Afterwards ``examples/litm-templates.typ`` compiles to the same visual output as
the reference render. Nothing copyrighted is committed: the script only moves or
derives files from YOUR local ``references/`` copy into the git-ignored
``assets/`` folder.

Usage (from the repo root):
    python -m pip install -r requirements.txt
    python scripts/setup-assets.py --check
    python scripts/setup-assets.py
    python scripts/setup-assets.py --pdf "path/to/LitM Templates v4.pdf"

Requires:
    Python 3.12 + packages pinned in requirements.txt
"""
from __future__ import annotations

import argparse
import importlib.util
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
TRANSITIONS = ASSETS / "transitions"
OUTPUT = ROOT / "output"
DEFAULT_PDF = ROOT / "references" / "LitM Templates v4.pdf"

# Source files are resolved relative to the licensed PDF's parent directory. This
# supports the default `references/` layout and `--pdf` pointing at an unpacked
# InDesign package elsewhere without hard-coding this developer's workspace.
DROP_INS: dict[str, Path] = {
    "2 PAPER Portrait LitM BG.jpg": Path("Links/2 PAPER Portrait LitM BG.jpg"),
    "3-4.png": Path("Links/3-4.png"),
    "2 Transición.png": Path("Links/2 Transición.png"),
    "Character - Blacksmith 9_16.png": Path("Art (logo free)/Character - Blacksmith 9_16.png"),
    "Character - Thaumaturge 9_16.png": Path("Art (logo free)/Character - Thaumaturge 9_16.png"),
    "Sorrowful Swamp alt.png": Path("Links/Sorrowful Swamp alt.png"),
}

# These linked files are required to compile the complete 41-page showcase after
# setup. Other linked PSD/JPG/PNG decorations are optional because extract-assets
# falls back to the lower-resolution images embedded in the PDF.
REQUIRED_SOURCES: dict[Path, str] = {
    Path("Links/2 PAPER Portrait LitM BG.jpg"): "book parchment background",
    Path("Links/3-4.png"): "sample chapter art",
    Path("Art (logo free)/Character - Blacksmith 9_16.png"): "page-7 replaceable trope art",
    Path("Links/Sorrowful Swamp alt.png"): "page-25 Journey sample art",
    Path("Links/1 Cover Template.psd"): "clean reusable cover-frame layer",
    Path("Links/Shepherds Crook Stars t a.png"): "clean constellation artwork",
}

OPTIONAL_SOURCES: dict[Path, str] = {
    Path("Links/2 Transición.png"): "offline feather-image.py example mask",
    Path("Art (logo free)/Character - Thaumaturge 9_16.png"): "extra replaceable character art",
}

PYTHON_MODULES: dict[str, str] = {
    "fitz": "PyMuPDF",
    "PIL": "Pillow",
    "numpy": "numpy",
    "scipy": "scipy",
    "psd_tools": "psd-tools",
}

# A few stable image xrefs spanning the document catch a different PDF/export
# before the many page-specific extraction recipes run.
PDF_V4_SENTINELS: dict[int, set[int]] = {
    4: {26, 3660},       # page 5: opener art + transition
    7: {282, 3800},      # page 8: themebook art + transition
    36: {3340, 3383},    # page 37: location art + band
    44: {3585, 3610},    # page 45: blood + coffee catalog
}

# Complete full-fidelity implementation of the provider schema in
# src/assets.typ. Values are relative to assets/full.typ so Typst 0.15 resolves
# them in the user's project before they cross into package code.
FULL_ASSET_FILES: dict[str, object] = {
    "papers": {
        "book": "2 PAPER Portrait LitM BG.jpg",
        "magic": "magic-paper.jpg",
        "journey": "journey-paper.jpg",
    },
    "rules": {
        "footer": "icons/footer-rule.png",
        "heading_h2": "heading-rule-h2.png",
        "heading_h3": "heading-rule-red.png",
        "magic_divider": "magic-divider.png",
        "theme_separator": "theme-separator.png",
        "challenge_section": "icons/section-rule.png",
        "challenge_section_wide": "icons/section-rule-wide.png",
        "challenge_action": "icons/action-rule.png",
        "challenge_column": "icons/column-divider.png",
        "challenge_divider": "icons/challenge-divider.png",
        "sidebar": "icons/sidebar-rule.png",
        "disclaimer": "disclaimer-rule.png",
        "thaumaturgy_separator": "separator.png",
    },
    "icons": {
        "named": {
            "success": "icons/success.png",
            "success_consequence": "icons/success-consequence.png",
            "consequence": "icons/consequence.png",
            "backpack": "icons/backpack.png",
            "scratch": "icons/scratch.png",
            "origin": "icons/origin.png",
            "adventure": "icons/adventure.png",
            "greatness": "icons/greatness.png",
            "dice": "icons/dice.png",
            "die_1": "icons/die-1.png",
            "die_2": "icons/die-2.png",
            "die_3": "icons/die-3.png",
            "die_4": "icons/die-4.png",
            "die_5": "icons/die-5.png",
            "die_6": "icons/die-6.png",
            "skippable": "icons/skippable.png",
            "solo_coop": "icons/solo-coop.png",
            "core_revelation": "icons/core-revelation.png",
            "lore_revelation": "icons/lore-revelation.png",
            "secret_torch": "icons/secret-torch.png",
            "countdown_limit": "icons/countdown-limit.png",
            "limit_shield": "icons/limit-shield.png",
        },
        "weakness_chevron": "icons/weakness-chevron.png",
        "limit_badge": "icons/limit-badge.png",
        "might_light": {
            "origin": "icons/origin-light.png",
            "adventure": "icons/adventure-light.png",
            "greatness": "icons/greatness-light.png",
        },
        "might_color": {
            "origin": "icons/origin-color.png",
            "adventure": "icons/adventure-color.png",
            "greatness": "icons/greatness-color.png",
        },
        "action_chevron": {
            "up": "icons/chevron-up.png",
            "down": "icons/chevron-down.png",
        },
        "challenge_cross": "icons/challenge-cross.png",
    },
    "frames": {
        "narration": "narration-box.png",
        "narration_tall": "narration-box-tall.png",
        "theme": {
            "origin": "theme-frame-origin.png",
            "adventure": "theme-frame-adventure.png",
            "greatness": "theme-frame-greatness.png",
        },
        "story": {
            "origin": "story-frame-origin.png",
            "adventure": "story-frame-adventure.png",
            "greatness": "story-frame-greatness.png",
            "neutral": "story-frame-neutral.png",
        },
        "challenge": "icons/challenge-frame.png",
        "journey_notes": "notes-paper.png",
        "vignette_card": "vignette-card.png",
        "vignette_panel": "challenge-card.png",
        "cover": "Cover frame.png",
        "trope_card": "trope-card-paper.png",
        "thaumaturgy_card": "card-frame.png",
    },
    "banners": {
        "action": {
            "power": "icons/section-banner-power.png",
            "success": "icons/section-banner-success.png",
            "consequence": "icons/section-banner-consequence.png",
        },
        "oracle_header": "oracle-header.png",
        "thaumaturgy": "banner-adventure.png",
    },
    "flourishes": {
        "themebook": {
            "green": "underline 3 green.png",
            "red": "underline 3 red.png",
            "blue": "underline 3 blue.png",
            "mustard": "underline 3 mustard.png",
        },
        "location_dark": "location-flourish.png",
        "location_light": "location-flourish-light.png",
    },
    "diagrams": {
        "constellation": "constellation.png",
    },
    "transitions": {
        "opener_thaumaturge": {
            "mask": "transitions/opener-thaumaturge-final-mask.png",
        },
        "trope": {"mask": "transitions/trope-final-mask.png"},
        "side_standard": {"mask": "transitions/side-standard-final-mask.png"},
        "side_shifted": {"mask": "transitions/side-shifted-final-mask.png"},
        "side_left": {"mask": "transitions/side-left-final-mask.png"},
        "side_dark": {"mask": "transitions/side-dark-final-mask.png"},
        "journey": {"mask": "transitions/journey-final-mask.png"},
        "opener_ritual": {"mask": "transitions/opener-ritual-final-mask.png"},
        "location": {
            "mask": "transitions/location-art-mask.png",
            "band": "transitions/location-band.png",
        },
        "incorporating_left": {
            "mask": "transitions/incorporating-left-final-mask.png",
        },
        "incorporating_top": {
            "mask": "transitions/incorporating-top-final-mask.png",
        },
    },
    "branding": {
        "cauldron": "Cauldron of Mist logo.png",
        "cauldron_light": "Cauldron of Mist logo white.png",
        "litm": "Legend in the Mist logo.png",
        "litm_light": "Legend in the Mist logo white.png",
    },
    "backgrounds": {
        "cover": "Cover background.png",
        "alternative_title": "alt-title-bg.jpg",
    },
}


def _preflight(pdf: Path) -> bool:
    """Print an actionable readiness report without modifying the workspace."""
    resources = pdf.parent
    ok = True
    print("Resource preflight")
    print(f"  PDF: {pdf}")
    print(f"  Linked resources root: {resources}")

    missing_modules = [package for module, package in PYTHON_MODULES.items()
                       if importlib.util.find_spec(module) is None]
    if missing_modules:
        ok = False
        print("\nMissing Python packages:")
        for package in missing_modules:
            print(f"  - {package}")
        print(f"  Install with: {sys.executable} -m pip install -r requirements.txt")
    else:
        print("  Python packages: OK")

    if not pdf.is_file():
        ok = False
        print("\nMissing licensed PDF:")
        print(f"  - {pdf}")
    elif "fitz" not in [module for module in PYTHON_MODULES
                          if importlib.util.find_spec(module) is None]:
        import fitz
        try:
            with fitz.open(pdf) as doc:
                if doc.page_count != 45:
                    ok = False
                    print(f"\nPDF has {doc.page_count} pages; the v4 extractor requires exactly 45.")
                else:
                    print(f"  PDF pages: {doc.page_count} (OK)")
                    incompatible = []
                    for page_idx, expected in PDF_V4_SENTINELS.items():
                        present = {item[0] for item in doc[page_idx].get_images(full=True)}
                        if not expected <= present:
                            incompatible.append((page_idx + 1, sorted(expected - present)))
                    if incompatible:
                        ok = False
                        print("\nPDF structure does not match the supported v4 export:")
                        for page_number, missing in incompatible:
                            print(f"  - page {page_number}: missing image xref(s) {missing}")
                    else:
                        print("  PDF v4 extraction signature: OK")
        except Exception as exc:
            ok = False
            print(f"\nCould not open PDF: {exc}")

    missing_required = [(path, purpose) for path, purpose in REQUIRED_SOURCES.items()
                        if not (resources / path).is_file()]
    if missing_required:
        ok = False
        print("\nMissing files required by examples/litm-templates.typ:")
        for path, purpose in missing_required:
            print(f"  - {path} ({purpose})")
    else:
        print("  Required linked resources: OK")

    missing_optional = [(path, purpose) for path, purpose in OPTIONAL_SOURCES.items()
                        if not (resources / path).is_file()]
    if missing_optional:
        print("\nOptional files not found (setup can continue):")
        for path, purpose in missing_optional:
            print(f"  - {path} ({purpose})")

    if not ok:
        print("\nExpected private resource layout:")
        print(f"  {resources.name}/")
        print(f"    {pdf.name}")
        print("    Links/")
        print("    Art (logo free)/")
    print("\nReady." if ok else "\nNot ready; no files were generated.")
    return ok


def copy_drop_ins(resources: Path) -> None:
    ASSETS.mkdir(exist_ok=True)
    print(f"[1/5] Copying drop-in art -> {ASSETS.name}/")
    for name, relative in DROP_INS.items():
        src = resources / relative
        dst = ASSETS / name
        if dst.exists():
            print(f"      = {name} (already present)")
        elif src.exists():
            shutil.copy2(src, dst)
            print(f"      + {name}")
        else:
            print(f"      ! {name} NOT FOUND at {src} -- drop your licensed copy there")


# --- Runtime transition assets ---------------------------------------------
# Typst's `transition-art` function applies these masks to ordinary user art at
# compile time through an SVG mask, then places any detail overlay over it. The
# masks/details are reusable; no user illustration is pre-faded.
RAW_TRANSITION_ART = {
    "Thaumaturge scene.png":        (4, 26),
    "Origin scene.png":             (7, 282),
    "Adventure scene.png":          (9, 621),
    "Greatness scene.png":          (11, 985),
    "Variable scene.png":           (13, 1348),
    "Magic scene.png":              (18, 2059),
    "Ritual scene.png":             (26, 2910),
    "Location scene.png":           (36, 3340),
    "Incorporating side scene.png": (39, 3475),
    "Incorporating top scene.png":  (40, 3497),
}


def _extract_xref_rgba(doc, page, xref):
    """Extract one source image and combine its embedded soft mask, if present."""
    import fitz
    from PIL import Image
    info = next(im for im in page.get_images(full=True) if im[0] == xref)
    base = fitz.Pixmap(doc, xref)
    if info[1] > 0:
        pix = fitz.Pixmap(base, fitz.Pixmap(doc, info[1]))
    else:
        pix = base
    mode = "RGBA" if pix.alpha else "RGB"
    return Image.frombytes(mode, (pix.width, pix.height), pix.samples).convert("RGBA")


def _render_transition_layer(pdf, page_idx, keep_xrefs, clip, *, scale=4, keep_line_art=False):
    """Render selected source layers at their placed geometry on transparency."""
    import fitz
    from PIL import Image
    doc = fitz.open(pdf)
    page = doc[page_idx]
    for im in page.get_images(full=True):
        if im[0] not in keep_xrefs:
            try:
                page.delete_image(im[0])
            except Exception:
                pass
    page.add_redact_annot(page.rect)
    graphics = (fitz.PDF_REDACT_LINE_ART_NONE if keep_line_art
                else fitz.PDF_REDACT_LINE_ART_REMOVE_IF_TOUCHED)
    page.apply_redactions(text=fitz.PDF_REDACT_TEXT_REMOVE,
                          images=fitz.PDF_REDACT_IMAGE_NONE,
                          graphics=graphics)
    pix = page.get_pixmap(matrix=fitz.Matrix(scale, scale), alpha=True, clip=fitz.Rect(*clip))
    return Image.frombytes("RGBA", (pix.width, pix.height), pix.samples)


def derive_transition_assets(pdf: Path) -> None:
    """Generate the raw art and reusable masks/bands consumed by `transition-art`."""
    import fitz
    import numpy as np
    from PIL import Image

    print("\n[2/5] Extracting raw art + reusable runtime transition masks")
    TRANSITIONS.mkdir(parents=True, exist_ok=True)
    doc = fitz.open(pdf)
    for name, (page_idx, xref) in RAW_TRANSITION_ART.items():
        _extract_xref_rgba(doc, doc[page_idx], xref).save(ASSETS / name)
        print(f"      + {name} (raw transition art)")

    # Final art opacity = art-frame opacity * (1 - transition-band opacity).
    # These masks reveal the actual Typst page background, so no paper-coloured
    # rectangle can leave a straight edge when its tone differs by a few levels.
    composites = {
        "opener-thaumaturge-final-mask.png": (4, 26, 3660, (0, 0, 612, 660)),
        "trope-final-mask.png":              (6, 157, 247, (0, 0, 471.93, 792)),
        "side-standard-final-mask.png":      (7, 282, 3800, (0, 0, 374.45, 792)),
        "side-shifted-final-mask.png":       (11, 985, 3800, (0, 0, 387.45, 792)),
        "side-left-final-mask.png":          (13, 1348, 1308, (0, 0, 374.45, 792)),
        "side-dark-final-mask.png":          (18, 2059, 2052, (0, 0, 382.82, 792)),
        "journey-final-mask.png":            (24, 2639, None, (0, 0, 612, 535)),
        "opener-ritual-final-mask.png":      (26, 2910, 3660, (0, 0, 612, 660)),
        "incorporating-left-final-mask.png": (39, 3475, 3472, (138.61, 0, 612, 792)),
        "incorporating-top-final-mask.png":  (40, 3497, 3494, (0, 0, 612, 545)),
    }
    for name, (page_idx, art_xref, band_xref, clip) in composites.items():
        art = np.asarray(_render_transition_layer(pdf, page_idx, {art_xref}, clip))[:, :, 3].astype(np.float32) / 255
        if band_xref is None:
            opacity = art
        else:
            band = np.asarray(_render_transition_layer(pdf, page_idx, {band_xref}, clip))[:, :, 3].astype(np.float32) / 255
            opacity = art * (1 - band)
        Image.fromarray(np.round(opacity * 255).astype(np.uint8), "L").save(TRANSITIONS / name)
        print(f"      + transitions/{name}")

    # Page 37 uses the full InDesign layer order: black banner underlay, art with
    # its own gradient feather, then the coloured torn band. Keep those reusable
    # pieces separate instead of flattening them with the sample illustration.
    location_art = _render_transition_layer(pdf, 36, {3340}, (0, 0, 612, 560))
    Image.fromarray(np.asarray(location_art)[:, :, 3], "L").save(TRANSITIONS / "location-art-mask.png")
    band = np.asarray(_render_transition_layer(pdf, 36, {3383}, (0, 315.29, 612, 550.11))).astype(np.float32)
    alpha = band[:, :, 3:4] / 255
    straight = np.zeros_like(band[:, :, :3])
    np.divide(band[:, :, :3], np.maximum(alpha, 1 / 255), out=straight)
    band[:, :, :3] = np.clip(straight, 0, 255)
    Image.fromarray(np.round(band).astype(np.uint8), "RGBA").save(TRANSITIONS / "location-band.png")
    print("      + transitions/location-art-mask.png")
    print("      + transitions/location-band.png")

def run_script(script: str, pdf: Path, step: str) -> None:
    cmd = [sys.executable, str(ROOT / "scripts" / script), str(pdf)]
    print(f"\n[{step}] $ {script} \"{pdf.name}\"", flush=True)
    subprocess.run(cmd, cwd=ROOT, check=True)


def _asset_file_values(value: object):
    if isinstance(value, dict):
        for child in value.values():
            yield from _asset_file_values(child)
    else:
        yield str(value)


def _render_typst_asset_value(value: object, level: int = 0) -> str:
    if not isinstance(value, dict):
        escaped = str(value).replace("\\", "\\\\").replace('"', '\\"')
        return f'path("{escaped}")'

    rows = []
    for key, child in value.items():
        rows.append(
            f'{"  " * (level + 1)}{key}: '
            f'{_render_typst_asset_value(child, level + 1)},'
        )
    return "(\n" + "\n".join(rows) + f'\n{"  " * level})'


def write_full_provider() -> None:
    """Write the complete project-resolved Typst asset provider."""
    relative_paths = list(_asset_file_values(FULL_ASSET_FILES))
    if len(relative_paths) != 95 or len(set(relative_paths)) != 95:
        raise RuntimeError("full asset provider must contain 95 unique file paths")

    missing = [path for path in relative_paths if not (ASSETS / path).is_file()]
    if missing:
        formatted = "\n".join(f"  - assets/{path}" for path in missing)
        raise FileNotFoundError(
            "cannot write assets/full.typ; generated assets are missing:\n"
            + formatted
        )

    content = (
        "// Generated by scripts/setup-assets.py. Do not edit.\n"
        "// Paths resolve here in the user's project before crossing into package code.\n\n"
        "#let full-assets = "
        + _render_typst_asset_value(FULL_ASSET_FILES)
        + "\n"
    )
    destination = ASSETS / "full.typ"
    previous = destination.read_text(encoding="utf-8") if destination.exists() else None
    destination.write_text(content, encoding="utf-8", newline="\n")
    marker = "=" if previous == content else "+"
    print(f"\n[5/5] {marker} assets/full.typ (95 resolved asset paths)")


def main() -> None:
    ap = argparse.ArgumentParser(
        description="Reproduce all template assets into the git-ignored assets/ folder.")
    ap.add_argument("--pdf", type=Path, default=DEFAULT_PDF,
                    help=f"Path to the licensed 'LitM Templates v4.pdf' (default: {DEFAULT_PDF})")
    ap.add_argument("--check", action="store_true",
                    help="check dependencies/resources and exit without generating assets")
    args = ap.parse_args()
    args.pdf = args.pdf.expanduser().resolve()

    ready = _preflight(args.pdf)
    if args.check:
        raise SystemExit(0 if ready else 1)
    if not ready:
        raise SystemExit(1)

    OUTPUT.mkdir(exist_ok=True)
    copy_drop_ins(args.pdf.parent)
    derive_transition_assets(args.pdf)
    run_script("extract-assets.py", args.pdf, "3/5")
    run_script("extract-icons.py", args.pdf, "4/5")
    write_full_provider()
    print("\nDone. Every asset and the full-assets provider are in the "
          "git-ignored assets/ folder; examples/litm-templates.typ now "
          "matches the reference render.")


if __name__ == "__main__":
    main()
