# Legend in the Mist — Cauldron of Mist Typst template

An unofficial [Typst](https://typst.app) template that reproduces the layout and
typography of the **Cauldron of Mist** community-content style for *Legend in the
Mist*, so you can write your supplements in plain text in your editor and compile
a styled PDF — no InDesign required.

![Preview of the template output](docs/preview.png)

It matches the official InDesign templates: US-Letter pages, the warm paper, the
blackletter chapter titles, the five-level title hierarchy, the highlighter
"tags", themebooks, theme kits, challenges, actions, vignettes, sidebars, and
narration boxes — all built from the same free/open-source fonts.

## Requirements

- [Typst](https://github.com/typst/typst) 0.15.0 or newer.
- Python 3.12 (the pinned extractor toolchain is tested on 3.12).
- The official 45-page `LitM Templates v4.pdf` and its linked creator-resource
  folders, obtained under their applicable terms.
- For full-fidelity clone output, the fonts in [`fonts/`](fonts), bundled under
  SIL OFL 1.1. Portable mode uses fonts embedded in Typst.

## Quick start

The repository intentionally contains no official artwork, PDF, IDML, or linked
resources. Provision them locally before compiling the asset-backed starter or
the full reference showcase.

This release is still intended to be cloned rather than installed through Typst
Universe. The source manifest and portable starter now live under `universe/`,
and the deterministic builder writes the portable package to `dist/universe/`.
The selected package name is `soulguard-litm`, and its file-level licensing is
defined. The final thumbnail is generated and validated; submission is not
complete, so the package is not published yet.

Build or verify the current portable distribution with:

```sh
python scripts/build-universe-package.py
python scripts/build-universe-package.py --check
python scripts/test-universe-package.py
```

`dist/` is generated and git-ignored. The builder requires the final thumbnail
and reports `thumbnail included` when the package is current. The release matrix
also requires the locally generated full assets and bundled fonts so it can test
both distribution modes against the same public API.

1. Clone the repository and create a Python environment:

```sh
python -m venv .venv
```

Activate it, then install the tested extractor dependencies:

```sh
# Windows PowerShell
.venv\Scripts\Activate.ps1

# macOS / Linux
# source .venv/bin/activate

python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

1. Create this private, git-ignored resource layout. Copy the complete `Links/`
and `Art (logo free)/` folders from your legally obtained materials; filenames
must remain unchanged.

```text
references/
├── LitM Templates v4.pdf
├── Links/
│   ├── 1 Cover Template.psd
│   ├── 2 PAPER Portrait LitM BG.jpg
│   └── ...
└── Art (logo free)/
    ├── Character - Blacksmith 9_16.png
    └── ...
```

`references/` is ignored wholesale and is never shipped. The extractors do not
require the IDML itself: they read the v4 PDF plus its linked source files.

You can keep the private directory elsewhere and pass its PDF explicitly; the
script treats the PDF's parent as the resource root:

```sh
python scripts/setup-assets.py --check --pdf "D:/Private/LitM/LitM Templates v4.pdf"
python scripts/setup-assets.py --pdf "D:/Private/LitM/LitM Templates v4.pdf"
```

1. With the default `references/` layout, check and generate all Typst-ready
assets:

```sh
python scripts/setup-assets.py --check
python scripts/setup-assets.py
```

The preflight validates Python packages, required linked files, and the exact
45-page v4 PDF structure before writing anything. Generated files land under
git-ignored `assets/`, `assets/icons/`, `assets/transitions/`, and
`assets/decorations/`. Setup also writes `assets/full.typ`, the project-owned
provider imported by the clone starter and full showcase.

1. Start writing in Typst:

```sh
# Clean starter document:
typst compile --root . --font-path fonts template/main.typ output/main.pdf

# Optional: build the complete 41-page implementation/reference showcase:
typst compile --root . --font-path fonts examples/litm-templates.typ output/litm-templates.pdf
```

Live preview while you write:

```sh
typst watch --root . --font-path fonts template/main.typ output/main.pdf
```

> The `--font-path fonts` flag is what lets Typst find the bundled fonts, and
> `--root .` lets your files import `lib.typ` from the project root.

### Editing in VS Code

The optional [Tinymist](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist)
extension provides autocomplete, error checking, hover documentation, and a live
preview. If you use it, add this repository's `fonts/` directory to Tinymist's
font paths so its preview matches CLI output. The repository does not impose
editor-specific settings; final builds use the Typst CLI commands above.

## Usage

See [API.md](API.md) for the complete reviewed public API, exact signatures,
data shapes, defaults, page ownership, and composition examples.

```typ
#import "lib.typ": *

#show: litm-book.with(title: "My Adventure", running: "My Adventure")

= Chapter Title

#dropcap("Open with a strong hook that introduces the chapter before the regular body text begins.")

Body text with a #power-tag[sharp blade], a #weakness-tag[haunted past],
and a #status(tier: 3)[bleeding] status.

== Title H2
=== Title H3 (dark red with an inline brush rule)
==== Title H4
===== Title H5
```

### Headings

`=` … `=====` map to the five title levels:

| Markup | Style |
| --- | --- |
| `=` | TITLE 1 — UnifrakturCook blackletter, 55pt, left-aligned |
| `==` | TITLE 2 — Texturina bold, all-caps, dark red + rule below |
| `===` | TITLE 3 — Texturina extra-bold, dark red + trailing rule |
| `====` | TITLE 4 — tracked all-caps, muted red |
| `=====` | TITLE 5 — red italic |

### Inline elements

- `#lede[…]` — the "Highlight" intro paragraph.
- `#power-tag[…]`, `#green-tag[…]`, `#story-tag[…]`, `#weakness-tag[…]` — the
  highlighter tag marks.
- `#status(tier: n)[name]` — a status with a tier.
- `#key-word[…]` — an inline all-caps label.

### Blocks

- `#sidebar(title: […])[…]` — boxed handwritten aside.
- `#narration[…]` — read-aloud box.
- `#quote-note[…]` — handwritten centered quote.
- `#themebook(name: …, might: "origin"/"adventure"/"greatness"/"variable", examples: (…))[…]`
- `#theme-kit(might: …, power-title: …, power-tags: (…), weakness-tags: (…), …)`
- `#challenge(name: …, difficulty: …, limits: (…), tags: (…), threats: (…))`
- `#action(name: …)[…]` and `#sample[…]`
- `#vignette(title: …, description: …)[…]`
- `#vignette-card(name: …, threat: …, consequences: (…))` — torn-paper Journey vignette card.
- `#vignette-page(cards, paper-image: …)` — 2×3 grid of vignette cards on the dark Journey parchment.
- `#title-page(title: …, subtitle: …, cauldron-logo: …, litm-logo: …)` — the Cauldron of Mist front-matter page (logo slots + gold title/subtitle).
- `#transition-art(path("assets/my-art.png"), preset: art-transitions.side_standard)` — applies a reusable source transition to ordinary user art at compile time.
- `#art-page(art: …, side: top|bottom|left|right, amount: …)` — a bleeding, edge-faded illustration on one edge with the text flowing in the rest (openers, themebook side-art, incorporating-art).

See [`examples/litm-templates.typ`](examples/litm-templates.typ) for the complete
implementation/reference showcase and [`template/main.typ`](template/main.typ)
for a clean starting point.

### Assets (parchment & art)

The default `portable-assets` provider contains 90 original SVG substitutes for
papers, rules, icons, frames, banners, flourishes, diagrams, transitions, and
abstract backgrounds. They are included under the repository's MIT license;
official wordmarks, the ornate cover frame, and sample illustrations are
intentionally absent.

To match the books exactly, use licensed **Cauldron of Mist** creator assets.
Put the original files in your private resource directory; never copy them
directly into Git. [`scripts/setup-assets.py`](scripts/setup-assets.py) copies,
extracts, and derives the required git-ignored outputs, then writes the
`full-assets` provider. See [`assets/README.md`](assets/README.md) for both asset
sets and the complete local input/output catalog.

Select the generated provider once; `litm-book` then uses its paper and heading
rules automatically:

```typ
#import "assets/full.typ": full-assets

#show: litm-book.with(
  title: "My Adventure",
  assets: full-assets,
  typography: full-fonts,
)
```

Pass `paper-image: none` only when you want the plain `paper-fill` fallback.

The full showcase explicitly selects `full-assets` and therefore requires local
setup. The portable starter uses the included substitutes; supply artwork you
have the right to use wherever a page calls for an illustration.

### Generating the assets from your reference material

Most of the artwork the template uses — the title-page logos, hand-drawn rules,
icons, frames, textures, stains, and decorations — is either **embedded in the
official template PDF** or linked from its `Links/` source folder. The extractors
read both forms directly (no InDesign or Photoshop), and the setup script
orchestrates the whole process.

Put your licensed material under `references/` (the whole folder is git-ignored):

- `references/LitM Templates v4.pdf` — the template PDF the extractors read.
- `references/Links/` and `references/Art (logo free)/` — the free creator-pack
  art (parchment background, sample page art, character portraits, …).

Then run the one-command setup from the repo root:

```sh
python -m pip install -r requirements.txt
python scripts/setup-assets.py --check
python scripts/setup-assets.py
```

It copies the drop-in art, extracts ordinary source art plus reusable transition
masks into `assets/transitions/`, then runs both extractors. Everything lands in
the git-ignored `assets/`; afterwards `examples/litm-templates.typ` compiles to
the same output as the reference.

Prefer to run the pieces yourself? The setup script just chains these:

| Script | Writes to | Produces |
| --- | --- | --- |
| `scripts/setup-assets.py` | `assets/`, `assets/transitions/` | Raw replaceable scene art plus the effective InDesign transition masks and page-37 underlay/band used by `transition-art` |
| `scripts/extract-assets.py "…/LitM Templates v4.pdf"` | `assets/`, `assets/decorations/` | Logos, rules, frames, parchments, themebook/thaumaturgy art, and the source-linked stains, textures, botanical decorations, blood, and coffee art catalogued on pages 42–45 |
| `scripts/extract-icons.py "…/LitM Templates v4.pdf"` | `assets/icons/` | Every `icon()` glyph, `die-1`…`die-6`, the `-light` might glyphs, and the challenge-page rules (`section-rule`, `action-rule`, `column-divider`, `challenge-frame`, `challenge-cross`, `challenge-divider`, `limit-shield` / `limit-badge`, and the sidebar brush rule `sidebar-rule`) |

The scripts hold no artwork themselves — they process your own licensed files.
See [`assets/README.md`](assets/README.md) for the full per-file list.

### Transitioning art into the page

Every art-to-page dissolve uses one Typst function: `transition-art`. Give it an
ordinary image and a transition preset; the image itself needs no alpha mask,
fade, or preprocessing.

```typ
#let art = transition-art(
  path("assets/my-art.png"),
  preset: art-transitions.side_standard,
)

#art-page(art: art, side: left, amount: 214pt)[
  // Page content
]
```

At compile time, `transition-art` creates an SVG composition that fits the raw
art into the preset's source rectangle, embeds project/package image bytes,
applies the selected provider's grayscale mask to
its alpha, and composes any preset underlay or colored band. The actual page parchment remains
behind the transparent result, so a paper-coloured rectangle cannot leave a
straight edge.

The first transition use downloads the small MIT-licensed
[`based`](https://typst.app/universe/package/based/) package, which provides the
plugin-backed base64 encoder used to embed image bytes efficiently. Typst caches
that dependency for later offline builds.

The included presets cover every transition layout in pages 1–41:
`opener_thaumaturge`, `trope`, `side_standard`, `side_shifted`, `side_left`,
`side_dark`, `journey`, `opener_ritual`, `location`, `incorporating_left`, and
`incorporating_top`. They can be reused with any art you have the right to use.

[`scripts/setup-assets.py`](scripts/setup-assets.py) extracts the effective masks
from your licensed reference PDF. This captures both InDesign gradient-feather
effects and placed *transición* bands without baking any sample illustration into
the transition. Page 37's preset also retains its black banner underlay and colored
band as separate reusable layers.

[`scripts/feather-image.py`](scripts/feather-image.py) remains available when you
specifically need an exported, pre-faded PNG for use outside this Typst template;
the bundled template pages do not use that offline path.

## Fonts

`litm-book` defaults to `portable-fonts`, which uses `Libertinus Serif`, `New
Computer Modern`, and `DejaVu Sans Mono`. Typst embeds these families in its CLI
and web app, so portable documents need no uploaded fonts.

The clone starter selects `full-fonts` for visual fidelity. Its preferred faces
are **Labrada** (body), **Texturina** (display), **UnifrakturCook**
(blackletter), **IM Fell English**, **Caveat** / **Caveat Brush**
(handwriting), **Kalam**, and **Roboto**. They are redistributable under SIL OFL
1.1 but are not public domain; compile clone documents with `--font-path fonts`.
See [`fonts/README.md`](fonts/README.md) and [`fonts/OFL.txt`](fonts/OFL.txt).

The portable substitutes preserve hierarchy and readability rather than exact
metrics. Display, blackletter, and handwritten text therefore looks different
and can wrap or paginate differently. Selecting `full-fonts` restores the
preferred typography.

## What is *not* included

This repository contains the template code, original portable SVG substitutes,
and open-source fonts. It does **not** include official Cauldron of Mist artwork,
logos, paper textures, or copyrighted game text. Supply your own art (the
template accepts resolved paths through APIs such as `art-page` and
`paper-image`) and follow the community-content program's terms when you
publish.

## License & attribution

- Original source code, documentation, and portable SVG substitutes: [MIT](LICENSE).
- Universe starter copied by `typst init`: [MIT-0](universe/LICENSE-MIT-0.txt), so
  documents based on it do not require attribution or a copied license notice.
- Universe manifest SPDX expression: `MIT AND MIT-0`; the licenses apply to
  different file sets, as documented in [universe/README.md](universe/README.md).
- Bundled fonts: [SIL OFL 1.1](fonts/OFL.txt).

*Legend in the Mist* and its logo are trademarks of Son of Oak Game Studio LLC.
This is an unofficial fan-made tool, not affiliated with or endorsed by Son of
Oak. When you publish, include the program's required disclaimer, for example:

> This product was created under license. Legend in the Mist and its logo are
> trademarks of Son of Oak Game Studio LLC.
