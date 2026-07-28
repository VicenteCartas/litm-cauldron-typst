// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Inline elements & small blocks: tags, key words, lede, narration, sidebar.
// =============================================================================

#import "colors.typ": *
#import "fonts.typ": *
#import "spacing.typ": *
#import "assets.typ": asset-media, litm-assets

// --- Tags (the highlighter "marker swipe" behind a tag word) ----------------
// In the books, tags are italic words with a thick translucent colored marker.
// The source draws it as an InDesign UNDERLINE of ABSOLUTE weight, measured at
// 9pt centred 3pt above the baseline on every tag of every size (verified at 11,
// 11.5, 18 and 19pt). So the band is a fixed +7.5pt..-1.5pt around the baseline,
// with square corners and no extent. A `top-edge: "cap-height"` band instead
// scales with the font: it happens to be exact at 11.5pt but sits 0.33pt short at
// 11pt and runs far too tall on display-sized tags.
#let tag-band-top = 7.5pt
#let tag-band-bottom = -1.5pt

#let tag(body, fill: tag-yellow) = {
  highlight(
    fill: fill,
    top-edge: tag-band-top,
    bottom-edge: tag-band-bottom,
    extent: 0pt,
    radius: 0pt,
  )[#text(style: "italic")[#body]]
}

#let power-tag(body) = tag(body, fill: tag-yellow) // yellow power tag
#let green-tag(body) = tag(body, fill: tag-green) // green power tag
#let story-tag(body) = tag(body, fill: tag-red) // red story tag

// --- Weakness marker: the down double-chevron. The full provider uses the
// extracted hand-drawn source art; the portable provider draws a simplified
// double-chevron. It gets its own orange box in `weakness-tag` because a leading
// box is not painted by `highlight`.
#let weakness-chevron(down: true) = context {
  let source = litm-assets.get().icons.weakness_chevron
  let art = if source != none {
    asset-media(source, width: 6.2pt, label: "weakness chevron")
  } else {
    box(width: 6.2pt, height: 6.8pt, curve(
      stroke: 0.8pt + gold-rule,
      fill: none,
      curve.move((0.4pt, 0.6pt)),
      curve.line((3.1pt, 3.0pt)),
      curve.line((5.8pt, 0.6pt)),
      curve.move((0.4pt, 3.2pt)),
      curve.line((3.1pt, 5.6pt)),
      curve.line((5.8pt, 3.2pt)),
    ))
  }
  box(baseline: 0.1em, if down { art } else { rotate(180deg, art) })
}

// A weakness tag: an orange italic marker led by the down chevron. Typst's
// `highlight` does NOT paint behind a LEADING inline box, so the chevron can't
// simply sit inside the tag's fill -- it carries its OWN orange box (matching the
// tag's cap-height..baseline-1.5pt band) that abuts the tag seamlessly, exactly
// as the source draws it (an orange rect + the tag underline). In a list only the
// FIRST tag takes the chevron -- pass `chevron: false` for the rest.
#let weakness-tag(body, chevron: true) = {
  let lead = if chevron {
    // The badge repeats the tag band exactly: same absolute height, same 1.5pt
    // drop below the baseline, so the two fills read as one stripe. `outset`
    // extends the orange a hair to the right so it overlaps the highlight's left
    // edge -- otherwise the two abutting fills render a thin seam line.
    //
    // The chevron is `place`d rather than laid out in flow. Typst gives a box the
    // baseline of its INLINE content instead of its own bottom edge, so an
    // in-flow chevron handed the badge the glyph's baseline and dropped the whole
    // band ~2pt below the tag it is supposed to abut. Out of flow the box keeps
    // its bottom-edge baseline and the shift lands it exactly on the highlight,
    // which is why the width has to be stated explicitly too.
    box(
      fill: tag-orange,
      height: tag-band-top - tag-band-bottom,
      width: 6.2pt + 2.3pt,
      baseline: -tag-band-bottom,
      outset: (right: 0.5pt),
      place(center + horizon, weakness-chevron()),
    )
  }
  tag(fill: tag-orange)[#lead#body]
}

// A status: a tagged word with a numeric tier, e.g. status[burning][3]. Statuses
// use the green tag fill (the source shows statuses in green, not orange).
#let status(body, tier: none, fill: tag-green) = {
  tag(fill: fill)[#body#if tier != none [-#tier]]
}

// A limit: the red story tag "limit" with its tier shield sitting ON the red
// band. The badge is the isolated red shield, so the band extends under it and
// peeks through the shield's transparent corners, as in the source. The shield
// is a bit taller/wider than the band and pokes out; the band abuts the label
// tag seamlessly (outset overlap). With a `tier`, the numberless shield is used
// and the numeral is drawn in cream on top (one asset serves any tier); with no
// tier the baked "4" badge is used. `italic: false` gives an upright label (the
// page-23 challenge "LIMIT", Texturina bold; page 6's "limit" stays italic).
#let limit-tag(body, tier: none, italic: true) = context {
  let icons = litm-assets.get().icons
  let shield = if tier == none {
    assert(icons.limit_badge != none, message: "selected asset provider has no limit badge")
    asset-media(icons.limit_badge, height: 1.16em, label: "limit badge")
  } else {
    let source = icons.named.limit_shield
    assert(source != none, message: "selected asset provider has no limit shield")
    let base = asset-media(source, height: 1.16em, label: "limit shield")
    let bw = measure(base).width
    box(width: bw, height: 1.16em, {
      place(horizon + center, base)
      place(horizon + center, dy: -0.04em, font-display(
        weight: w-black, size: 0.72em, fill: rgb("#e3d2c1"),
      )[#tier])
    })
  }
  let sw = measure(shield).width
  let styled = if italic { text(style: "italic")[#body] } else { body }
  highlight(
    fill: tag-red, top-edge: tag-band-top, bottom-edge: tag-band-bottom, extent: 0pt, radius: 0pt,
  )[#styled]
  box(
    fill: tag-red,
    height: tag-band-top - tag-band-bottom,
    baseline: -tag-band-bottom,
    outset: (left: 0.5pt),
    width: sw - 0.5pt,
    place(left + horizon, dx: 1.47pt, dy: -0.74pt, shield),
  )
}

// --- Inline icons -----------------------------------------------------------
// `inline-icon` drops any image onto the text baseline -- use it for YOUR OWN
// custom icons (pass a path). For the bundled, extracted licensed icons use
// `icon(name)` below: each is defined ONCE here, so they are reused everywhere
// and never redrawn or re-pathed ad hoc.
#let inline-icon(path, size: 1.2em, baseline: 20%, dy: 0pt) = box(
  baseline: baseline,
  move(dy: dy, asset-media(path, height: size, label: "inline-icon path")),
)

// Public icon names map to semantic provider keys rather than filenames. This
// keeps one canonical definition for both the portable and full providers.
#let _icon-keys = (
  success: "success",
  "success-consequence": "success_consequence",
  consequence: "consequence",
  backpack: "backpack",
  scratch: "scratch",
  origin: "origin",
  adventure: "adventure",
  greatness: "greatness",
  dice: "dice",
  "die-1": "die_1",
  "die-2": "die_2",
  "die-3": "die_3",
  "die-4": "die_4",
  "die-5": "die_5",
  "die-6": "die_6",
  skippable: "skippable",
  "solo-coop": "solo_coop",
  "core-revelation": "core_revelation",
  "lore-revelation": "lore_revelation",
  "secret-torch": "secret_torch",
  "countdown-limit": "countdown_limit",
  "limit-shield": "limit_shield",
)
#let icon(name, size: 1.2em, baseline: 20%, dy: 0pt) = context {
  assert(name in _icon-keys, message: "unknown icon: " + name)
  let source = litm-assets.get().icons.named.at(_icon-keys.at(name))
  assert(source != none, message: "selected asset provider has no icon named " + name)
  inline-icon(source, size: size, baseline: baseline, dy: dy)
}

// --- Key word (inline ALL-CAPS label, e.g. "NOTABLE RESIDENTS") -------------
#let key-word(body) = font-display(
  weight: w-extrabold,
  size: 12pt,
  tracking: 0.025em,
)[#upper(body)]

// --- Entry title (the InDesign TITLE 3 / H3 style, as a reusable title) ------
// Repeating entry titles (recipe / crafting name, stat-block names) use the
// InDesign TITLE 3 paragraph style (Texturina ExtraBold, Dark Red, 18pt), often
// with a couple of character overrides — e.g. the recipe / crafting name is
// TITLE 3 recoloured Dark Brown at 17pt. They render as a styled title, not a
// Typst `heading`, so they never gain the H3 rule or land in the outline. The
// space-after is baked in (see spacing.typ) so callers never hand-tune it.
#let entry-title(
  body,
  size: 18pt,
  fill: dark-red,
  weight: w-extrabold,
  style: "normal",
  font: auto,
  below: space-md,
) = {
  let styled = if font == auto {
    font-display(weight: weight, style: style, size: size, fill: fill)[#body]
  } else {
    text(font: font, weight: weight, style: style, size: size, fill: fill)[#body]
  }
  block(below: below, styled)
}

// --- Themebook title (InDesign "Title Themebook", 45pt blackletter) ----------
// The big UnifrakturCook title shared by the themebook headers AND the journey
// page (both are the InDesign "Title Themebook" style). `fill` recolours it
// (deep-brown on parchment, cream over dark art); `top-edge` is "bounds" when a
// line sits just above the title (to catch the blackletter ascender overflow),
// or "cap-height" otherwise.
#let themebook-title(
  body,
  fill: deep-brown,
  size: 45pt,
  leading: 0.75em,
  top-edge: "cap-height",
  bottom-edge: "baseline",
) = context {
  // InDesign leads these blackletter titles ~solid (Titles:TITLE 1 is 55/54,
  // Themebooks:Title Themebook is 45/45). Typst line advance = cap-height +
  // leading, and UnifrakturCook's cap-height is ~0.24em, so ~0.75em lands the
  // baseline-to-baseline advance at ~the point size. Without an explicit leading
  // a wrapped title inherits the body leading and the lines sit too close.
  set text(
    font: font-family("blackletter"),
    weight: w-bold,
    size: size,
    fill: fill,
    top-edge: top-edge,
    bottom-edge: bottom-edge,
  )
  set par(leading: leading)
  body
}

// --- Kicker (a short all-caps lead-in line that opens an intro / lede) -------
// The small red, all-caps opener above a lede (e.g. the "Way of Magic" intro).
// `indent` gives the paragraph a small left inset (the reference lede sits ~8pt
// in from the body column). `below` is space-xl because the lede that follows is
// 14pt and its bracket/ascender ink overflows upward into the gap.
#let kicker(body, indent: 0pt) = block(below: space-xl, {
  set par(leading: 0.45em)
  pad(left: indent, font-display(weight: w-black, size: 10pt, fill: dark-red, tracking: 0.03em)[#upper(body)])
})

// --- Lede / "Highlight" intro paragraph -------------------------------------
// The Highlight paragraph style. InDesign gives it SpaceAfter 5.669pt (space-md)
// and the following Basic Text has SpaceBefore 2.835pt. Typst block spacing
// replaces the following line's leading, so `below` folds those values back in;
// 14.1pt yields the source's 21.50pt Highlight-to-body baseline advance.
// `above` also accounts for TITLE 2's separate 7pt underline paragraph. It only
// wins when the preceding block claims less space, so H1/drop-cap compositions
// and other larger title gaps remain unchanged.
#let lede(body, fill: ink, below: 14.1pt) = block(above: 12.2pt, below: below, font-display(
  weight: w-semibold,
  size: 14pt,
  fill: fill,
)[#body])

// --- Drop-cap lede (the "Highlight" paragraph that opens a chapter) ----------
// Takes the paragraph as a STRING; the first letter becomes a large initial and
// the following lines wrap around it, then the paragraph continues full width.
#let dropcap(
  s,
  lines: 3,
  size: 16pt,
  leading: 8pt,
  fill: ink,
  font: auto,
  weight: w-semibold,
  cap-size: 70pt,
  cap-fill: dark-red,
  cap-font: auto,
  cap-weight: w-semibold,
  cap-dy: 0pt,
  gap: 0pt,
  cap-hang: 0pt,
) = {
  let bstyle(c) = if font == auto {
    font-display(weight: weight, size: size, fill: fill)[#c]
  } else {
    text(font: font, weight: weight, size: size, fill: fill)[#c]
  }
  // Generous space above and below so the lede sits apart from the title and
  // the body without callers adding spacing by hand.
  block(above: 0.7cm, below: 0.6cm, layout(bounds => context {
    let clusters = s.clusters()
    if clusters.len() == 0 {
      []
    } else {
      let first = clusters.first()
      let rest = clusters.slice(1).join("")
      let cap = if cap-font == auto {
        font-display(weight: cap-weight, size: cap-size, fill: cap-fill)[#first]
      } else {
        text(font: cap-font, weight: cap-weight, size: cap-size, fill: cap-fill)[#first]
      }
      let capw = measure(cap).width
      let lh = measure(bstyle("Xg")).height + leading

      // Greedy line-break the first region (width reduced by the cap, but
      // widened back by `cap-hang` when the cap hangs into the margin).
      let words = rest.split(" ")
      let maxw = bounds.width - capw - gap + cap-hang
      let first-lines = ()
      let cur = ()
      let idx = 0
      let filled = false
      while idx < words.len() and not filled {
        let w = words.at(idx)
        let trial = (..cur, w).join(" ")
        if cur.len() == 0 or measure(bstyle(trial)).width <= maxw {
          cur.push(w)
          idx += 1
        } else {
          first-lines.push(cur.join(" "))
          cur = ()
          if first-lines.len() >= lines { filled = true }
        }
      }
      if not filled {
        if cur.len() > 0 { first-lines.push(cur.join(" ")) }
        idx = words.len()
      }
      let overflow = words.slice(idx).join(" ")

      // Match the continuation's spacing to the line leading so the text flows
      // straight on with no gap, and trim the cap box to the text height.
      set par(spacing: leading)
      set block(spacing: leading)
      grid(
        columns: (capw + gap - cap-hang, 1fr),
        box(height: lh * lines - leading, place(top + left, dx: -cap-hang, dy: cap-dy, cap)),
        par(leading: leading, justify: false)[
          #first-lines.map(l => bstyle(l)).join(linebreak())
        ],
      )
      if overflow != none and overflow.trim() != "" {
        par(leading: leading, justify: false)[#bstyle(overflow)]
      }
    }
  }))
}


// --- Narration box (read-aloud text on a framed parchment note) --------------
// `bg: auto` uses the selected provider's narration frame. The full provider's
// extracted parchment bleeds `bleed-l`/`bleed-r` beyond the Kalam text; the
// portable provider draws a simple framed panel at the same measured size.
// Passing `bg` explicitly swaps in another frame (the full showcase uses a
// taller source for page 33).
#let narration(body, bg: auto, bleed-l: 18pt, bleed-r: 5pt, pad-y: 13pt, leading: 0.42em) = block(width: 100%, spacing: 0.8em, layout(size => context {
  let source = if bg == auto { litm-assets.get().frames.narration } else { bg }
  let inner = block(width: size.width, {
    set par(leading: leading, spacing: 14pt) // Kalam 13pt: ~15pt advance, ~23.5pt between paragraphs
    font-note(size: 13pt, fill: ink)[#body]
  })
  let h = measure(inner).height + 2 * pad-y
  box(width: size.width, height: h, {
    place(top + left, dx: -bleed-l, if source != none {
      asset-media(
        source,
        width: size.width + bleed-l + bleed-r,
        height: h,
        fit: "stretch",
        label: "narration bg",
      )
    } else {
      rect(
        width: size.width + bleed-l + bleed-r,
        height: h,
        fill: paper-warm,
        stroke: 0.8pt + panel-taupe,
        radius: 4pt,
      )
    })
    place(top + left, dy: pad-y, inner)
  })
}))

// --- GM / flavor quote (handwritten, centered) ------------------------------
#let quote-note(body) = block(
  width: 100%,
  spacing: 0.6em,
  align(center, font-note(size: 13pt, fill: deep-brown)[#body]),
)

// --- Sidebar (beige boxed aside; handwritten title + body) ------------------
#let sidebar(title: none, body) = block(
  width: 100%,
  breakable: false,
  fill: panel-light,
  stroke: 1pt + panel-taupe,
  radius: 6pt,
  inset: (x: 14pt, y: 12pt),
  spacing: 1em,
  {
    if title != none {
      block(spacing: 0.4em, font-hand-brush(
        size: 20pt,
        fill: dark-red,
        tracking: 0.01em,
      )[#title])
    }
    font-hand(size: 15pt, fill: deep-brown)[#body]
  },
)
