# Assets

This folder contains two deliberately separate asset sets:

- `portable/` contains original SVG substitutes distributed under the
  repository's MIT license. They provide a legally redistributable visual
  baseline without using official artwork.
- The remaining files are generated locally from licensed **Cauldron of Mist**
  / *Legend in the Mist* creator resources. Those source assets are copyrighted
  by Son of Oak Game Studio and are not committed to this repository.

Local setup creates raw **drop-in art**, art **extracted** from the PDF/linked
sources, reusable **transition masks**, and **decorations**. These outputs remain
git-ignored; only this documentation and `portable/` are tracked.

## Portable visuals (included)

The portable provider maps 91 non-branding roles to original SVGs under
`assets/portable/`. Official wordmarks remain unset, and author illustrations
remain explicit inputs. Rebuild or verify the catalog with no third-party
Python dependencies:

```sh
python scripts/build-portable-assets.py
python scripts/build-portable-assets.py --check
```

See [`portable/README.md`](portable/README.md) for provenance and licensing.

## Quickest path: one command

Create a private resource directory containing the v4 PDF and the complete linked
folders. The default layout is:

```text
references/
├── LitM Templates v4.pdf
├── Links/
└── Art (logo free)/
```

The directory is git-ignored and is not present in a fresh clone. Install the
pinned extractor toolchain, verify the inputs, then generate everything:

```sh
python -m venv .venv
# Activate .venv for your shell, then:
python -m pip install -r requirements.txt
python scripts/setup-assets.py --check
python scripts/setup-assets.py
```

To keep private files elsewhere, pass `--pdf`; its parent must contain `Links/`
and `Art (logo free)/`. Preflight reports every missing required file and exits
before generating anything. It also verifies that the PDF is the supported
45-page v4 export.

For the complete showcase, preflight requires:

| Private input | Why it is required |
| --- | --- |
| `LitM Templates v4.pdf` | Embedded vector/raster assets and extraction geometry |
| `Links/2 PAPER Portrait LitM BG.jpg` | Book parchment background |
| `Links/3-4.png` | Sample chapter art |
| `Links/Sorrowful Swamp alt.png` | Journey sample art |
| `Links/1 Cover Template.psd` | Clean cover-frame layer unavailable separately in the PDF |
| `Links/Shepherds Crook Stars t a.png` | Clean constellation artwork |
| `Art (logo free)/Character - Blacksmith 9_16.png` | Replaceable page-7 trope sample art |

Copying the complete linked folders is recommended. Other page-42–45 links are
used for full-resolution decoration exports but can fall back to PDF images.

Setup copies drop-ins, extracts raw transition art and reusable masks, then runs
both extractors. It then writes `assets/full.typ`, a generated Typst 0.15 record
whose resolved paths map the shared provider schema to every full-fidelity
output. The clone starter and full showcase import this file; do not edit it by
hand. The rest of this page documents what setup produces.

## 1. Drop-in art (copied verbatim)

Source art that is **not** cleanly available from the PDF. Copy the complete
official resource folders into your private input directory with their original
filenames; setup copies the required files into git-ignored `assets/`.

| Filename | From (in `references/`) | Used for |
| --- | --- | --- |
| `2 PAPER Portrait LitM BG.jpg` | `Links/` | Full-page parchment background (`paper-image`) |
| `3-4.png` | `Links/` | Sample full-page art for the chapter opener (`chapter(background: …)`) — swap for your own |
| `2 Transición.png` | `Links/` | Optional watercolour shape for exporting a pre-faded PNG with `scripts/feather-image.py`; template pages use runtime presets instead |
| `Character - Blacksmith 9_16.png` | `Art (logo free)/` | Themebook / faded-image sample character art — swap for your own |
| `Character - Thaumaturge 9_16.png` | `Art (logo free)/` | Themebook / faded-image sample character art — swap for your own |
| `Sorrowful Swamp alt.png` | `Links/` | Ordinary source landscape for the Journey banner; `transition-art` applies the Journey mask at compile time |

Any other character/scene art you have the right to use can be dropped in here
and passed directly to `transition-art`; it needs no fade or alpha mask.

## 2. Runtime transition assets → `assets/` and `assets/transitions/`

`setup-assets.py` extracts ordinary sample art and the effective InDesign masks
separately. Typst combines them at compile time through `transition-art`, so any
raw user illustration can replace a sample without rerunning Python.

| Output | Used for |
| --- | --- |
| `Thaumaturge scene.png`, `Ritual scene.png` | Raw chapter/section opener samples (pages 5, 27) |
| `Origin scene.png`, `Adventure scene.png`, `Greatness scene.png`, `Variable scene.png` | Raw themebook side-art samples (pages 8, 10, 12, 14) |
| `Magic scene.png` | Raw magic side-art sample (page 19) |
| `Location scene.png` | Raw location-banner sample (page 37) |
| `Incorporating side scene.png`, `Incorporating top scene.png` | Raw incorporating-art samples (pages 40, 41) |
| `transitions/*-final-mask.png` | Reusable grayscale art-opacity masks combining the source art-frame feather and transition-band alpha |
| `transitions/location-art-mask.png`, `transitions/location-band.png` | Page-37 art feather and colored torn band, kept separate so arbitrary raw art can use the exact InDesign layer order |

The preset geometry is defined once in `art-transitions` in `src/blocks.typ`.
The masks reveal the real page background, rather than painting a paper-coloured
rectangle over it, so their outer bounds cannot leave a visible straight edge.

## 3. Extracted from the template PDF → `assets/`

Vector and raster art baked into the official PDF, not separate files. Pull it
out (no InDesign / Photoshop) with:

```sh
python scripts/extract-assets.py "path/to/LitM Templates v4.pdf"
```

**Note:** `psd-tools` (installed by `requirements.txt`) enables full-resolution
extraction from linked PSDs, including `Cover frame.png` and the page-42–45 catalog.
Decorations fall back to lower-resolution PDF images if psd-tools or a link is
missing. The cover frame has no clean PDF fallback because the export flattens
it with the central illustration, so that one asset is skipped when unavailable.

| Filename | Used for |
| --- | --- |
| `Cauldron of Mist logo.png` | Title-page banner (`title-page(cauldron-logo: …)`) |
| `Legend in the Mist logo.png` | Title-page wordmark (`title-page(litm-logo: …)`) |
| `Cauldron of Mist logo white.png` | White cover banner (`cover-page(cauldron-logo: …)`) |
| `Legend in the Mist logo white.png` | White cover wordmark (`cover-page(litm-logo: …)`) |
| `Cover background.png` | Full-bleed cover background (`cover-page(background: …)`) |
| `Cover frame.png` | Ornate vine frame + book element (`cover-page(frame: …)`), transparent centre — the `Frame` layer of `1 Cover Template.psd` (needs `psd-tools`, see note above) |
| `heading-rule-red.png` | Hand-drawn H3 inline heading rule (`rule-image`) |
| `heading-rule-h2.png` | Delicate tapered H2 underline rule (`h2-rule-image`) |
| `disclaimer-rule.png` | Faint organic separator on the disclaimer page |
| `magic-divider.png` | Flourished rule under a magic-theme title |
| `magic-paper.jpg` | Warmer parchment for the magic-theme pages |
| `underline 3 {green,red,blue,mustard}.png` | Themebook name-border flourish, one per might |
| `trope-card-paper.png` | Torn-paper texture behind the trope cards |
| `card-frame.png` | Thaumaturgy theme-card frame |
| `banner-adventure.png` | Thaumaturgy card "[MIGHT TYPE]" header banner |
| `separator.png` | Wavy Quest separator on the thaumaturgy card |
| `constellation.png` | Constellation art (copied from `references/Links/`) |
| `journey-paper.jpg` | Dark inverted-brown parchment background for Journey pages |
| `notes-paper.png` | Folded-parchment "notes" sheet for the Journey stat section |
| `vignette-card.png` | Torn-paper card behind each Journey vignette (page 26 `vignette-card`) |
| `narration-box.png` | Aged framed-parchment note behind a `narration` box (page 29) |
| `narration-box-tall.png` | Taller near-square parchment for the two-paragraph `narration` box (page 33) |
| `challenge-card.png` | Torn-paper card behind the page-31 vignette (`vignette-panel`) |
| `alt-title-bg.jpg` | Dark watercolor + central amulet background for the alternative title page (page 34) |
| `location-flourish.png` | Decorative flourish underline beneath the page-35 "Location Name" title |
| `location-flourish-light.png` | Cream (light-on-dark) recolor of the flourish for the page-37 title over its dark banner |
| `theme-frame-origin.png` | Ornate green frame (header bar + border + torn parchment) behind an origin `theme-kit` card |
| `theme-frame-adventure.png` | Ornate red frame behind an adventure `theme-kit` card |
| `theme-frame-greatness.png` | Ornate purple frame behind a greatness `theme-kit` card |
| `story-frame-origin.png` | Ornate green frame (border + torn parchment, no header bar) behind an origin `story-theme` card |
| `story-frame-adventure.png` | Ornate red frame behind an adventure `story-theme` card |
| `story-frame-greatness.png` | Ornate purple frame behind a greatness `story-theme` card |
| `story-frame-neutral.png` | Ornate grey frame behind a headerless (mightless) `story-theme` card |
| `theme-separator.png` | Faded wavy rule between `theme-kit` card sections |
| `oracle-header.png` | Tan textured header bar behind the page-39 oracle table's column titles |
| `icons/weakness-chevron.png` | Hand-drawn weakness-tag double-chevron |

## 4. Stains, textures, and decorations → `assets/decorations/`

Reference pages 42–45 are asset catalogs rather than additional page templates.
`extract-assets.py` follows each InDesign link and exports one tightly cropped,
transparent PNG per unique source. Linked PSD/PNG/JPG files are preferred because
they retain the full source canvas and resolution; the embedded PDF xref and soft
mask are used as a fallback.

```typ
#place(top + right, image("/assets/decorations/top-feather.png", width: 120pt))
#place(bottom + left, image("/assets/decorations/coffee-stains.png", width: 180pt))
```

| Typst-ready PNG | InDesign link | Catalog page | Source placement note |
| --- | --- | --- | --- |
| `stain-speckles.png` | `Stain 2.psd` | 42 | Transparent PSD stain |
| `stain-cloud.png` | `Stain 5.psd` | 42 | Transparent full-canvas haze |
| `stain-sweat.png` | `sudor saliva seca.jpg` | 42 | White keyed to alpha; source used Multiply |
| `watercolor-wash-11.png` | `All Watercolor round 3 11.psd` | 42 | Transparent watercolor; source used Color Dodge |
| `paper-texture-corners.png` | `paper texture corner 2 desat.psd` | 43 | Transparent corner/frame texture |
| `watercolor-streak.png` | `1 watercolor.psd` | 43 | Transparent wash; source used Screen |
| `stains-light-brown.png` | `Stains light brown.psd` | 43 | Transparent stains; source placed at 55% opacity |
| `watercolor-speckled.png` | `All Watercolor round 3 14.psd` | 43 | Transparent speckled wash |
| `bottom-branch.png` | `Bottom branch.png` | 44 | Transparent botanical decoration |
| `flowers-top.png` | `Flowers top.png` | 44 | Transparent botanical decoration |
| `single-flower.png` | `Single Flower.png` | 44 | Transparent botanical decoration |
| `top-feather.png` | `Top feather.png` | 44 | Transparent feather decoration |
| `top-frame-branches.png` | `Top frame branches.png` | 44 | Transparent branch decoration |
| `top-leaves.png` | `Top leaves.png` | 44 | Transparent leaf decoration |
| `blood-drops.png` | `gotas 2 legend.jpg` | 45 | White keyed to alpha; source used Multiply |
| `blood-splatters.png` | `manchas sangre jevi TODAS.jpg` | 45 | White keyed to alpha; source used Multiply at 82% |
| `blood-droplets-row.png` | `gotas sangre TODAS_1.jpg` | 45 | White keyed to alpha; source used Multiply at 76% |
| `coffee-stains.png` | `6 coffee stains.psd` | 45 | Transparent PSD; source used Multiply at 65% |

InDesign blend modes and page-specific transforms are placement choices, not
part of the reusable artwork. The exported PNGs preserve source colour and alpha;
rotate, scale, crop, or reduce opacity as needed in your own composition. White-
backed JPG stain sheets are converted to real alpha because Typst does not expose
InDesign's Multiply image blend mode.

## 5. Extracted from the template PDF → `assets/icons/`

The bundled icons and the small hand-drawn rules used across the pages:

```sh
python scripts/extract-icons.py "path/to/LitM Templates v4.pdf"
```

This writes every `icon()` glyph (`success`, `success-consequence`, `consequence`,
`backpack`, `scratch`, `origin` / `adventure` / `greatness`, the dice strip split
into `die-1`…`die-6`, `skippable`, `solo-coop`, `core-revelation`,
`lore-revelation`, `secret-torch`, `countdown-limit`, `limit-shield`), the cream
`-light` might glyphs, the might-coloured `-color` glyphs (green / red / purple,
for the `story-theme` card headers), and the challenge-page rules `section-rule`,
`section-rule-wide`, `action-rule`, `column-divider`, `challenge-frame`,
`challenge-cross`, `challenge-divider`, and `limit-badge`, the
handwritten-sidebar brush rule `sidebar-rule`, and the action-grimoire (page 17)
section banners `section-banner-power` / `-success` / `-consequence` (bevelled
ribbon + baked cream label, with a white diamond holding a bare star / skull for
success / consequence) plus the positive / negative tag markers `chevron-up` /
`chevron-down` (a hand-drawn double chevron in a rounded colour square).

## Cover art

The central cover illustration and its ornate vine frame are a single composited
image in the PDF — that is the artist's cover art, the part you swap for your
own. Supply your own picture (and optional frame) through the `cover-page`
`central-art` and `frame` parameters; the template shows a labelled slot until
you do.

See `cover-page` in `API.md` for the complete parameter reference.
