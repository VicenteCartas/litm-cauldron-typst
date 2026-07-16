# InDesign → Typst spacing conversion

How vertical spacing (leading and paragraph gaps) from the source InDesign
template maps to this Typst project. Read this before changing any `leading`,
`spacing`, or heading `above`/`below` value.

The short version: **InDesign and Typst do not measure leading or paragraph
spacing the same way.** Copying an InDesign point value straight into Typst
gives the wrong result — usually gaps that look far too tight. Two corrections
are needed, described below.

## 1. The two differences

### a. Leading is measured differently

- **InDesign leading** is the full **baseline-to-baseline** distance within a
  paragraph. Body text at 11.5pt with "leading 13" means successive baselines
  sit 13pt apart.
- **Typst `leading`** is only the **gap between lines** — the space added below
  the line box. Typst stacks each line's box (whose height is set by
  `text.top-edge` / `text.bottom-edge`, default `cap-height` → `baseline`) and
  then inserts `leading` between the boxes.

So in Typst a line's baseline-to-baseline advance is `cap_height + leading`, not
just `leading`. To reproduce an InDesign leading you subtract the cap-height:

```text
typst_leading = ID_leading − cap_height
```

### b. Paragraph spacing is combined differently, and has no leading

- **InDesign adds** the previous paragraph's Space After to the next paragraph's
  Space Before. The baseline-to-baseline advance between two paragraphs is
  `ID_leading_next + SpaceAfter_prev + SpaceBefore_next`.
- **Typst collapses** adjacent block spacing to the larger of the two (like CSS
  margins), so put the whole gap in **one** property. And between two
  blocks/paragraphs there is **no leading** — only the line box plus the
  spacing: `cap_height_next + spacing`.

The practical consequence: the *visible* extra gap at a paragraph break is
`spacing − leading`, because within a paragraph the advance already includes
`leading`. If `spacing ≈ leading`, paragraphs look glued together. A bare
`space-md` (5.669pt) used as `spacing`, with leading ~7pt, produces a *negative*
extra gap — i.e. nothing.

## 2. The one formula

Both corrections reduce to a single rule. To reproduce any InDesign
baseline-to-baseline advance between element A (above) and element B (below):

```text
typst_gap = ID_advance − cap_height_of_B
          = (ID_leading_B + SpaceAfter_A + SpaceBefore_B) − cap_height_B
```

- **body → body** is `par.spacing`.
- **heading → body** is the heading block's `below` (B = body).
- **body → heading** is the heading block's `above` (B = heading).
- **line → line** within a paragraph (no space before/after) is
  `par.leading = ID_leading − cap_height`.

Because the *following* element's cap-height is subtracted, all `below` values
(B is always body) use the body cap-height, while `above` values use the
heading's own cap-height.

Express `above` / `below` in **points**, not `em`: an `em` in block spacing
resolves against the *surrounding* font size, not the block's own size, so it is
ambiguous. Keep `par.leading` in `em` so it scales for headings that wrap.

## 3. Measured constants (this project's fonts)

Cap-height is font- and size-specific. Measure it as the baseline advance with
zero added spacing, or back it out of a known advance.

```text
Font (use)                       cap-height   example
-------------------------------  ----------   ------------------
Body (font-body)                 ~0.64em      7.37pt at 11.5pt
Texturina (font-display, H2–H5)  ~0.70em      12.6pt at 18pt
UnifrakturCook (H1)              ~0.34em*     *blackletter (caveat)
```

To re-measure: render text and read `span["origin"][1]` (the baseline y) for two
adjacent lines/blocks; the delta minus the known gap is the cap-height.

## 4. InDesign source values

Read directly from `references/_extracted_idml/Resources/Styles.xml`
(1mm = 2.835pt). Do not guess these.

```text
Style              PointSize  Leading  SpaceBefore  SpaceAfter
-----------------  ---------  -------  -----------  ----------
BASIC TXT (body)   11.5       13       2.835        2.835
TITLE 1 (H1)       55         54       0            14.173
TITLE 2 (H2)       24         24       5.669        2.835
TITLE 3 (H3)       18         19       2.835        2.835
TITLE 4 (H4)       12         15       5.669        0
TITLE 5 (H5)       13         14       0            0
```

Target baseline advances (`= leading_next + after_prev + before_next`), used to
calibrate the Typst values:

```text
Transition     computation             target
-------------  ----------------------  ------
body → body    13 + 2.835 + 2.835      18.67
H1 → body      13 + 14.173 + 2.835     30.01
H2 → body      13 + 2.835 + 2.835      18.67
H3 → body      13 + 2.835 + 2.835      18.67
H4 → body      13 + 0 + 2.835          15.84
H5 → body      13 + 0 + 2.835          15.84
body → H2      24 + 2.835 + 5.669      32.50
body → H3      19 + 2.835 + 2.835      24.67
body → H4      15 + 2.835 + 5.669      23.50
body → H5      14 + 2.835 + 0          16.84
```

## 5. Applied Typst values (`src/document.typ`)

Body (`set par`):

```typ
set par(leading: 0.49em, spacing: 11.3pt)
// leading 0.49em -> 13pt intra-paragraph advance (ID leading 13)
// spacing 11.3pt -> 18.67pt inter-paragraph advance (= 11.3 + cap 7.37)
```

Headings (block `above` / `below`, in points):

```text
Level  above    below
-----  ------   ------
H1     1.2em    22.6pt
H2     15.7pt   5.9pt
H3     12.1pt   11.3pt
H4     15.1pt   8.5pt
H5     7.7pt    8.5pt
```

- **H1** `above` is kept modest, not the raw ~38pt InDesign lead-in: H1 is a
  page-top chapter title whose tall blackletter glyphs already fill the space,
  and the full value would only ever show mid-page.
- **H2** `below` is reduced from the nominal 11.3pt because the tapered rule and
  its 3pt lead-in are **in-flow** and consume ~5.4pt (InDesign draws the rule as
  a separate 7pt underline paragraph). A following `lede` claims 12.2pt above
  itself to reproduce the larger TITLE 2 → HIGHLIGHT transition.
- **H3** rule trails inline, so it costs no vertical space; `below` is the full
  11.3pt.
- **Highlight** uses `below: 14.1pt` before Basic Text, reproducing the source's
  21.50pt baseline advance. Highlight-styled bullets use their own tighter gap.

All values were verified to land within ~0.1pt of the §4 targets.

## 6. Adding or converting another style

1. Read the style's `PointSize`, `Leading`, `SpaceBefore`, `SpaceAfter` from
   `Styles.xml` (see the memory note "InDesign paragraph-style values").
2. Pick the cap-height for the style's font/size (§3), or measure it.
3. `leading = ID_leading − cap_height` (keep in `em` if the text may wrap).
4. Gap to the **following** element (usually body):
   `below = (13 + SpaceAfter_thisStyle + 2.835) − 7.37`.
5. Gap **before** it from body:
   `above = (ID_leading_thisStyle + 2.835 + SpaceBefore_thisStyle) − cap_height_thisStyle`.
6. If the block has an in-flow rule/graphic below the text, subtract that
   element's height from `below` (see H2).
7. Render and measure to confirm (§7); adjust by the observed error.

The constants in `src/spacing.typ` (`space-md` = 5.669pt, etc.) are the InDesign
SpaceBefore/After amounts — the *visible* gaps. A paragraph/block `spacing` must
be `leading + that amount` to actually show one.

## 7. Verifying

Render a probe document and read the baselines with PyMuPDF:

```python
import fitz

d = fitz.open("output/probe.pdf")
prev = None
for b in d[0].get_text("dict")["blocks"]:
    for l in b.get("lines", []):
        for s in l["spans"]:
            if s["text"].strip():
                y = s["origin"][1]
                delta = None if prev is None else round(y - prev, 2)
                print(round(y, 2), delta, s["text"][:30])
                prev = y
```

Compare the deltas to the §4 targets. A probe with body text, then each heading
level between body paragraphs, exposes every transition at once.

## 8. Caveats

- **H1 (blackletter).** UnifrakturCook reports a small cap-height but draws
  glyphs well above the line box, so its measured advance does not follow the
  clean formula. Its `above` is set by eye. Tall display faces in general may
  need `text(top-edge: "bounds")` so spacing lands where the number says.
- **In-flow rules/graphics.** Anything drawn below the text *inside* a heading
  block (H2's tapered rule) adds to the block height and therefore to the gap;
  reduce `below` to compensate, or draw the decoration out of flow.
- **Leading scales; spacing does not.** `par.leading` is `em` so wrapped
  headings get proportional line spacing. `above` / `below` / `spacing` are
  points, matched to the body context they border.
- **Container edges.** A heading at the top of a page or column has its `above`
  discarded (spacing is dropped at a container start), so page-top titles are
  unaffected by their `above` value.
