// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Themed content blocks: themebook, theme kit, challenge, action, vignette.
// =============================================================================

#import "colors.typ": *
#import "fonts.typ": *
#import "spacing.typ": *
#import "assets.typ": asset-media, litm-assets
#import "elements.typ": *
#import "document.typ": heading-rule, book-footer, heading-rules, litm-paper-fill, litm-paper-image

// Media parameters consistently accept content, Typst 0.15 paths, or legacy
// path strings. This local alias keeps existing call sites concise.
#let _media(value, width: auto, height: auto, fit: "cover") = {
  asset-media(value, width: width, height: height, fit: fit)
}

#let _required-asset(value, label) = {
  assert(value != none, message: "selected asset provider has no " + label)
  value
}

// --- Might (theme type) info -------------------------------------------------
// One place to map a theme's might -- "origin", "adventure", "greatness", or
// "variable" -- to its accent colour, glyph, name-border flourish, and labels.
#let might-info(kind) = {
  assert(type(kind) == str and lower(kind) in ("origin", "adventure", "greatness", "variable"),
    message: "might must be origin, adventure, greatness, or variable")
  let k = lower(kind)
  if k == "adventure" {
    (color: adventure, icon: "adventure", underline: "red", label: "Adventure")
  } else if k == "greatness" {
    (color: greatness, icon: "greatness", underline: "blue", label: "Greatness")
  } else if k == "variable" {
    (color: gold-rule, icon: "variable", underline: "mustard", label: "Variable Might")
  } else {
    (color: origin, icon: "origin", underline: "green", label: "Origin")
  }
}

// The might glyph(s) in cream (`-light`) or the might colour (`-color`): leaf / swords /
// crown, or all three side by side for variable might.
#let might-glyph(kind, height: 12pt, colored: false) = context {
  let icons = litm-assets.get().icons
  let sources = if colored { icons.might_color } else { icons.might_light }
  let glyph(name, glyph-height) = _media(
    _required-asset(sources.at(name), name + " might glyph"),
    height: glyph-height,
  )
  if lower(kind) == "variable" {
    grid(
      columns: 3, column-gutter: 1.5pt, align: horizon,
      ..("origin", "adventure", "greatness").map(name => glyph(name, height * 0.66)),
    )
  } else {
    let name = might-info(kind).icon
    glyph(name, height)
  }
}

// A filled disc in the might colour with the might glyph(s) in cream.
#let might-badge(kind, size: 32pt) = box(baseline: 34%, circle(
  radius: size / 2, fill: might-info(kind).color, inset: 0pt,
  align(center + horizon, might-glyph(kind, height: size * 0.52)),
))

// --- Themebook title ---------------------------------------------------------
// A character-theme header: the might eyebrow, the badge + blackletter name, the
// name-border flourish, and the "+"-joined examples, then `body`. `might` is
// "origin", "adventure", "greatness", or "variable"; `eyebrow` defaults to
// "<Might> Themebook". Left-aligned to sit in a text column beside a page image.
#let themebook(
  name: [Theme Name],
  might: "origin",
  eyebrow: auto,
  examples: (),
  body,
) = context {
  let info = might-info(might)
  let flourish = litm-assets.get().flourishes.themebook.at(info.underline)
  let eb = if eyebrow == auto { info.label + " Themebook" } else { eyebrow }
  block(breakable: false, width: 100%, spacing: 0.9em, {
    pad(left: 31pt, font-display(style: "italic", size: 14pt, fill: info.color)[#eb])
    v(space-lg)
    // Variable might has NO single badge (it spans all three), so the source shows the
    // blackletter name alone; the other mights get their colour badge before the name.
    // Keep the name in a badge-height box so it sits at the same height as the badged pages.
    if lower(might) == "variable" {
      box(height: 34pt, align(horizon, themebook-title(name)))
    } else {
      grid(
        columns: (auto, auto), column-gutter: 9pt, align: horizon,
        move(dy: -12pt, might-badge(might, size: 34pt)),
        themebook-title(name),
      )
    }
    // Name-border flourish (the flat line + the left scroll that wraps up around
    // the badge, composited from the reference), overlaid behind the header so it
    // never consumes a line of flow space.
    place(dx: -51pt, dy: -113pt, _media(
      _required-asset(flourish, info.underline + " themebook flourish"),
      width: 430pt,
    ))
    v(15pt)
    if examples.len() > 0 {
      v(1pt)
      font-display(
        weight: w-black, size: 10pt, tracking: 0.05em,
        fill: info.color.darken(15%),
      )[#upper(examples.join("  +  "))]
    }
  })
  body
}

// --- Lettered question list (A, B, C ... badges) -----------------------------
#let _letter-badge(ch) = box(baseline: 20%, box(
  fill: panel-taupe, radius: 2pt, inset: (x: 3.5pt, y: 1.2pt),
  font-display(weight: w-bold, size: 8.5pt, fill: paper)[#ch],
))
#let question-list(..items, first-bold: true) = block(spacing: 0.7em, {
  for (i, it) in items.pos().enumerate() {
    block(spacing: 0.5em, grid(
      columns: (auto, 1fr), column-gutter: 6pt, align: (left + horizon, left + top),
      _letter-badge(str.from-unicode(65 + i)),
      if i == 0 and first-bold { text(weight: w-bold)[#it] } else { it },
    ))
  }
})

// --- Checkbox list (e.g. Special Improvements) -------------------------------
#let _checkbox = rect(
  width: 9pt, height: 9pt, radius: 1.5pt, fill: none, stroke: 0.9pt + panel-shadow,
)
#let checklist(..items) = block(spacing: 0.7em, {
  // A native list with the checkbox as its marker: the marker rides the FIRST line and
  // the body wraps with a hanging indent, so every text line tabulates at the same x
  // (never under the box). `body-indent` is the tight gap after the box.
  set list(marker: move(dy: -0.6pt, _checkbox), indent: 0pt, body-indent: 2pt, spacing: 0.6em)
  for it in items.pos() {
    list.item(it)
  }
})

// A weakness tag list: `weakness-tag` owns the down chevron, so the FIRST tag
// leads with it (inside its orange fill) and the rest are plain orange pills.
#let weakness-line(tags) = (
  weakness-tag(tags.first()),
  ..tags.slice(1).map(t => weakness-tag(t, chevron: false)),
).join([, ])

// --- Theme kit card ----------------------------------------------------------
// A bundle: a coloured header (theme label + might glyph), a headline power tag,
// the power / weakness tag lists, a handwritten quest, and an optional
// "[Theme Special]: ..." line, with faint separators between the sections. Drop
// it into a grid to lay out a page of kits. `might` sets the colour + glyph.
// `frame` (an image path) draws the ornate extracted card frame behind the
// content instead of the plain coloured box (the box is used when `frame: none`).
#let theme-kit(
  might: "origin",
  theme-label: auto,
  power-title: [Power Tag A],
  power-tags: (),
  weakness-tags: (),
  quest: [Quest],
  special: none,
  width: 100%,
  frame: auto,
  bleed-l: 0pt,
  bleed-r: 0pt,
) = context {
  let info = might-info(might)
  let assets = litm-assets.get()
  // Each card's ornate frame is its might's colour (origin green / adventure red /
  // greatness purple); `auto` picks the selected provider's frame for the might.
  // `none` keeps the intentional plain coloured fallback.
  let frame = if frame == auto {
    if might in ("origin", "adventure", "greatness") {
      assets.frames.theme.at(might)
    } else {
      none
    }
  } else { frame }
  let label = if theme-label == auto { "[" + upper(info.label) + " THEME]" } else { theme-label }
  // Header row: the theme label is CENTRED (InDesign "Theme Kit Might" = CenterAlign)
  // with the might glyph hanging at the right.
  let header-inner = box(width: 100%, height: 14pt, {
    place(horizon + center, font-body(weight: w-semibold, size: 9.5pt, fill: paper-warm, tracking: 0.04em)[#label])
    place(horizon + right, might-glyph(might, height: 13.7pt))
  })
  // Faint section separator (the extracted wavy rule, "Separator Theme Kits"). The
  // measured card gives the separator sections ~25pt advance (vs 13pt within a section),
  // so it sits in generous space above and below.
  let sep(above: 6.5pt, below: 6.5pt) = if frame != none {
    block(above: above, below: below, align(center, _media(
      _required-asset(assets.rules.theme_separator, "theme separator"),
      width: 77.5%,
    )))
  } else { none }
  let special-marker = rect(
    width: 9.17pt, height: 9.17pt, radius: 1.5pt,
    fill: white, stroke: 0.75pt + rgb("#9d8b6f"),
  )
  // Parchment content, shared by the framed and the plain-box renderings.
  let body = {
    set align(center)
    set par(leading: 0.53em, justify: false)
    // "[Power Tag A]" = InDesign "Top Tag Theme Kit" (19pt, SpaceBefore 1.417, SpaceAfter
    // 4.252, centred). The measured card advances title->power ~31pt, so the title owns a
    // big `below`; the sections are 11pt "Base Tags" at 13pt leading, all centred.
    block(above: 0pt, below: 13pt, highlight(
      fill: tag-yellow, extent: 1.5pt, top-edge: tag-band-top, bottom-edge: tag-band-bottom, radius: 0pt,
    )[#font-display(weight: w-medium, style: "italic", size: 19pt, fill: ink)[#power-title]])
    block(text(size: 11pt)[#power-tags.map(t => tag(t)).join([, ])])
    if weakness-tags.len() > 0 {
      sep()
      block(text(size: 11pt)[#weakness-line(weakness-tags)])
    }
    sep(below: 3.1pt)
    block(font-note(size: 12pt, fill: deep-brown)[#quest])
    if special != none {
      // The source special is BASIC TXT Indent 5/-5: 11.5pt Labrada on 13pt
      // leading, centred, with a 9.17pt inline checkbox anchored 2pt upward.
      // Place the marker out of flow so it cannot inflate the first line.
      sep(above: 7.4pt, below: 5.01pt)
      move(dx: 3.2pt, block({
        set par(leading: 0.49em)
        place(top + left, dy: -0.02pt, special-marker)
        h(11.79pt)
        font-body(size: 11.5pt)[#special]
      }))
    }
  }
  if frame != none {
    let frame = _required-asset(frame, might + " theme frame")
    // Ornate extracted frame behind the content: the header sits over the coloured
    // bar, the body over the parchment. The frame stretches to the measured height,
    // and `bleed` lets the card spill past the column edges like the source.
    block(width: width, layout(size => context {
      let w = size.width + bleed-l + bleed-r
      // The header block is as tall as the green bar so the label CENTRES in it (nudged
      // down 1pt so it sits on the bar's centre, not its top); a negative `v` then pulls
      // the body back up so the title still sits just under the bar (the block height
      // alone would push the title too low). Body inset x:15pt so the tag lists wrap with
      // a margin like the source (not touching the side border); the 16.25pt bottom inset
      // leaves the source's ~13pt visible gap from special text to the frame edge.
      let inner = {
        block(width: 100%, height: 20pt, inset: (x: 11pt), place(horizon + center, dy: 1pt, header-inner))
        v(-4.5pt, weak: false)
        block(width: 100%, inset: (x: 15pt, top: 0pt, bottom: 16.25pt), body)
      }
      let h = measure(box(width: w, inner)).height
      box(width: size.width, height: h, place(top + left, dx: -bleed-l, box(width: w, height: h, {
        place(top + left, _media(frame, width: w, height: h, fit: "stretch"))
        place(top + left, box(width: w, inner))
      })))
    }))
  } else {
    block(breakable: false, width: width, stroke: 1.1pt + info.color, radius: 5pt, clip: true, {
      block(width: 100%, fill: info.color, inset: (x: 10pt, y: 4.5pt), header-inner)
      block(width: 100%, fill: paper-warm, inset: (x: 12pt, y: 10pt), body)
    })
  }
}

// --- Pre-made story theme card -----------------------------------------------
// A lighter kit (companions, treasures, items given to Heroes): a coloured
// header, a headline power tag, a few stacked power tags, and a weakness -- no
// quest or theme special. Pass `might: none` for the neutral, header-less card.
#let story-theme(
  might: "origin",
  theme-label: auto,
  power-title: [Power Tag A],
  power-tags: (),
  weakness-tags: (),
  width: 100%,
) = context {
  let info = if might != none { might-info(might) } else { none }
  let frame-key = if info != none { lower(might) } else { "neutral" }
  let frame = _required-asset(
    litm-assets.get().frames.story.at(frame-key),
    frame-key + " story frame",
  )
  // Header: the might-coloured label + glyph sit on the PARCHMENT (no coloured bar);
  // the neutral card has no header at all.
  let header = if info != none {
    let label = if theme-label == auto { "[" + upper(info.label) + " THEME]" } else { theme-label }
    box(width: 100%, height: 14pt, {
      place(horizon + center, font-body(weight: w-semibold, size: 9.5pt, fill: info.color, tracking: 0.04em)[#label])
      place(horizon + right, might-glyph(might, height: 13.7pt, colored: true))
    })
  } else { none }
  let body = {
    set par(leading: 0.56em, justify: false)
    block(above: 0pt, below: 12pt, highlight(
      fill: tag-yellow, extent: 1.5pt, top-edge: tag-band-top, bottom-edge: tag-band-bottom, radius: 0pt,
    )[#font-display(weight: w-medium, style: "italic", size: 19pt, fill: ink)[#power-title]])
    for p in power-tags {
      block(above: 0pt, below: 6pt, text(size: 11pt)[#tag(p)])
    }
    if weakness-tags.len() > 0 {
      block(above: 0pt, text(size: 11pt)[#weakness-line(weakness-tags)])
    }
  }
  // Ornate extracted frame behind the content, stretched to the measured height.
  block(width: width, layout(size => context {
    let inner = block(width: 100%, inset: (x: 13pt, top: if header != none { 10pt } else { 16pt }, bottom: 13pt), {
      set align(center)
      if header != none { header; v(9.5pt) }
      body
    })
    let content-h = measure(box(width: size.width, inner)).height
    // Keep the parchment art at its own aspect ratio; the content sits at the
    // top and any spare height falls below the tags (as in the reference).
    let frame-media = _media(frame)
    let nat = measure(frame-media)
    let frame-h = size.width * (nat.height / nat.width)
    let h = calc.max(content-h, frame-h)
    box(width: size.width, height: h, place(top + left, box(width: size.width, height: h, {
      place(top + left, _media(frame, width: size.width, height: h, fit: "stretch"))
      place(top + left, box(width: size.width, inner))
    })))
  }))
}

// --- Notched panel: a filled box with inverse-rounded (concave) corners, ----
// matching the InDesign "InverseRoundedCorner" shading used by the action
// grimoire example box and the [EFFECT] / EXTRA FEATS labels.
#let notched-box(body, fill: rgb("#c7bcab"), radius: 5.669pt, inset: 8pt, width: auto) = {
  // Concave corners are InDesign's InverseRoundedCorner -- a cubic that hugs the
  // edge then sweeps to the neighbouring edge (control points = the edge start +
  // the interior point r,r from the vertex), NOT a symmetric parabola (curve.quad
  // cut too deep, so the left/right protrusions read too long/pointed).
  let draw(inner, w, h) = box(width: w, height: h, {
    place(top + left, curve(
      fill: fill,
      curve.move((radius, 0pt)),
      curve.line((w - radius, 0pt)),
      curve.cubic((w - radius, 0pt), (w - radius, radius), (w, radius)),
      curve.line((w, h - radius)),
      curve.cubic((w, h - radius), (w - radius, h - radius), (w - radius, h)),
      curve.line((radius, h)),
      curve.cubic((radius, h), (radius, h - radius), (0pt, h - radius)),
      curve.line((0pt, radius)),
      curve.cubic((0pt, radius), (radius, radius), (radius, 0pt)),
      curve.close(),
    ))
    place(top + left, inner)
  })
  if width == auto {
    context {
      let inner = box(inset: inset, body)
      let m = measure(inner)
      draw(inner, m.width, m.height)
    }
  } else {
    layout(container => context {
      let cw = if type(width) == ratio { container.width * width } else { width }
      let inner = box(width: cw, inset: inset, body)
      let m = measure(inner)
      draw(inner, cw, m.height)
    })
  }
}

// --- Action grimoire: shared section banner (POWER / SUCCESS / CONSEQUENCES) -
// The EXTRACTED banner graphic (scripts/extract-icons.py, page 17): a bevelled
// ribbon with pointed / notched ends and a soft drop shadow, the cream
// letter-spaced label baked in, and -- for SUCCESS / CONSEQUENCES -- a white
// diamond holding a BARE star / skull at the left point (no doubled frame). One
// image per section, placed at the reference ribbon width so all three align.
#let _section-banner(img) = block(width: 100%, align(center, _media(img, width: 152pt)))

// The positive / negative tag marker: a hand-drawn double chevron in a rounded
// colour square (gold up = positive, orange down = negative), EXTRACTED from the
// reference (scripts/extract-icons.py, page 17) -- not the flat "»" glyph. Returned
// as the bare 12pt image; `tagline` overlays it with a block-level `place` (out of
// flow, so it never grows the line -- like InDesign's fixed 13pt leading) and an
// h(12pt) first-line indent reserves its space.
#let _chevron-badge(up: true) = context {
  let direction = if up { "up" } else { "down" }
  let source = litm-assets.get().icons.action_chevron.at(direction)
  _media(_required-asset(source, direction + " action chevron"), width: 12pt)
}

#let _action-banner(kind) = context {
  let source = litm-assets.get().banners.action.at(kind)
  _section-banner(_required-asset(source, kind + " action banner"))
}

// A small taupe label pill with inverse-rounded corners (e.g. [EFFECT]). The
// InDesign shading follows the text LINE, so the pill is ~12.5pt tall for 7pt
// caps -- notched-box measures the tight cap bbox, so the y inset carries the
// rest of the height (a 2pt inset gave a too-short 8.75pt pill).
#let _pill-label(label, size: 7pt) = notched-box(
  fill: rgb("#cfbfb4"), radius: 2.835pt, inset: (x: 6pt, y: 3.9pt),
  font-display(weight: w-extrabold, size: size, fill: dark-brown, tracking: 0.14em)[#upper(label)],
)

// --- Action grimoire entry (title + boxed examples + description) -----------
#let action-grimoire-entry(title: [Action Grimoire Entry], examples: (), body) = {
  block(below: 0.4em, font-display(weight: w-extrabold, size: 18pt, fill: dark-red)[#title])
  if examples.len() > 0 {
    block(above: 5.669pt, below: 8.504pt, notched-box(
      width: 100%, fill: rgb("#c7bcab"), radius: 5.669pt, inset: (x: 12pt, y: 10pt),
      {
        set par(leading: 0.5em, justify: false)
        font-note(size: 12pt, fill: dark-brown)[#examples.map(e => box[#e]).join([ • ])]
      },
    ))
  }
  block({
    // InDesign ACTIONS:Text Action = 11pt / 13pt leading. The global 0.49em
    // leading is sized for the 11.5pt body (=13pt advance) but gives only ~12.4pt
    // at 11pt, so set it explicitly here for the reference's 13pt advance.
    set par(leading: 0.545em)
    text(size: 11pt, fill: ink)[#body]
  })
}

// --- Rote (title + flavour + practitioners + description) -------------------
// Each paragraph carries a fixed space below (with no space above) so the gaps
// stay even; this mirrors the ~2 mm paragraph spacing of the InDesign source.
#let rote(title: [Rote title], flavour: none, practitioners: none, description: none) = {
  block(below: 0.5em, highlight(
    fill: tag-yellow, extent: 1.5pt, top-edge: tag-band-top, bottom-edge: tag-band-bottom, radius: 0pt,
  )[#font-display(style: "italic", weight: w-medium, size: 18pt, fill: ink)[#title]])
  set par(justify: false)
  if flavour != none { block(above: 0pt, below: 0.62em, text(size: 11pt, style: "italic")[#flavour]) }
  if practitioners != none {
    block(above: 0pt, below: 0.62em, text(size: 11pt)[#text(weight: w-bold)[Practitioners:] #practitioners])
  }
  if description != none {
    block(above: 0pt, text(size: 11pt)[#text(weight: w-bold)[Description:] #description])
  }
}

// --- Power section (positive + negative tag / status paragraphs) ------------
// The tags flow as a justified paragraph with the chevron badge hanging on the
// first line, matching the reference (not one item per line).
#let power(positive: (), negative: ()) = block(spacing: 0.7em, {
  block(width: 100%, below: 0.55em, _action-banner("power"))
  // 13pt baseline advance (InDesign) for the 11pt tag paragraph; the `•` separator
  // pulls a slightly taller metric, so 0.52em lands on 13pt (0.55em was ~13.4).
  set par(justify: false, leading: 0.52em)
  let tagline(badge, items) = block(above: 0pt, below: 0.5em, {
    // Overlay the badge out of flow (never grows the line) and reserve its space
    // on line 1: 12pt badge + 2.4pt gap (InDesign leaves ~3.4pt badge-to-text ink);
    // wrapped lines return to the margin like the ref.
    place(top + left, dy: -1.5pt, badge)
    h(14.4pt)
    text(size: 11pt)[#items.join([ • ])]
  })
  if positive.len() > 0 { tagline(_chevron-badge(up: true), positive) }
  if negative.len() > 0 { tagline(_chevron-badge(up: false), negative) }
})

// --- Success section (effects + extra feats) --------------------------------
#let success(effects: (), extra-feats: ()) = block(spacing: 0.7em, {
  block(width: 100%, below: 0.5em, _action-banner("success"))
  for (label, desc) in effects {
    block(above: 0pt, below: 0.55em, grid(
      columns: (auto, 1fr), column-gutter: 7pt, align: (left + horizon, left + horizon),
      _pill-label(label), text(size: 11pt)[#desc],
    ))
  }
  if extra-feats.len() > 0 {
    block(above: 0.55em, below: 0.4em, _pill-label("Extra Feats", size: 7.5pt))
    set par(justify: false, leading: 0.55em)
    for f in extra-feats {
      block(above: 0pt, below: 0.3em, grid(
        columns: (auto, 1fr), column-gutter: 5pt, align: (left + top, left + top),
        text(size: 10pt, fill: dark-brown)[•], text(size: 11pt)[#f],
      ))
    }
  }
})

// --- Consequences section ---------------------------------------------------
#let consequence(..items) = block(spacing: 0.7em, {
  block(width: 100%, below: 0.5em, _action-banner("consequence"))
  set par(justify: false, leading: 0.55em)
  for it in items.pos() {
    block(above: 0pt, below: 0.3em, grid(
      columns: (auto, 1fr), column-gutter: 5pt, align: (left + top, left + top),
      text(fill: consequences, weight: w-bold, size: 12pt)[»], text(size: 11pt)[#it],
    ))
  }
})

// --- Recipe & crafting entries (page 18: cooking recipes / crafting designs) -
// Shared layout: a brown name, a comma-separated ingredient list, a Kalam
// description in a light notched panel, then a sparkle icon and the granted
// tags, closed by a hairline rule. `recipe` grants green statuses; `crafting`
// grants a bold main power tag, plain power tags, and an orange weakness tag
// (prefixed with a down double-chevron).

// The sparkle badge marking granted effects/tags (recipes, rotes, success
// effects). `success.png` IS the whole icon (orange star on a tan-bordered
// diamond) -- use it directly; never draw another frame around it (double
// border). The reference draws it at 13pt (star 8.9pt in a 13pt tan-bordered
// diamond), consistent across pages 18/21 -- 10pt was too small, 14pt too big.
#let sparkle-badge() = icon("success", size: 13pt, baseline: 22%)

#let _craft-entry(name, ingredients, description, tags-line) = block(below: space-lg, {
  entry-title(name, size: 17pt, fill: dark-brown) // TITLE 3, recoloured Dark Brown at 17pt
  if ingredients != none {
    block(below: space-md, text(size: 11.5pt)[#ingredients])
  }
  block(below: space-md, notched-box(
    width: 100%, fill: rgb("#d6cec2"), radius: 5.669pt, inset: (x: 10pt, y: 8pt),
    {
      set par(leading: 0.5em, justify: false)
      font-note(size: 12pt, fill: dark-brown)[#description]
    },
  ))
  block(below: space-lg, { sparkle-badge(); h(2.4pt); tags-line })
  line(length: 45%, stroke: 0.7pt + rgb("#b8ab96"))
})

// A cooking recipe: name, ingredients, description, and the statuses it grants.
#let recipe(name: [Recipe name], ingredients: none, statuses: (), body) = _craft-entry(
  name, ingredients, body,
  statuses.map(s => status(fill: tag-green)[#s]).join([ , ]), // source separates with " , "
)

// A crafting design: name, ingredients, description, a bold main power tag,
// further power tags, and a weakness tag with the down chevron.
#let crafting(
  name: [Crafting name], ingredients: none,
  main-tag: none, tags: (), weakness: none, body,
) = _craft-entry(name, ingredients, body, {
  let parts = ()
  if main-tag != none { parts.push(tag(fill: tag-yellow)[#text(weight: w-bold)[#main-tag]]) }
  for t in tags { parts.push(tag(fill: tag-yellow)[#t]) }
  if weakness != none { parts.push(weakness-tag(weakness)) }
  parts.join([, ]) // crafting tags use ", " (recipe statuses use " , ")
})

// --- Way of Magic intro (eyebrow + blackletter title + divider + kicker + lede)
// The magic-theme opener as one block. The italic eyebrow is indented ~9pt so it
// sits over the title's first letter (past the bracket), the blackletter title
// runs on one line, and the flourish divider tucks up under the title baseline.
#let magic-intro(
  eyebrow: none,
  title: [Way of Magic Title],
  kicker-text: none,
  title-size: 45pt,
  body,
) = context {
  if eyebrow != none {
    block(below: 6.8pt, pad(left: 9pt, font-display(style: "italic", size: 14pt, fill: gold-brown)[#eyebrow]))
  }
  block(above: 0pt, below: -6pt, font-blackletter(weight: w-bold, size: title-size, fill: deep-brown, top-edge: "bounds", tracking: -0.03em)[#title])
  // The flourish divider is WIDER than the text column: the source runs it from
  // ~12pt left of the column to ~34pt past the right edge (ending near the page
  // border), so it is placed at its full ~379pt width and nudged left. Its PNG
  // has transparent padding below the stroke, so a small negative `below` tucks
  // the following kicker up close to the stroke as in the source. The negative
  // `above` pulls it (and the rest of the page) back up under the lowered title
  // so the kicker/lede/headers stay on the source's baselines.
  let divider = litm-assets.get().rules.magic_divider
  block(above: -2.8pt, below: -3pt, move(dx: -11.7pt, _media(
    _required-asset(divider, "magic divider"),
    width: 379pt,
  )))
  if kicker-text != none { kicker(kicker-text, indent: 8pt) }
  lede(body)
}

// --- Magic entry (an H3-style header + a bold ingredient line + description) -
// The header reuses the H3 look but is not a document heading, so magic entries
// stay out of the outline. The selected provider supplies the full trailing
// brush; portable mode uses `heading-rule`'s procedural taper. Each following
// piece is a block with `above: 0pt`, so the gap is set by the previous piece's
// `below`.
#let magic-entry(header: [Magic Header], ingredient: none, body) = {
  block(above: space-md, below: 11.5pt, layout(size => context {
    let rule-art = litm-assets.get().rules.heading_h3
    let title = font-display(weight: w-extrabold, size: 18pt, fill: dark-red)[#header]
    let rl = calc.min(113pt, size.width - measure(title).width - 3pt)
    title
    if rl > 12pt {
      h(3pt)
      box(baseline: -2.5pt, heading-rule(rl, rule-image: rule-art, height: 3.5pt))
    }
  }))
  if ingredient != none {
    block(above: 0pt, below: 11.5pt, text(size: 11.5pt, weight: w-bold)[( #ingredient )])
  }
  block(above: 0pt, below: space-md, {
    set text(size: 11.5pt)
    body // paragraphs use the doc default spacing (BASIC TXT = 2.835 before+after -> 18.67pt advance)
  })
}

// --- Challenge (an obstacle / NPC stat block, bestiary layout) --------------
// Data-driven, full-column layout matching the reference "Challenge" sheet: an
// art banner, a centred title + role, then a two-column body. Callers pass the
// data for each section; the layout, icons and styling are fixed.
//
//   #challenge(
//     name: [Grave Hound], role: [A relentless hunter],
//     art: image("hound.png"),
//     description: [It never tires, never stops.],
//     limits: (1, 2), countdown: [Dawn breaks],
//     tags: ([fast], [savage]), statuses: ([wounded-2],),
//     aspects: (("adventure", [Pack leader]), ("greatness", [Undying])),
//     features: (([Keen nose], [Tracks any scent for miles.]),),
//     secrets: (([True name], [Speak it to bind the hound.]),),
//     threats: (
//       ([It lunges for the throat.], ([You are bitten.], [You fall.])),
//     ),
//   )
#let challenge(
  name: [Challenge Name],
  role: none,
  difficulty: 0,
  add-on: false,
  art: none,
  description: none,
  limits: (),
  countdown: none,
  tags: (),
  statuses: (),
  aspects: (),
  features: (),
  secrets: (),
  threats: (),
) = context {
  let head-brown = rgb("#866c5b")
  let assets = litm-assets.get()

  // Section header: a centred label hugged by the extracted organic flourishes
  // (the short one is mirrored for the right side), or (wide) a left label with
  // the wide trailing flourish -- both lifted from the reference, not drawn.
  let sec(label, wide: false, above: 14pt, below: 8pt) = block(width: 100%, above: above, below: below, {
    let lbl = font-display(weight: w-black, size: 6.5pt, fill: head-brown, tracking: 0.16em)[#upper(label)]
    if wide {
      grid(
        columns: (auto, auto), column-gutter: 7pt, align: horizon,
        lbl, _media(
          _required-asset(assets.rules.challenge_section_wide, "wide challenge section rule"),
          width: 114pt,
        ),
      )
    } else {
      let rule = _media(
        _required-asset(assets.rules.challenge_section, "challenge section rule"),
        width: 100%,
      )
      align(center, grid(
        columns: (1fr, auto, 1fr), column-gutter: 8pt, align: horizon,
        rule, lbl, scale(x: -100%, reflow: false, rule),
      ))
    }
  })

  // Consequence bullet: the bundled skull-in-diamond icon. The diamond IS part
  // of the icon (icon("consequence")), so do NOT draw another one around it. The
  // source draws it ~14pt centred ON the text line, tight to the text.
  let cons-bullet = icon("consequence", size: 14pt, baseline: 0pt)

  // ACTION block: beige pill + Kalam threat, then skull-diamond consequences.
  let action-block(threat, cons) = block(width: 100%, above: 0pt, below: 2.5pt, {
    block(below: 6.8pt, grid(
      columns: (auto, 1fr), column-gutter: 6pt, align: (left + horizon, left + horizon),
      notched-box(fill: rgb("#cfbfb4"), radius: 2.835pt, inset: (x: 5pt, y: 3.8pt),
        font-display(weight: w-extrabold, size: 7pt, fill: ink, tracking: 0.22em)[ACTION]),
      font-note(size: 12pt)[#threat],
    ))
    for c in cons {
      block(above: 0pt, below: 2.3pt, grid(
        columns: (auto, 1fr), column-gutter: 2pt, align: (left + horizon, left + horizon),
        cons-bullet, text(size: 11pt)[#c],
      ))
    }
  })

  // ---- ART (optional): none = no art section (the title starts at the top);
  // auto = a framed "[Creature illustration]" placeholder; else = the framed art.
  if art != none {
    block(width: 100%, above: 0pt, below: 8pt, box(width: 100%, height: 312pt, clip: true, {
      if art == auto {
        place(horizon + center, font-note(size: 15pt, fill: dark-brown.lighten(35%))[\[Creature illustration\]])
      } else {
        place(horizon + center, box(
          width: 100%,
          height: 100%,
          clip: true,
          align(horizon + center, _media(art, width: 100%, height: 100%, fit: "cover")),
        ))
      }
      place(top + left, dy: 8pt, _media(
        _required-asset(assets.frames.challenge, "challenge art frame"),
        width: 100%,
      ))
    }))
  }

  // ---- TITLE + ROLE -------------------------------------------------------
  // Gaps derived from the IDML styles (Styles.xml), not eyeballed, via the
  // project formula gap = leading_next + SpaceAfter_prev + SpaceBefore_next -
  // cap_height_next (docs/InDesignConversionToTypst.md). Texturina cap = 0.70em.
  //   name->role  = 13(Type lead) + 2.835(TITLE SpaceAfter) + 0 - 7.0(cap@10) = 8.835
  //   role->cols  = 10(Cat-Sep lead) + 2.835(Type SpaceAfter) + 5.669(Cat-Sep
  //                 SpaceBefore) - 4.55(cap@6.5) = 13.95  (role sits above the
  //                 section-header column start)
  block(width: 100%, above: 0pt, below: 8.835pt, context {
    let name-text = font-display(weight: w-black, size: 17pt, fill: rgb("#4f311d"), tracking: 0.05em)[#upper(name)]
    // Difficulty: one cross-bottony mark per step (add-on challenges prefix "+");
    // baseline 0pt so the crosses sit ON the name baseline (as in the source).
    let crosses = if difficulty > 0 {
      if add-on {
        font-display(weight: w-black, size: 16pt, fill: rgb("#4f311d"))[+]
        h(4pt)
      }
      let mark = _required-asset(assets.icons.challenge_cross, "challenge difficulty mark")
      range(difficulty).map(_ => box(baseline: 0pt, _media(mark, height: 13pt))).join(h(2pt))
    } else { none }
    // The reference centres the NAME on the page and hangs the crosses to its
    // right, so pad the line left by the crosses' width to keep the name centred.
    if crosses == none {
      align(center, name-text)
    } else {
      align(center, pad(left: measure(crosses).width + 6pt, { name-text; h(6pt); crosses }))
    }
  })
  if role != none {
    block(width: 100%, above: 0pt, below: 13.95pt, align(center, font-display(style: "italic", size: 10pt, fill: mustard, tracking: 0.06em)[#role]))
  }
  // Full-width centred description when there is no art (the art variant instead
  // puts the description as the first item in the left column, below).
  if art == none and description != none {
    block(width: 100%, above: 0pt, below: 12pt, align(center, block(width: 76%, {
      set par(justify: false)
      set align(center)
      font-body(size: 11pt)[#description]
    })))
  }

  // ---- TWO COLUMNS --------------------------------------------------------
  grid(
    columns: (150pt, 1fr), column-gutter: 20pt,
    {
      // LEFT column -- everything centred; gaps match the reference advances
      set par(justify: false, leading: 0.6em)
      set align(center)
      if art != none and description != none {
        block(above: 0pt, below: 5.669pt, font-body(size: 10pt)[#description])
      }
      if limits.len() > 0 or countdown != none {
        sec("Limits", above: 17pt, below: 11.5pt)
        for n in limits {
          block(above: 0pt, below: 7pt, font-display(weight: w-bold, size: 10pt)[#limit-tag([LIMIT], tier: n, italic: false)])
        }
        if countdown != none {
          block(above: 0pt, below: 6pt, font-body(size: 11pt)[#icon("countdown-limit", size: 11pt, baseline: 15%, dy: -2.9pt) #countdown])
        }
      }
      if tags.len() > 0 or statuses.len() > 0 or aspects.len() > 0 {
        sec("Tags & Statuses", below: 8pt)
        for t in tags { block(above: 0pt, below: 6pt, tag[#t]) }
        for s in statuses { block(above: 0pt, below: 11.5pt, status[#s]) }
        for a in aspects {
          block(above: 0pt, below: 5.7pt, font-body(size: 11pt)[#icon(a.at(0), size: 13pt) #a.at(1)])
        }
      }
      if features.len() > 0 {
        sec("Special Features", below: 8.5pt)
        for f in features {
          block(above: 0pt, below: 5.6pt, font-body(weight: w-semibold, size: 10pt)[#f.at(0)])
          block(above: 0pt, below: 8pt, font-body(size: 10pt)[#f.at(1)])
        }
      }
      if secrets.len() > 0 {
        sec("Secrets", above: 17pt, below: 8.5pt)
        for s in secrets {
          block(above: 0pt, below: 5.6pt, font-body(size: 10pt)[#icon("secret-torch", size: 12pt, baseline: 10%) #text(weight: w-bold)[#s.at(0):]])
          block(above: 0pt, below: 9pt, font-body(size: 10pt)[#s.at(1)])
        }
      }
    },
    {
      // RIGHT column with a white divider on its left, sized to its content
      set par(justify: false, leading: 0.6em)
      layout(size => {
        let content = {
          sec("Threats & Consequences", wide: true, below: 11.5pt)
          for (i, t) in threats.enumerate() {
            action-block(t.at(0), t.at(1))
            if i < threats.len() - 1 {
              block(above: 2pt, below: 2.3pt, _media(
                _required-asset(assets.rules.challenge_action, "challenge action rule"),
                width: 175pt,
              ))
            }
          }
        }
        context {
          let h = measure(box(width: size.width, content)).height
          place(top + left, dx: -11pt, _media(
            _required-asset(assets.rules.challenge_column, "challenge column divider"),
            width: 6pt,
            height: h,
          ))
          content
        }
      })
    },
  )
}

// --- Journey (page 25: a full-bleed scene banner + a stat section) ----------
// The top ~2/3 of the page is a full-bleed landscape illustration darkening into
// the page's DARK parchment, with an italic eyebrow, a blackletter title, and a
// cream description overlaid at its lower-left. Below, a light "folded parchment"
// note sits on the dark page carrying a "Tags:" line and a "General Consequences"
// list (each bullet is the `consequence` icon). Journey pages use a darker
// inverted-brown parchment than the rest of the book; pass it via `paper-image`
// (the example uses `/assets/journey-paper.jpg`). `art` is your own landscape.
#let journey(
  eyebrow: [Journey \[Occasion/Landscape/Undertaking\]],
  title: [\[Journey Title\]],
  description: [\[Journey Description\] #lorem(30)],
  art: none,
  focus: center + horizon,
  title-size: 45pt,
  tags: ([\[Tag \#1\]], [\[Tag \#2\]], [\[Tag \#3\]], [\[Tag \#4\]], [\[Tag \#5\]]),
  consequences: ([\[Consequence \#1\]], [\[Consequence \#2\]], [\[Consequence \#3\]]),
  paper-image: auto,
) = context {
  let assets = litm-assets.get()
  let flow-top = 636pt // the stat section (tags + consequences) begins here
  let banner-h = 535pt // the scene banner covers the top of the page
  let paper-source = if paper-image == auto { assets.papers.journey } else { paper-image }
  let paper = if paper-source != none {
    _media(paper-source, width: 100%, height: 100%, fit: "cover")
  }
  page(
    margin: (top: flow-top, bottom: 2.4cm, x: 1.8cm),
    fill: rgb("#2b2620"), // dark fallback behind the inverted-brown parchment
    background: if paper != none { place(top + left, paper) },
    footer: book-footer(), // sits on the light note (dark-on-light), so readable
    {
      // Full-bleed scene banner, pulled out of the margins to the page edges. Pass raw art
      // through `transition-art(..., preset: art-transitions.journey)` so its bottom dissolves
      // into the dark page through the source's smooth gradient-feather mask.
      place(top + left, dx: -1.8cm, dy: -flow-top, box(width: 612pt, height: banner-h, clip: true, {
        if art != none {
          if type(art) == content {
            place(top + left, art)
          } else {
            // Cover-crop the landscape to fill the banner (like `chapter`).
            layout(size => {
              let nat = measure(image(art))
              let s = calc.max(size.width / nat.width, size.height / nat.height)
              align(focus, image(art, width: nat.width * s, height: nat.height * s))
            })
          }
        } else {
          rect(width: 100%, height: 100%, fill: panel-shadow)
          place(center + horizon, font-display(size: 11pt, fill: panel-light)[
            #upper[Full-width journey art]
          ])
        }
      }))
      // Light "folded parchment" note the stat section sits on (its torn top
      // edge is the transition from the dark page). Drawn before the title so the
      // cream text stays on top. width+height+fit:"stretch" pins the size (the
      // PNG's aspect maps 1:1, so nothing distorts) -- a bare `width:` mis-sizes
      // it from the PNG's embedded DPI.
      place(top + left, dx: -1.8cm - 26pt, dy: 608pt - flow-top, _media(
        _required-asset(assets.frames.journey_notes, "Journey notes frame"),
        width: 552pt,
        height: 210pt,
        fit: "stretch",
      ))
      // Cream title block (eyebrow + blackletter title + description).
      place(top + left, dy: 478pt - flow-top, box(width: 446pt, {
        // Eyebrow = InDesign TITLE 3 (entry-title) with italic + Beige-3 overrides.
        entry-title(eyebrow, weight: w-regular, style: "italic", fill: panel-light, below: 16pt)
        // Title = InDesign "Title Themebook" (shared with the themebook header), cream over the art.
        block(below: 16pt, themebook-title(title, fill: paper-warm, size: title-size, top-edge: "bounds"))
        // Description = InDesign HIGHLIGHT paragraph = lede(), recoloured cream.
        set par(leading: 0.5em)
        lede(fill: paper-warm)[#description]
      }))
      // Stat section: Tags line + General Consequences (flows from flow-top).
      block(below: 16pt, text(size: 11.5pt)[
        #text(weight: w-bold)[Tags:] #h(2pt) #tags.map(t => tag[#t]).join([, ])
      ])
      block(below: 4pt, font-display(weight: w-medium, size: 12pt, fill: dark-red-soft, tracking: 0.02em)[
        #upper[General Consequences]
      ])
      for c in consequences {
        block(above: 0pt, below: 3pt, grid(
          columns: (auto, 1fr), column-gutter: 2pt, align: (left + horizon, left + horizon),
          icon("consequence", size: 13pt, baseline: 0pt), text(size: 11.5pt)[#c],
        ))
      }
    },
  )
}

// --- Action / Move ----------------------------------------------------------
// A named move with a dark-red title on a soft beige tab.
#let action(name: "[Action]", body) = block(
  breakable: false,
  width: 100%,
  spacing: 0.8em,
  {
    block(below: 0.4em, box(
      fill: mustard.lighten(70%),
      inset: (x: 8pt, y: 3pt),
      radius: (top-left: 0pt, top-right: 8pt, bottom-right: 0pt, bottom-left: 0pt),
      font-title(size: 17pt, fill: dark-red)[#name],
    ))
    body
  },
)

// A boxed "sample" callout (the handwritten examples under an action).
#let sample(body) = block(
  width: 100%,
  fill: mustard.lighten(72%),
  radius: 6pt,
  inset: (x: 10pt, y: 8pt),
  spacing: 0.8em,
  font-note(size: 12pt, fill: dark-brown)[#body],
)

// --- Vignette ---------------------------------------------------------------
// title = "Vignette Title" style (13pt Mustard, tracked caps); description =
// "Vignette Descrip" style (12pt Texturina Bold, centred). Kept as a shared
// element so the vignette cards on page 26 reuse the exact same name/description.
#let vignette(title: "[Vignette Name]", description: none, desc-inset: 17pt, body) = block(
  breakable: false,
  width: 100%,
  spacing: 0.8em,
  {
    set align(center)
    block(below: 9pt, font-display(
      weight: w-black,
      size: 13pt,
      fill: gold-brown,
      tracking: 0.1em,
    )[#upper(title)])
    if description != none {
      block(below: 8pt, pad(x: desc-inset, font-display(
        weight: w-bold,
        size: 12pt,
        fill: ink,
      )[#description]))
    }
    align(left, body)
  },
)

// --- Vignette card + page (page 26: a 2x3 grid of torn-paper vignette cards) -
// Each card is the extracted torn-paper texture (`vignette-card.png`) wrapping a
// `vignette()` (name + threat/description) and its skull-bulleted consequences
// (the "Skull Bullets Journey" style: 11.5pt Labrada with a hanging skull icon).
#let vignette-card(
  name: [\[Vignette Name\]],
  threat: [\[Vignette Threat / Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.],
  consequences: (
    [\[Consequence \#1\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.],
    [\[Consequence \#2\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.],
    [\[Consequence \#3\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.],
  ),
  height: 207pt,
) = context {
  let frame = _required-asset(litm-assets.get().frames.vignette_card, "vignette card frame")
  box(width: 100%, height: height, {
  // Torn-paper card texture (edges are baked into the PNG). width+height:100%
  // pins it to the card box so the embedded DPI can't mis-size it.
  place(top + left, _media(frame, width: 100%, height: 100%))
  // Content sits on the parchment with a definite width (so the title/description
  // centre correctly and the consequence grid's 1fr column resolves). 13pt side
  // inset matches the reference (skull bullet sits ~13pt from the card edge).
  place(top + left, dx: 13pt, dy: 16pt, block(width: 100% - 26pt, {
    set par(leading: 0.5em) // tight line spacing to match the InDesign vignette styles
    vignette(title: name, description: threat, {
      set par(justify: false)
      for c in consequences {
        block(above: 0pt, below: 9pt, grid(
          columns: (auto, 1fr),
          column-gutter: 3pt,
          align: (left + top, left + top),
          move(dy: 1.5pt, icon("consequence", size: 12pt, baseline: 0pt)),
          font-body(size: 11.5pt)[#c],
        ))
      }
    })
  }))
  })
}

#let vignette-page(cards, paper-image: auto) = context {
  let source = if paper-image == auto { litm-assets.get().papers.journey } else { paper-image }
  let paper = if source != none {
    _media(source, width: 100%, height: 100%, fit: "cover")
  }
  page(
    margin: (top: 52pt, bottom: 2.4cm, x: 36pt),
    fill: rgb("#2b2620"), // dark fallback behind the inverted-brown parchment
    background: if paper != none { place(top + left, paper) },
    footer: book-footer(fill: white, bar: white), // white footer on the dark page
    grid(
      columns: (1fr, 1fr),
      column-gutter: 4pt,
      row-gutter: 3pt,
      ..cards,
    ),
  )
}

// --- Vignette panel (page 31: a wide torn-paper card, description | consequences)
// One wide vignette card on the extracted `challenge-card.png` parchment (torn
// edges baked in): the name + Texturina-bold description centred on the left, a
// "CONSEQUENCES" list (skull-bulleted) on the right. Reuses `vignette()` for the
// name/description and `icon("consequence")` for the bullets. `bleed` pulls the
// card out past the text margins (the reference card is wider than the body).
#let vignette-panel(
  name: [\[Vignette Name\]],
  description: [\[Vignette Description\] #lorem(40)],
  consequences: (
    [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
    [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
    [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
    [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
  ),
  height: 216pt,
  bleed: 13pt,
) = context {
  let frame = _required-asset(litm-assets.get().frames.vignette_panel, "vignette panel frame")
  box(width: 100%, height: height, {
  place(top + left, dx: -bleed, _media(
    frame,
    width: 100% + 2 * bleed,
    height: height,
  ))
  place(top + left, dx: 17pt, dy: 23pt, block(width: 100% - 40pt, {
    grid(
      columns: (1fr, 1fr), column-gutter: 18pt, align: top,
      // LEFT: vignette name + Texturina-bold description, centred (full-column).
      // leading 0.38em -> a 13pt baseline advance (the InDesign "Vignette Descrip"
      // style); the book default (~0.5em -> 14.5pt) overflows the card.
      {
        set par(justify: false, leading: 0.38em)
        vignette(title: name, description: description, desc-inset: 0pt)[]
      },
      // RIGHT: "CONSEQUENCES" header (centred over the consequence text, past the
      // hanging skull bullets) + the skull-bulleted list.
      {
        block(width: 100%, below: 10pt, pad(left: 16pt, align(center, font-body(weight: w-bold, size: 11.5pt)[CONSEQUENCES])))
        set par(justify: false, leading: 0.5em)
        // InDesign uses one hanging-indent paragraph per consequence. Its skull is an
        // anchored object (`BottomLeftAnchor`, Y offset 2.417pt) on the FIRST line,
        // rather than a cell centred against the full two-line paragraph.
        set list(
          marker: move(dy: -2.417pt, icon("consequence", size: 12pt, baseline: 0pt)),
          indent: 0pt,
          body-indent: 4pt,
          spacing: 9pt,
        )
        for c in consequences {
          list.item(font-body(size: 11pt)[#c])
        }
      },
    )
  }))
  })
}

// --- Trope (a character trope: bold underlined title + description) ---------
#let trope(title: "[Character trope]", body) = block(
  breakable: false,
  width: 100%,
  spacing: 0.7em,
  {
    block(below: 0.3em, font-display(weight: w-bold, size: 17pt, fill: dark-brown)[
      #underline(offset: 4pt, stroke: 1.5pt + dark-brown)[#title]
    ])
    body
  },
)

// --- Trope card (a torn-paper scrap: a character trope + its theme kits) -----
// Small marker / control glyphs used inside the card.
#let _trope-radio = box(baseline: 2pt, circle(
  radius: 3.6pt,
  fill: rgb("#faf6f2"),
  stroke: 0.8pt + gold-brown,
))
#let _trope-choose-icon() = box(baseline: 2pt, box(
  width: 9pt,
  height: 9pt,
  fill: dark-brown,
  radius: 1.5pt,
  align(center + horizon, font-heavy(weight: w-bold, size: 7pt, fill: rgb("#efe8dd"))[?]),
))
// A theme-kit name: a bold word under the yellow tag marker.
#let _kit-name(body) = tag[#text(weight: w-bold)[#body]]
// Join tag words as "a, b, or c", each under a marker.
#let _trope-tag-list(items) = {
  let n = items.len()
  for (i, it) in items.enumerate() {
    tag[#it]
    if i < n - 1 { if i == n - 2 [, or ] else [, ] }
  }
}

// A single trope card. `desc` is the description; `kits` and `choose` are
// arrays of `(name, reference)` pairs; `backpack` is an array of tag words.
// Pass the extracted `texture` (assets/trope-card-paper.jpg) for the torn-paper
// look; without it the card falls back to a plain beige panel.
#let trope-card(
  title: [Character trope],
  desc: [],
  kits: (),
  choose: (),
  backpack: (),
  texture: auto,
  width: 268pt,
  pad-x: 15pt,
  pad-top: 19pt,
  pad-bottom: 14pt,
) = context {
  let texture = if texture == auto { litm-assets.get().frames.trope_card } else { texture }
  let inner = width - 2 * pad-x
  let body = {
    set text(size: 11.5pt, fill: ink)
    set par(leading: 0.5em, spacing: 0.62em, justify: false)
    block(below: 0.62em, font-display(
      weight: w-bold, size: 17pt, fill: dark-brown,
    )[#title])
    block(desc)
    v(1pt)
    grid(
      columns: (auto, 1fr),
      column-gutter: 8pt,
      align: horizon,
      font-body(weight: w-medium, size: 9pt, fill: dark-brown, tracking: 0.07em)[THEME KITS],
      line(length: 100%, stroke: 0.6pt + gold-rule.lighten(15%)),
    )
    v(3pt)
    for (name, ref) in kits {
      block(spacing: 0.5em)[#_kit-name(name) #ref]
    }
    block(above: 0.5em, below: 0.42em)[#_trope-choose-icon() #h(3pt) Choose One:]
    for (name, ref) in choose {
      block(spacing: 0.5em)[#_trope-radio #h(4pt) #_kit-name(name) #ref]
    }
    block(above: 0.55em)[Backpack: #_trope-tag-list(backpack)]
  }
  let h = measure(box(width: inner, body)).height + pad-top + pad-bottom
  box(width: width, height: h, {
    if texture != none {
      place(top + left, _media(texture, width: width, height: h, fit: "stretch"))
    } else {
      place(top + left, rect(
        width: width, height: h, radius: 6pt,
        fill: rgb("#cbc1b4"), stroke: 0.6pt + panel-taupe,
      ))
    }
    place(top + left, dx: pad-x, dy: pad-top, box(width: inner, body))
  })
}

// --- Trope page (full-bleed character art + three trope cards) ---------------
// A 2x2 layout: the character `art` fills one whole side top-to-bottom (bleeding
// to the page edges) beneath the "Tropes / [Category]" title, and the three
// `tropes` cards fill the other slots. `art-side` (`left` or `right`) picks the
// art side. The page keeps the book's parchment background and draws its own
// footer, recoloured white where it crosses the art.
#let trope-page(
  category: [Trope Category],
  eyebrow: [Tropes],
  art: none,
  art-side: left,
  tropes: (),
) = {
  assert(art-side in (left, right),
    message: "trope-page: art-side must be left or right")
  page(margin: 0pt, footer: none, {
  let m = 34pt
  let g = 8pt
  let cw = (612pt - 2 * m - g) / 2
  let colL = m
  let colR = m + cw + g
  let pad-x = 15pt
  let row1 = 40pt
  let on-left = art-side != right
  let img-w = colR - g / 2
  let img-x = if on-left { 0pt } else { 612pt - img-w }
  let scrim = rgb("#20140e")

  // Character art: fitted to the page height at its natural width, anchored to
  // its side and bleeding off the edges. It is layered *under* the cards and
  // text (the parchment page shows behind it, the text sits on top) and is
  // never clipped to a column, so none of the figure is cut off.
  if art != none {
    if type(art) == content {
      place(if on-left { top + left } else { top + right }, art)
    } else {
      place(if on-left { top + left } else { top + right }, image(art, height: 792pt))
    }
  } else {
    place(top + left, dx: img-x, dy: 0pt, box(
      width: img-w, height: 792pt,
      fill: panel-taupe.lighten(15%),
      align(center + horizon, font-display(size: 10pt, fill: paper)[#upper[Character art]]),
    ))
  }

  // Soft vignette along the foot so the page number stays legible over the art.
  place(bottom + left, dx: img-x, dy: 0pt, rect(
    width: img-w, height: 96pt,
    fill: gradient.linear(scrim.transparentize(100%), scrim.transparentize(52%), angle: 90deg),
  ))

  // Title over the art, left-aligned with the card below it. A soft drop shadow
  // keeps the cream lettering readable wherever it crosses the art. The three
  // parts are placed at explicit heights so the eyebrow sits clear above the
  // category and the rule tucks in just above the card.
  let shadow = rgb("#000000").transparentize(30%)
  let ghost(s, size: 13pt, weight: 400, style: "normal", fill: white) = box(
    place(dx: 0.9pt, dy: 0.9pt, font-display(size: size, weight: weight, style: style, fill: shadow)[#s])
      + font-display(size: size, weight: weight, style: style, fill: fill)[#s],
  )
  let title-x = (if on-left { colL } else { colR }) + pad-x
  place(top + left, dx: title-x, dy: 328pt, ghost(eyebrow, size: 13pt, style: "italic"))
  place(top + left, dx: title-x, dy: 355pt, ghost(upper(category), size: 23pt, weight: w-bold, fill: paper-warm))
  place(top + left, dx: title-x, dy: 380pt, heading-rule(150pt, fill: paper-warm))

  // Cards: the two in the column opposite the art flow one under the other with
  // spacing (not grid-locked); the third sits in the art column below the title.
  let opp-x = if on-left { colR } else { colL }
  let art-x = if on-left { colL } else { colR }
  if tropes.len() >= 1 {
    place(top + left, dx: opp-x, dy: row1, stack(
      dir: ttb, spacing: 16pt, ..tropes.slice(0, calc.min(2, tropes.len())),
    ))
  }
  if tropes.len() >= 3 {
    place(top + left, dx: art-x, dy: 390pt, tropes.at(2))
  }

  // Footer at the book's left margin -- white over the art side, dark otherwise.
    place(bottom + left, dx: 1.8cm, dy: -30pt, book-footer(fill: if on-left { white } else { deep-brown }))
  })
}

// --- Oracle / data table (taupe header bar + zebra rows, like p.39) ---------
#let litm-table(columns: 2, aligns: auto, header: (), rows: ()) = context {
  set text(font: font-family("body"), size: 9.5pt, fill: ink)
  table(
    columns: columns,
    align: if aligns == auto { left + top } else { aligns },
    stroke: none,
    inset: (x: 8pt, y: 7pt),
    fill: (_, row) => {
      if row == 0 { panel-taupe } else if calc.even(row) { rgb("#e7e2dc") } else {
        none
      }
    },
    table.header(..header.map(h => font-display(
      weight: w-extrabold,
      size: 9pt,
      fill: deep-brown,
    )[#upper(h)])),
    ..rows.map(r => r.map(c => [#c])).flatten(),
  )
}

// --- Title page (Cauldron of Mist front matter) -----------------------------
// A dashed placeholder shown where a logo image should go.
#let _logo-slot(label, width) = box(
  width: width,
  height: 1.7cm,
  stroke: (paint: gold-brown.lighten(35%), thickness: 0.6pt, dash: "dashed"),
  radius: 4pt,
  inset: 6pt,
  align(center + horizon, font-display(size: 8pt, fill: gold-brown)[
    #upper(label)
  ]),
)

// The standard Cauldron of Mist title page: the Cauldron of Mist banner, the
// "Legend in the Mist" wordmark, then the product title and subtitle.
// Supply `cauldron-logo` and `litm-logo` as image paths (the brand assets); a
// labelled slot is shown where one is missing. `background` overrides the page
// background for this page only (otherwise it inherits the book's parchment).
#let title-page(
  title: "[Sample Title]",
  subtitle: none,
  cauldron-logo: auto,
  litm-logo: auto,
  cauldron-width: 37%,
  litm-width: 59%,
  background: none,
) = context {
  let branding = litm-assets.get().branding
  let cauldron-logo = if cauldron-logo == auto { branding.cauldron } else { cauldron-logo }
  let litm-logo = if litm-logo == auto { branding.litm } else { litm-logo }
  let body = {
    set align(center)
    v(2.6cm)
    if cauldron-logo != none { _media(cauldron-logo, width: cauldron-width) } else {
      _logo-slot("Cauldron of Mist logo", cauldron-width)
    }
    v(0.6cm)
    if litm-logo != none { _media(litm-logo, width: litm-width) } else {
      _logo-slot("Legend in the Mist wordmark", litm-width)
    }
    v(3.2cm)
    font-title(size: 35pt, fill: gold-brown, tracking: 0.02em)[
      #upper(title)
    ]
    if subtitle != none {
      linebreak()
      v(2pt)
      font-title(size: 17.5pt, fill: gold-brown, tracking: 0.06em)[
        #upper(subtitle)
      ]
    }
  }
  if background != none {
    let page-background = if type(background) == content { background } else {
      place(top + left, _media(background, width: 100%, height: 100%, fit: "cover"))
    }
    page(footer: none, background: page-background, body)
  } else {
    page(footer: none, body)
  }
}

// --- Cover page (the product cover) -----------------------------------------
// Full-bleed background, a central art image inside a frame, the two white
// logos, and the light title / subtitle. All images are supplied as paths;
// `central-art` is yours (a slot is shown until you add it), while
// `background`, `frame`, and the logos are the reusable cover design.
#let cover-page(
  title: "[Sample Title]",
  subtitle: none,
  background: auto,
  central-art: none,
  frame: auto,
  cauldron-logo: auto,
  litm-logo: auto,
  title-fill: panel-light,
) = context {
  let assets = litm-assets.get()
  let background = if background == auto { assets.backgrounds.cover } else { background }
  let frame = if frame == auto { assets.frames.cover } else { frame }
  let cauldron-logo = if cauldron-logo == auto { assets.branding.cauldron_light } else { cauldron-logo }
  let litm-logo = if litm-logo == auto { assets.branding.litm_light } else { litm-logo }
  page(margin: 0pt, footer: none, fill: deep-brown, {
  if background != none {
    place(top + left, _media(background, width: 100%, height: 100%, fit: "cover"))
  }
  // Central art (region ~24,148 – 590,705 on the Letter page).
  if central-art != none {
    place(top + center, dy: 148pt, _media(central-art, width: 566pt))
  } else {
    place(top + center, dy: 272pt, box(
      width: 66%,
      height: 11cm,
      stroke: (paint: panel-light, thickness: 0.8pt, dash: "dashed"),
      radius: 6pt,
      align(center + horizon, font-display(size: 9pt, fill: panel-light)[
        #upper[Your cover art]
      ]),
    ))
  }
  // Ornate frame over the art edges: the reusable vine border + book element (the
  // "1 Cover Template.psd" Frame layer, extracted onto its full canvas). Width matches
  // the reference; the height is trimmed a touch (697 vs the natural ~737pt) and the
  // whole thing nudged down so the frame clears the wordmark above and the title below,
  // as in the reference. Its transparent centre reveals the central art / placeholder.
  if frame != none {
    place(top + center, dy: 75pt, _media(frame, width: 565.6pt, height: 697pt, fit: "stretch"))
  }
  // White logos near the top. Widths measured off the reference (cream-pixel row
  // profile): the Cauldron banner is ~182pt (narrower than the wordmark, not equal),
  // the LitM wordmark's widest line ~242pt.
  if cauldron-logo != none {
    place(top + center, dy: 24pt, _media(cauldron-logo, width: 30.5%))
  }
  if litm-logo != none {
    place(top + center, dy: 96pt, _media(litm-logo, width: 41.3%))
  }
  // Title + subtitle near the bottom. InDesign "Basics:BASIC TXT - Tmp" recoloured
  // Beige: IM Fell English, 35pt title / 17.5pt subtitle, ALL CAPS, Tracking 50 (0.05em).
  place(top + center, dy: 700pt, align(center, {
    font-title(size: 35pt, fill: title-fill, tracking: 0.05em)[#upper(title)]
    if subtitle != none {
      linebreak()
      v(2pt)
      font-title(size: 17.5pt, fill: title-fill, tracking: 0.05em)[
        #upper(subtitle)
      ]
    }
  }))
  })
}

// --- Chapter opener (full-page art with a blackletter title) ----------------
// A full-bleed illustration with the chapter title in blackletter at the
// bottom-left, like the official chapter pages. `background` is your own
// full-page art (a slot is shown until you add it); a soft scrim along the
// bottom keeps the title readable over a light image.
#let chapter(
  title: "[Chapter Title]",
  background: none,
  focus: center + horizon,
  title-fill: rgb("#e9e4e0"),
  title-size: 70pt,
) = page(margin: 0pt, footer: none, fill: deep-brown, {
  if background != none {
    // Cover the page with the image, cropping toward `focus` (e.g. left +
    // horizon keeps a subject that sits on the left of a wide image).
    place(top + left, layout(size => {
      let media = _media(background)
      let nat = measure(media)
      let s = calc.max(size.width / nat.width, size.height / nat.height)
      box(width: size.width, height: size.height, clip: true, align(
        focus,
        if type(background) == content { scale(x: s * 100%, y: s * 100%, background) } else {
          image(background, width: nat.width * s, height: nat.height * s)
        },
      ))
    }))
  } else {
    place(center, font-display(size: 11pt, fill: panel-light)[
      #upper[Full-page chapter art]
    ])
  }
  // Soft scrim so a light image keeps the cream title legible.
  place(bottom + left, rect(
    width: 100%,
    height: 36%,
    fill: gradient.linear(
      luma(0).transparentize(100%),
      luma(0).transparentize(50%),
      angle: 90deg,
    ),
  ))
  // Chapter title, bottom-left in blackletter.
  place(bottom + left, dx: 41pt, dy: -38pt, font-blackletter(
    weight: w-bold,
    size: title-size,
    fill: title-fill,
  )[#title])
})

// --- One transition compositor for every art-to-page dissolve ----------------
// `transition-art` accepts ordinary user art. A preset supplies the source layout's
// art rectangle, optional underlay, grayscale alpha mask, and coloured transition band.
// Typst builds a small SVG at compile time so the external mask can affect the raw art's
// alpha; any band is then drawn over it exactly as InDesign does. Nothing is pre-faded.
#let _transition-xml(value) = str(value)
  .replace("&", "&amp;")
  .replace("\"", "&quot;")
  .replace("<", "&lt;")
  .replace(">", "&gt;")

#let _transition-mime(data, label) = {
  if (data.len() >= 8
      and data.at(0) == 0x89
      and data.at(1) == 0x50
      and data.at(2) == 0x4e
      and data.at(3) == 0x47) {
    "image/png"
  } else if (data.len() >= 3
      and data.at(0) == 0xff
      and data.at(1) == 0xd8
      and data.at(2) == 0xff) {
    "image/jpeg"
  } else if (data.len() >= 6
      and data.at(0) == 0x47
      and data.at(1) == 0x49
      and data.at(2) == 0x46) {
    "image/gif"
  } else if (data.len() >= 12
      and data.at(0) == 0x52
      and data.at(1) == 0x49
      and data.at(2) == 0x46
      and data.at(3) == 0x46
      and data.at(8) == 0x57
      and data.at(9) == 0x45
      and data.at(10) == 0x42
      and data.at(11) == 0x50) {
    "image/webp"
  } else if data.len() >= 1 and data.at(0) == 0x3c {
    "image/svg+xml"
  } else {
    panic(label + " must be a PNG, JPEG, GIF, WebP, or uncompressed SVG image")
  }
}

#let _transition-data-uri(value, label) = {
  import "@preview/based:0.2.0": base64
  if type(value) == str and value.starts-with("data:") {
    _transition-xml(value)
  } else {
    let kind = type(value)
    assert(
      kind in (bytes, path, str),
      message: label + " must be bytes, a path, a path string, or a data URI",
    )
    let data = if kind == bytes { value } else { read(value, encoding: none) }
    let mime = _transition-mime(data, label)
    "data:" + mime + ";base64," + base64.encode(data)
  }
}

#let _transition-num(value) = str(if type(value) == length { value / 1pt } else { value })

#let _transition-anchor(focus) = if focus == left + top { "xMinYMin" } else if focus == center + top {
  "xMidYMin"
} else if focus == right + top { "xMaxYMin" } else if focus == left + horizon {
  "xMinYMid"
} else if focus == right + horizon { "xMaxYMid" } else if focus == left + bottom {
  "xMinYMax"
} else if focus == center + bottom { "xMidYMax" } else if focus == right + bottom {
  "xMaxYMax"
} else {
  "xMidYMid"
}

#let transition-art(
  art,
  preset: none,
  background: none,
  fit: "cover",
  focus: center + horizon,
) = context {
  assert(preset != none, message: "transition-art requires a transition preset")
  assert(
    type(art) in (bytes, path, str),
    message: "transition-art: art must be bytes, a path, a path string, or a data URI",
  )
  assert(fit in ("cover", "contain", "stretch"),
    message: "transition-art: fit must be cover, contain, or stretch")
  let canvas = preset.canvas
  let art-box = preset.art
  let asset-key = preset.at("asset", default: none)
  let provider-media = if asset-key == none {
    (mask: none, band: none)
  } else {
    litm-assets.get().transitions.at(asset-key)
  }
  let mask = preset.at("mask", default: none)
  let band = preset.at("band", default: none)
  let mask-source = if mask == none {
    none
  } else {
    mask.at("source", default: mask.at(
      "path",
      default: provider-media.at("mask", default: none),
    ))
  }
  let band-source = if band == none {
    none
  } else {
    band.at("source", default: band.at(
      "path",
      default: provider-media.at("band", default: none),
    ))
  }
  let underlay = preset.at("underlay", default: none)
  let width = canvas.width
  let height = canvas.height
  let preserve = if fit == "stretch" { "none" } else {
    _transition-anchor(focus) + if fit == "contain" { " meet" } else { " slice" }
  }
  let mask-def = if mask-source == none { "" } else {
    (
      "<mask id=\"art-mask\" maskUnits=\"userSpaceOnUse\" x=\"0\" y=\"0\" width=\"",
      _transition-num(width), "\" height=\"", _transition-num(height), "\">",
      "<image href=\"", _transition-data-uri(mask-source, "transition mask"), "\" x=\"", _transition-num(mask.x),
      "\" y=\"", _transition-num(mask.y), "\" width=\"", _transition-num(mask.width),
      "\" height=\"", _transition-num(mask.height), "\" preserveAspectRatio=\"none\"/>",
      "</mask>",
    ).join("")
  }
  let mask-attr = if mask-source == none { "" } else { " mask=\"url(#art-mask)\"" }
  let underlay-svg = if underlay == none { "" } else {
    (
      "<rect x=\"", _transition-num(underlay.x), "\" y=\"", _transition-num(underlay.y),
      "\" width=\"", _transition-num(underlay.width), "\" height=\"", _transition-num(underlay.height),
      "\" fill=\"", _transition-xml(underlay.fill), "\"/>",
    ).join("")
  }
  let band-svg = if band-source == none { "" } else {
    (
      "<image href=\"", _transition-data-uri(band-source, "transition band"), "\" x=\"", _transition-num(band.x),
      "\" y=\"", _transition-num(band.y), "\" width=\"", _transition-num(band.width),
      "\" height=\"", _transition-num(band.height), "\" preserveAspectRatio=\"none\"/>",
    ).join("")
  }
  let svg = (
    "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"", _transition-num(width),
    "\" height=\"", _transition-num(height), "\" viewBox=\"0 0 ", _transition-num(width),
    " ", _transition-num(height), "\"><defs>", mask-def, "</defs>", underlay-svg,
    "<image href=\"", _transition-data-uri(art, "transition art"), "\" x=\"", _transition-num(art-box.x),
    "\" y=\"", _transition-num(art-box.y), "\" width=\"", _transition-num(art-box.width),
    "\" height=\"", _transition-num(art-box.height), "\" preserveAspectRatio=\"", preserve,
    "\"", mask-attr, "/>", band-svg, "</svg>",
  ).join("")

  box(width: width, height: height, clip: true, {
    if background != none {
      place(top + left, _media(background, width: width, height: height, fit: "stretch"))
    }
    place(top + left, image(bytes(svg), format: "svg", width: width, height: height))
  })
}

// Presets carry source geometry only. Their art remains a normal replaceable image.
#let art-transitions = (
  opener_thaumaturge: (
    asset: "opener_thaumaturge",
    canvas: (width: 612pt, height: 660pt),
    art: (x: 0pt, y: 0pt, width: 612pt, height: 499.18pt),
    mask: (x: 0pt, y: 0pt, width: 612pt, height: 660pt),
  ),
  trope: (
    asset: "trope",
    canvas: (width: 471.93pt, height: 792pt),
    art: (x: 0pt, y: 0pt, width: 415.20pt, height: 792pt),
    mask: (x: 0pt, y: 0pt, width: 471.93pt, height: 792pt),
  ),
  side_standard: (
    asset: "side_standard",
    canvas: (width: 374.45pt, height: 792pt),
    art: (x: -1pt, y: -1.06pt, width: 262.98pt, height: 794.08pt),
    mask: (x: 0pt, y: 0pt, width: 374.45pt, height: 792pt),
  ),
  side_shifted: (
    asset: "side_shifted",
    canvas: (width: 387.45pt, height: 792pt),
    art: (x: 0pt, y: 0pt, width: 261.97pt, height: 792pt),
    mask: (x: 0pt, y: 0pt, width: 387.45pt, height: 792pt),
  ),
  side_left: (
    asset: "side_left",
    canvas: (width: 374.45pt, height: 792pt),
    art: (x: 0pt, y: 0pt, width: 261.82pt, height: 792pt),
    mask: (x: 0pt, y: 0pt, width: 374.45pt, height: 792pt),
  ),
  side_dark: (
    asset: "side_dark",
    canvas: (width: 382.82pt, height: 792pt),
    art: (x: 0pt, y: 0pt, width: 250.33pt, height: 792pt),
    mask: (x: 0pt, y: 0pt, width: 382.82pt, height: 792pt),
  ),
  journey: (
    asset: "journey",
    canvas: (width: 612pt, height: 535pt),
    art: (x: 0pt, y: 0pt, width: 612pt, height: 528.56pt),
    mask: (x: 0pt, y: 0pt, width: 612pt, height: 535pt),
  ),
  opener_ritual: (
    asset: "opener_ritual",
    canvas: (width: 612pt, height: 660pt),
    art: (x: 0pt, y: 0pt, width: 612pt, height: 522.74pt),
    mask: (x: 0pt, y: 0pt, width: 612pt, height: 660pt),
  ),
  location: (
    asset: "location",
    canvas: (width: 612pt, height: 560pt),
    art: (x: 0pt, y: 0pt, width: 612pt, height: 395.74pt),
    underlay: (fill: "#000000", x: 0pt, y: 0pt, width: 612pt, height: 431.7pt),
    mask: (x: 0pt, y: 0pt, width: 612pt, height: 560pt),
    band: (x: 0pt, y: 315.29pt, width: 612pt, height: 234.82pt),
  ),
  incorporating_left: (
    asset: "incorporating_left",
    canvas: (width: 473.39pt, height: 792pt),
    art: (x: 139.40pt, y: 0pt, width: 335.13pt, height: 792pt),
    mask: (x: 0pt, y: 0pt, width: 473.39pt, height: 792pt),
  ),
  incorporating_top: (
    asset: "incorporating_top",
    canvas: (width: 612pt, height: 545pt),
    art: (x: 0pt, y: 0pt, width: 612pt, height: 397.13pt),
    mask: (x: 0pt, y: 0pt, width: 612pt, height: 545pt),
  ),
)

// --- One transitioned-art page: art on any edge, text in the rest ------------
// The single placement for every bleeding, edge-faded illustration (chapter/section
// openers, themebook side-art, incorporating-art). The art takes a strip on `side`
// (top | bottom | left | right); the `body` text flows in what's left. `amount` is
// where the text zone begins -- a ratio of the page height (top/bottom) or width
// (left/right), or an absolute length. `art` can be normal image content, but transition
// pages pass `transition-art(raw-art, preset: ...)`; its dissolving tail bleeds PAST that
// line and the body sits over the transparent tail. The art + parchment go in the page BACKGROUND (so both
// are page-relative and the body layers on top); `paper-image` overrides the default
// parchment (e.g. a dark journey/magic paper). `h3-rule` shortens the H3 trailing
// rule for the themebook spreads.
#let art-page(
  body,
  art: none,
  side: top,
  amount: 40%,
  paper-image: none,
  num-fill: white,
  top-margin: 2cm,
  base-margin: 1.8cm,
  base-bottom: 2.4cm,
  h3-rule: none,
  footer: auto,
) = {
  assert(side in (left, right, top, bottom),
    message: "art-page: side must be left, right, top, or bottom")
  let horiz = side == left or side == right
  let a = if type(amount) == ratio { amount * (if horiz { 612pt } else { 792pt }) } else { amount }
  let mar = if side == left { (left: a, right: base-margin, top: top-margin, bottom: base-bottom) } else if side == right { (right: a, left: base-margin, top: top-margin, bottom: base-bottom) } else if side == top { (top: a, x: base-margin, bottom: base-bottom) } else { (bottom: a, x: base-margin, top: top-margin) }
  // A reserved side column shoves the running footer inward, so pull it back to the
  // page's usual left edge (num-fill recolours it to read over the dark art). Top /
  // bottom / right art keeps the normal footer.
  let foot = if footer != auto { footer } else if side == left { place(left + horizon, dx: base-margin - a, book-footer(fill: num-fill)) } else { book-footer(rule: true) }
  let paper = if paper-image != none {
    _media(paper-image, width: 100%, height: 100%, fit: "stretch")
  } else { context {
    let inherited = litm-paper-image.get()
    if inherited != none {
      _media(inherited, width: 100%, height: 100%, fit: "stretch")
    } else {
      rect(width: 100%, height: 100%, fill: litm-paper-fill.get())
    }
  } }
  page(margin: mar, footer: foot, background: {
    place(top + left, paper)
    if art != none {
      // Art bleeds off its edge, filling the cross axis; its faded inner edge
      // overflows past the reserved strip, behind the body.
      if type(art) == content {
        place(if side == left { top + left } else if side == right { top + right } else if side == top { top + center } else { bottom + center }, art)
      } else if side == left {
        place(top + left, image(art, height: 100%))
      } else if side == right {
        place(top + right, image(art, height: 100%))
      } else if side == top {
        place(top + center, image(art, width: 100%))
      } else {
        place(bottom + center, image(art, width: 100%))
      }
    }
  }, {
    if h3-rule != none { heading-rules(h3: h3-rule, body) } else { body }
  })
}

// --- Sidebar column layout (wide main column + a ruled aside column) --------
// `body` fills the wide left column; `aside` the narrow right column, with a
// thin rule between them, like the reference's two-column reference pages.
// --- Two-column layout: a wide main column + a narrower side column ---------
// The side column (`aside`) holds `sidebar-section`s (each with their own rule),
// a `theme-kit` card, an image, and so on. No divider is drawn here: the rule,
// where wanted, belongs to each `sidebar-section` so it can break between them.
#let with-sidebar(
  body,
  aside,
  side: right,
  aside-width: 172pt,
  gutter: 24pt,
) = {
  assert(side in (left, right),
    message: "with-sidebar: side must be left or right")
  if side == left {
    grid(columns: (aside-width, 1fr), column-gutter: gutter, aside, body)
  } else {
    grid(columns: (1fr, aside-width), column-gutter: gutter, body, aside)
  }
}

// --- Sidebar section (a side-column block with its own hand-drawn left rule) -
// The hand-drawn ink rule down the side of the column belongs to each section,
// so stacking sections leaves the gaps the reference shows -- the rule is NOT one
// continuous line. It is the real extracted brush stroke (`sidebar-rule.png`),
// stretched to the measured content height. Pass `inset: 0pt` for a centred
// section (e.g. a tag list). `side` follows the sidebar's column: the rule sits
// on the INTERIOR edge (left rule for a right column, right rule for a left one).
#let sidebar-section(body, inset: 14pt, side: right) = context {
  assert(side in (left, right),
    message: "sidebar-section: side must be left or right")
  let rule-source = _required-asset(litm-assets.get().rules.sidebar, "sidebar divider")
  block(spacing: 1.5em, width: 100%, layout(size => {
    let bar-col = 4.6pt
    let gutter = calc.max(0pt, inset - bar-col)
    let content = box(width: size.width - bar-col - gutter, body)
    let rule = _media(
      rule-source,
      width: bar-col,
      height: measure(content).height,
      fit: "stretch",
    )
    if side == left {
      grid(columns: (1fr, bar-col), column-gutter: gutter, content, rule)
    } else {
      grid(columns: (bar-col, 1fr), column-gutter: gutter, rule, content)
    }
  }))
}

// --- Aside note (handwritten sidebar title + body, not boxed) ---------------
// Title and body are SHEARED by `angle` (a vertical skew), so each line slants
// while the rule-side margin stays vertical -- matching InDesign's frame shear.
// NOT a block rotation (which would swing the whole paragraph off the rule).
// `side: left` mirrors it for a LEFT-column sidebar: the note is right-aligned so
// the text hugs the rule on its right (the shear angle is unchanged -- the source
// left/right sidebars share the same -5deg shear, only the alignment flips).
#let aside-note(title: none, body, angle: -5deg, width: 132pt, side: right, inset: 14pt) = sidebar-section(side: side, inset: inset, {
  // Shear the title AND body together (one frame). Skewing them as two separate
  // reflow:true boxes made the body box ~13pt taller at the top, opening an
  // extra gap between the title and the first body line.
  let note = skew(ay: angle, reflow: true, {
    if title != none {
      block(below: 0.9em, font-hand-brush(
        size: 20pt, fill: dark-red,
      )[#title])
    }
    box(width: width, par(
      leading: 0.46em,
      font-hand(size: 15pt, fill: ink, body),
    ))
  })
  if side == left { align(right, note) } else { note }
})

// --- Icons legend (handwritten key: icon + bold name + description) ---------
// Each item is an `(icon, name, description)` tuple; `icon` is your own symbol
// or image. In the source the icon is an INLINE anchored glyph at the start of
// the paragraph (so the text wraps back under it), NOT a hanging bullet. The
// title and each item are tilted by `angle` for the hand-annotated look; the
// icon is counter-tilted so it stays upright while travelling with its text.
#let icon-legend(title: [Icons Legend], angle: -5deg, ..items) = sidebar-section({
  // Shear the WHOLE legend once (one frame, like the source) so items flow with
  // normal paragraph spacing. Skewing each item's box separately would add the
  // shear's ~13pt height to every item, inflating the gaps between them.
  skew(ay: angle, reflow: true, box(width: 150pt, {
    block(below: 0.4em, font-hand-brush(
      size: 20pt, fill: dark-red,
    )[#title])
    for it in items.pos() {
      let (icon, name, desc) = it
      block(spacing: 0.75em, par(
        leading: 0.46em,
        font-hand(size: 15pt, fill: ink)[
          #box(skew(ay: -angle, reflow: false, icon))#h(4pt)#text(weight: w-bold)[#name,] #desc
        ],
      ))
    }
  }))
})

// --- Example tag list (a titled, centred list of tags) ----------------------
// The title and tags stay upright — only the neighbouring handwritten notes
// are tilted.
#let tag-list(title: [Example Tag List], ..tags) = sidebar-section(inset: 0pt, {
  block(below: 8pt, width: 100%, align(center, font-display(
    weight: w-medium,
    size: 12pt,
    tracking: 0.06em,
    fill: dark-red-soft,
  )[#upper(title)]))
  block(above: 8pt, width: 100%, align(center, box(width: 150pt, align(center, par(leading: 0.5em)[
    #tags.pos().map(t => tag(t)).join(linebreak())
  ]))))
})

// --- Thaumaturgical constellation -------------------------------------------
// The default "Shepherds Crook Stars" art with labels placed beside its nodes.
// `positions` are `(x, y)` fractions of the image box; pass your own art and
// same-length labels/positions to reuse the layout mechanism.
#let constellation(
  art: auto,
  labels: auto,
  positions: (
    (0.321, 0.130), (0.762, 0.171), (0.224, 0.246), (0.484, 0.349),
    (0.760, 0.358), (0.240, 0.496), (0.640, 0.496), (0.269, 0.631),
    (0.741, 0.676), (0.549, 0.832),
  ),
  width: 212pt,
) = context {
  let art = if art == auto {
    _required-asset(litm-assets.get().diagrams.constellation, "constellation diagram")
  } else {
    art
  }
  let labels = if labels == auto { positions.map(_ => [\[tag\]]) } else { labels }
  assert(labels.len() == positions.len(),
    message: "constellation: labels and positions must have the same length")
  let img = _media(art, width: width)
  let h = measure(img).height
  box(width: width, height: h, {
    place(top + left, img)
    for ((fx, fy), label) in positions.zip(labels) {
      place(top + left, dx: fx * width, dy: fy * h, box(tag(label)))
    }
  })
}

// --- Oracle: a d66 random-generator lookup table (page 39) ------------------
// Column 1 is always the d66 ROLL range; `columns` are the remaining data-column
// headers (the count is up to you -- typically 2-4 more). Each row is
// `(range, ..cells)`: one cell per data column, each either plain content (text)
// or a `d6-list(..)` numbered sub-table. The header row sits on the extracted tan
// art bar; body rows alternate two beige fills. Column widths = `roll-width` +
// `widths` (auto = distribute `total-width` evenly across the data columns).

// A numbered d6 sub-list inside a cell: each item renders as "(label) body" on
// its own line, e.g. `d6-list(("1-2", [Lorem]), ("3-4", [Lorem]))`.
#let d6-list(..items) = {
  set par(leading: 0.58em, justify: false)
  items.pos().map(((label, body)) => [(#label) #body]).join(linebreak())
}

#let oracle(
  columns: (),
  rows: (),
  widths: auto,
  roll-header: [Roll d66],
  roll-width: 40pt,
  total-width: 564pt,
  header-art: auto,
  header-aspect: auto,
  row-dark: rgb("#e2d7c6"),
  row-light: rgb("#ebe5db"),
) = context {
  let header-art = if header-art == auto {
    _required-asset(litm-assets.get().banners.oracle_header, "oracle header")
  } else {
    header-art
  }
  let dwidths = if widths == auto {
    columns.map(_ => (total-width - roll-width) / columns.len())
  } else { widths }
  let all-widths = (roll-width, ..dwidths)
  let total = all-widths.sum()
  let header-aspect = if header-aspect == auto {
    let natural = measure(_media(header-art))
    natural.width / natural.height
  } else {
    header-aspect
  }
  let header-h = total / header-aspect
  let hstyle(body) = font-display(weight: w-extrabold, size: 8pt, fill: dark-brown)[#upper(body)]
  block(width: total, breakable: false, {
    set text(font: font-family("body"), size: 9pt, fill: ink)
    // Stack so the body abuts the header; the small negative spacing lets the first
    // row sit right under the bar's bottom edge (matching the source) rather than
    // leaving the art's bottom padding as a gap.
    stack(
      spacing: -3pt,
      // Header row: the tan art bar with the column titles centred on it.
      box(width: total, height: header-h, {
        place(top + left, _media(header-art, width: total, height: header-h, fit: "stretch"))
        grid(
          columns: all-widths,
          rows: header-h,
          inset: (x: 7pt, y: 4pt),
          align: (c, r) => if c == 0 { center + horizon } else { left + horizon },
          hstyle(roll-header), ..columns.map(c => hstyle(c)),
        )
      }),
      // Body: alternating row fills, every cell vertically centred.
      grid(
        columns: all-widths,
        inset: (x: 7pt, y: 5pt),
        fill: (c, r) => if calc.even(r) { row-dark } else { row-light },
        align: (c, r) => if c == 0 { center + horizon } else { left + horizon },
        ..rows.flatten(),
      ),
    )
  })
}
