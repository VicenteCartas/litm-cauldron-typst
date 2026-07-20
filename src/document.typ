// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Page setup, running footer, and the TITLE 1–5 heading hierarchy.
// =============================================================================

#import "colors.typ": *
#import "fonts.typ": *
#import "assets.typ": asset-media, portable-assets, litm-assets

// H3 trailing-rule length -- the source uses a FIXED length per layout (~134pt on
// standard pages, ~94pt on the narrower themebook spreads), NOT a fill-to-edge
// length. `art-page` overrides this for themebook pages; the show rule
// only caps it to the column so it never overflows.
#let h3-rule-len = state("litm-h3-rule-len", 134pt)
// H2 underline length. The reference H2 rules are HAND-PLACED brushes that vary
// per page (~226-299pt, NOT a consistent auto-rule), so this is overridable per
// page like h3-rule-len; `auto` = the asset's natural length (~257pt) capped to
// the column.
#let h2-rule-len = state("litm-h2-rule-len", auto)

// Scope per-section rule lengths without exposing mutable state to authors.
#let heading-rules(body, h2: none, h3: none) = context {
  let previous-h2 = h2-rule-len.get()
  let previous-h3 = h3-rule-len.get()
  if h2 != none { h2-rule-len.update(h2) }
  if h3 != none { h3-rule-len.update(h3) }
  body
  if h2 != none { h2-rule-len.update(previous-h2) }
  if h3 != none { h3-rule-len.update(previous-h3) }
}

// --- Heading rule ----------------------------------------------------------
// The official heading rule is a hand-drawn vector the designer made with the
// pen tool (a closed path filled dark red), not an image asset. This redraws
// the same shape: a horizontal stroke tapered to points at both ends. With a
// `rule-image` it instead stretches the extracted brush stroke to `length` x
// `height` (measured off the reference: the H3 rule is 4.04pt thick, the H2 rule
// ~5.67pt), so the same asset serves both by passing a different `height`.
#let heading-rule(length, rule-image: none, thickness: 2.4pt, fill: dark-red, height: 5pt) = {
  if rule-image != none {
    asset-media(
      rule-image,
      width: length,
      height: height,
      fit: "stretch",
      label: "heading-rule rule-image",
    )
  } else {
    let taper = calc.min(12pt, length / 3)
    polygon(
      fill: fill,
      (0pt, thickness / 2),
      (taper, 0pt),
      (length - taper, 0pt),
      (length, thickness / 2),
      (length - taper, thickness),
      (taper, thickness),
    )
  }
}

// --- Heading hierarchy (TITLE 1–5) ------------------------------------------
#let apply-headings(rule-image: none, h2-rule-image: none, body) = {
  // H1 — UnifrakturCook blackletter, 55pt, deep brown, left-aligned.
  // InDesign TITLE 1: 55pt / leading 54 / before 0 / after 14.173.
  show heading.where(level: 1): it => block(
    width: 100%,
    above: 1.2em,
    below: 22.6pt,
    font-blackletter(
      weight: w-bold,
      size: 55pt,
      fill: deep-brown,
    )[#it.body],
  )

  // H2 — Texturina Bold, 24pt, ALL CAPS, dark red, with the tapered rule below.
  // InDesign TITLE 2: 24pt / leading 24 / before 5.669 / after 2.835.
  // The rule + its 3pt lead-in are in-flow here (InDesign draws it as a
  // decoration), so `below` is reduced by ~5.4pt to keep the title-to-body
  // advance at the InDesign 18.67pt. `above` = body gap 11.3 + before 5.669.
  show heading.where(level: 2): it => block(above: 15.7pt, below: 5.9pt, {
    font-display(weight: w-bold, size: 24pt, fill: dark-red)[
      #upper(it.body)
    ]
    v(3pt, weak: true)
    // The rule is the DELICATE H2 brush (heading-rule-h2.png) at its natural length
    // (~257pt, 4.4pt peak) capped to the column -- NOT stretched to the full width
    // (over-long) and NOT the thicker H3 inline brush (user: "longer ... a different
    // art asset"). The source rules are hand-placed and vary per page (~226-299pt),
    // so `h2-rule-len` overrides the natural default per page (see the example).
    layout(size => context {
      let target = h2-rule-len.get()
      if h2-rule-image != none {
        let nat = measure(image(h2-rule-image, height: 4.4pt)).width
        image(h2-rule-image, width: calc.min(if target == auto { nat } else { target }, size.width))
      } else {
        heading-rule(calc.min(if target == auto { 252pt } else { target }, size.width), rule-image: rule-image, height: 5.67pt)
      }
    })
  })

  // H3 — Texturina ExtraBold, 18pt, dark red. The tapered rule trails the title
  // inline, so on a wrapped (multi-line) title it follows the last line rather
  // than sitting to the right of the whole block.
  // InDesign TITLE 3: 18pt / leading 19 / before 2.835 / after 2.835.
  // `above` = body gap 11.3 + before 2.835. `below` folds the following line's
  // leading into the InDesign `after 2.835` so the title-to-content advance is
  // ~15.8pt (a bare 11.3 left it too loose).
  show heading.where(level: 3): it => context {
    let target = h3-rule-len.get()
    block(above: 12.1pt, below: 11.3pt, layout(size => {
      let title = font-display(weight: w-extrabold, size: 18pt, fill: dark-red)[#it.body]
      // The rule is a FIXED length (`target`), capped to the column so a long
      // title never pushes it off the edge -- matching the source, where the rule
      // is a constant length per page, not a fill-to-edge remainder.
      let rl = calc.min(target, size.width - measure(title).width - 3pt)
      title
      if rl > 12pt {
        h(3pt)
        box(baseline: -2.5pt, heading-rule(rl, rule-image: rule-image, height: 3.5pt))
      }
    }))
  }

  // H4 — Texturina Medium, ALL CAPS, tracked, muted mauve. No rule.
  // InDesign TITLE 4: 12pt / leading 15 / before 5.669 / after 0.
  // `above` = body gap 11.3 + before 5.669.
  show heading.where(level: 4): it => block(
    above: 15.1pt,
    below: 8.5pt,
    font-display(
      weight: w-medium,
      size: 12pt,
      fill: dark-red-soft,
      tracking: 0.06em,
    )[#upper(it.body)],
  )

  // H5 — Texturina Italic, 13pt, bright red, tracked.
  // InDesign TITLE 5: 13pt / leading 14 / before 0 / after 0.
  // `above` = body gap 11.3 (no InDesign space-before).
  show heading.where(level: 5): it => block(
    above: 7.7pt,
    below: 8.5pt,
    font-display(
      style: "italic",
      size: 13pt,
      fill: red,
      tracking: 0.05em,
    )[#it.body],
  )

  body
}

// --- Running footer ---------------------------------------------------------
// The book title for the footer, published as state so full-bleed pages (which
// must set their own footer) can reuse it without threading it through calls.
#let litm-running = state("litm-running", none)
#let litm-paper-image = state("litm-paper-image", none)
#let litm-paper-fill = state("litm-paper-fill", paper)

// The running footer: "30 | LEGEND IN THE MIST - <running>", matching the
// InDesign C-POSITIVE master: a 14pt page number, a 12pt bold "|", then the 9pt
// tracked title, all in black. On content pages (`rule: true`) the number sits
// 27.2pt left of the text margin (outboard, in the margin) and a faint white
// brush stroke runs from past the title out to the right margin. The portable
// provider substitutes a thin rule. `fill` recolours it for footers over dark
// art; `bar` (the "|") follows `fill` unless overridden.
#let book-footer(fill: ink, bar: auto, rule: false) = context {
  let n = counter(page).get().first()
  let bar = if bar == auto { fill } else { bar }
  let rule-art = litm-assets.get().rules.footer
  let row = font-display(fill: fill)[#text(size: 14pt)[#n]#h(7.4pt)#text(
    size: 12pt,
    weight: "bold",
    fill: bar,
  )[|]#h(7.9pt)#text(size: 9pt, tracking: 0.1em)[#upper[Legend in the Mist - #litm-running.get()]]]
  if not rule {
    block(row)
  } else {
    block(box(width: 100%, height: 14pt, {
      place(left + horizon, dx: -27.2pt, dy: 9.8pt, row)
      place(right + horizon, dx: -3.3pt, dy: 12.0pt, if rule-art != none {
        asset-media(rule-art, width: 269pt, label: "footer rule")
      } else {
        line(length: 269pt, stroke: 0.7pt + fill.transparentize(55%))
      })
    }))
  }
}

// --- The book template ------------------------------------------------------
// Wrap a document with:  #show: litm-book.with(title: "...", running: "...")
#let litm-book(
  title: "[Sample Title]",
  running: none,
  assets: portable-assets,
  typography: portable-fonts,
  paper-image: auto,
  paper-fill: paper,
  rule-image: auto,
  h2-rule-image: auto,
  body,
) = {
  let typography = validate-fonts(typography)
  let running-title = if running != none { running } else { title }
  let paper-image = if paper-image == auto { assets.papers.book } else { paper-image }
  let h3-rule-image = if rule-image == auto { assets.rules.heading_h3 } else { rule-image }
  let h2-rule-image = if h2-rule-image == auto { assets.rules.heading_h2 } else { h2-rule-image }

  set document(title: title)

  set page(
    width: 8.5in,
    height: 11in,
    margin: (top: 2cm, bottom: 2.4cm, x: 1.8cm),
    fill: if paper-image == none { paper-fill } else { none },
    background: if paper-image != none {
      place(top + left, asset-media(
        paper-image,
        width: 100%,
        height: 100%,
        fit: "stretch",
        label: "litm-book paper-image",
      ))
    },
    footer: book-footer(rule: true),
  )

  // Body text defaults.
  set text(font: typography.body, size: 11.5pt, fill: ink, lang: "en")
  // InDesign body: 11.5pt / leading 13 / space before+after 2.835 each. Typst
  // `leading` is the gap ABOVE the cap-height line box (~7.37pt here), not the
  // baseline-to-baseline, so leading = 13 - 7.37 -> 0.49em yields a 13pt advance.
  // `spacing` (paragraph/block gap) = leading + (before + after) = 5.63 + 5.67 =
  // 11.3pt, reproducing InDesign's 18.67pt inter-paragraph baseline advance.
  // Full derivation: docs/InDesignConversionToTypst.md.
  set par(leading: 0.49em, spacing: 11.3pt, justify: false)

  // Bullet lists in the LitM body style. Markers are ink (black) to match the
  // source on light pages (it uses black bullets regardless of the item's own
  // colour). On a dark background wrap the list in `set text(fill: paper)` +
  // `set list(marker: text(fill: paper)[•])` for the light-marker variant.
  set list(marker: text(fill: ink)[•], indent: 2pt, body-indent: 6pt)

  show: apply-headings.with(rule-image: h3-rule-image, h2-rule-image: h2-rule-image)

  litm-running.update(running-title)
  litm-paper-image.update(paper-image)
  litm-paper-fill.update(paper-fill)
  litm-assets.update(assets)
  litm-fonts.update(typography)
  body
}
