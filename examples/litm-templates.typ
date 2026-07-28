// =============================================================================
// A Typst recreation of "LitM Templates v4" — exercises every element of the
// template across multiple pages, mirroring the official showcase document.
//
//   typst compile --root . --font-path fonts examples/litm-templates.typ
//
// Copyrighted logos, paper textures, and artwork are NOT included; where the
// official document uses them, this file shows a labelled placeholder instead.
// =============================================================================

#import "../lib.typ": *
#import "../assets/full.typ": full-assets

// This document targets an *exact* match to the official layout, so it uses the
// real parchment asset. Download the free Cauldron of Mist assets into /assets
// (see assets/README.md) before compiling.
#show: litm-book.with(
  title: "[Sample Title]",
  running: "[Sample Title]",
  assets: full-assets,
  typography: full-fonts,
  paper-image: image(full-assets.papers.book, width: 100%, height: 100%, fit: "stretch"),
  h2-rule-image: full-assets.rules.heading_h2,
)

// --- Cover page -------------------------------------------------------------
// `background`, the white logos and the ornate `frame` are the reusable cover
// design; `central-art` is your own cover image (a slot shows inside the frame
// until you add it).
#cover-page(
  title: [Sample Title],
  subtitle: [Subtitle],
  background: "/assets/Cover background.png",
  frame: "/assets/Cover frame.png",
  // central-art: "/assets/your-cover-art.png",
  cauldron-logo: "/assets/Cauldron of Mist logo white.png",
  litm-logo: "/assets/Legend in the Mist logo white.png",
)

// --- Disclaimer & credits (page 2, two columns) -----------------------------
// Mirrors the official page 2: a faint rule near the top, then a two-column
// split (Disclaimer left, Credits right). The wording is the Community Content
// Agreement boilerplate — fill in the bracketed placeholders.
#page(footer: none)[
  #v(1fr)
  #image("/assets/disclaimer-rule.png", width: 100%)
  #v(0.5cm)
  #set par(spacing: 1.0em)
  #columns(2, gutter: 1.2cm)[
    #heading(level: 3)[Disclaimer]
    This product was created under license. Legend in the Mist and its logo are
    trademarks of Son of Oak Game Studio LLC. All Legend in the Mist setting
    material, art, and trade dress are the property of Son of Oak Game Studio LLC.

    This work contains material that is copyright of Son of Oak Game Studio LLC
    and/or other authors. Such material is used with permission under the
    Community Content Agreement for Cauldron of Mist.

    All other original material in this work is copyright \[THIS YEAR\] by \[YOUR
    LEGAL NAME OR COMPANY NAME\] and published under the Community Content
    Agreement for Cauldron of Mist.

    #colbreak()
    #heading(level: 3)[Credits]
    Writers: \[your names\]

    Art: \[your artists\]

    Graphic Design: \[your designers\]

    Legend in the Mist created by Amit Moshe and published by Son of Oak Game
    Studio LLC.
  ]
]

// --- Title page (page 3, Cauldron of Mist front matter) ---------------------
// The Cauldron of Mist banner and the "Legend in the Mist" wordmark are brand
// logos (vector art in the official InDesign file, not part of the asset pack).
// Drop the official logo images in /assets and reference them here; until then
// the page shows labelled slots.
#title-page(
  title: [Sample Title],
  subtitle: [Subtitle],
  cauldron-logo: "/assets/Cauldron of Mist logo.png",
  litm-logo: "/assets/Legend in the Mist logo.png",
)

// --- Chapter opener (page 4, full-page art + blackletter title) -------------
// `background` is your own full-page chapter art; the example uses the official
// sample image — copy references/Links/3-4.png into /assets, or use your own.
#chapter(
  title: "[Chapter Title]",
  background: "/assets/3-4.png",
  focus: left + horizon,
)

// --- Page 5: chapter opening (banner, centred title, drop-cap lede) ---------
// `transition-art` applies the reference opener mask to an ordinary illustration at
// compile time, so the page parchment shows through the torn edge. `art-page(side: top)`
// puts the banner across the top and flows the title + drop-cap lede below it; `amount`
// is where the text starts (505pt lands the centred title over the fade). The drop-cap
// "Highlight" lede owns its spacing.
#art-page(
  art: transition-art(path("/assets/Thaumaturge scene.png"), preset: art-transitions.opener_thaumaturge),
  side: top,
  amount: 505pt,
)[
  #align(center, block(width: 380pt, {
    set align(left)
    show heading.where(level: 1): set align(center)
    [= Title H1]
    dropcap("Highlight, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue, eget posuere urna pretium.")
    [
      Basic text, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut
      ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.
      Donec non augue id elit laoreet consequat.
    ]
  }))
]

// --- Page 6: heading hierarchy + tags/icons, with a ruled sidebar -----------
// `with-sidebar` splits the page into a wide main column and a narrow aside.
// Icons are loaded from the (gitignored) assets/icons folder produced by
// scripts/extract-icons.py. Swap in your own symbols or images as needed.
#with-sidebar(
  [
    = Title H1

    == Title H2

    #lede(below: 12.5pt)[Highlight, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In
    ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum
    sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem
    posuere semper non ac augue.]

    // These bullets continue the Highlight paragraph style (display serif,
    // semibold, 14pt) -- matching the reference, not the default basic-text list.
    #[
      #set text(font: fonts.display, weight: weights.semibold, size: 14pt)
      - Bullet. Proin quis urna tincidunt, pellentesque velit in, blandit erat.
      - Bullet. Proin quis urna tincidunt, pellentesque velit in, blandit erat.
    ]

    Basic text, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut
    ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.
    Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere
    semper non ac augue.

    === Title H3

    Basic text, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut
    ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.
    Donec non augue id elit laoreet consequat.

    - Bullet. Donec non augue id elit laoreet consequat.
    - Bullet. Donec non augue id elit laoreet consequat.

    ==== Title H4

    Basic text, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut
    ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.
    Donec non augue id elit laoreet consequat.

    === Tags and Icons

    #block(spacing: 0.7em, par(leading: 0.43em)[
      #tag[tag], #weakness-tag[weakness tag], #status[status], #limit-tag[limit] \
      #icon("success") Success, #icon("success-consequence") Success & Consequence, #icon("consequence") Consequence \
      #icon("backpack") Backpack, #icon("scratch") Scratch \
      #icon("origin") Origin, #icon("adventure") Adventure, #icon("greatness") Greatness \
      #icon("dice", size: 1em) Dice
    ])
  ],
  [
    #aside-note(title: [\[Sidebar Title\]], width: 150pt)[
      \[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
      elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus
      ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur
      metus eu ante pharetra tincidunt.
    ]

    #icon-legend(
      title: [Icons Legend],
      (icon("skippable", size: 15pt), [Skippable scene], [if you're running the adventure as a one-shot, and not as part of a bigger campaign.]),
      (icon("solo-coop", size: 15pt), [Solo/Co-op players, skip this], [until explicitly directed to read it.]),
      (icon("core-revelation", size: 15pt), [Core Revelation in this scene], [important for the unfolding of the series.]),
      (icon("lore-revelation", size: 15pt), [Lore Revelation in this scene], [important for a greater understanding of the setting.]),
    )

    #tag-list(
      title: [Example Tag List],
      [burning smoke powder], [calming tea], [cleansing brew], [fireproof balm],
      [growth elixir], [healing salve], [magnetizing oil], [memory dew],
      [necrotic spider venom], [owl vision drops],
    )
  ],
)

// --- Page 7: Trope page (full-bleed character art + three trope cards) -------
// The character art is one of the free Cauldron of Mist character pieces
// (references/Art (logo free)/) and the torn-paper card texture is pulled out
// by scripts/extract-assets.py; both live in the gitignored assets/ folder.
#let _sample-trope = trope-card(
  title: [\[Character trope\]],
  desc: [\[Character trope description\] Lorem ipsum dolor sit amet, consectetur
  adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae
  dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque
  in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt,
  pellentesque velit in, blandit erat.],
  texture: "/assets/trope-card-paper.png",
  kits: (
    ([\[Theme Kit \#1\]], [(\[Themebook\], \[Page \#\])]),
    ([\[Theme Kit \#2\]], [(\[Themebook\], \[Page \#\])]),
    ([\[Theme Kit \#3\]], [(\[Themebook\], \[Page \#\])]),
  ),
  choose: (
    ([\[Theme Kit \#3\]], [(\[Themebook\], \[Page \#\])]),
    ([\[Theme Kit \#3\]], [(\[Themebook\], \[Page \#\])]),
    ([\[Theme Kit \#3\]], [(\[Themebook\], \[Page \#\])]),
  ),
  backpack: ([\[tag \#1\]], [\[tag \#2\]], [\[tag \#3\]]),
)

#trope-page(
  category: [\[Trope Category\]],
  art: transition-art(path("/assets/Character - Blacksmith 9_16.png"), preset: art-transitions.trope),
  art-side: left,
  tropes: (_sample-trope, _sample-trope, _sample-trope),
)

// --- Page 8: Theme definition & tag questions -------------------------------
// The theme-definition layout: a character image bleeds down one side and
// dissolves into the page, with the theme header + questions in the column
// beside it. `might` ("origin" | "adventure" | "greatness" | "variable") drives
// the accent colour, the badge glyph, and the name-border flourish.
#art-page(
  art: transition-art(path("/assets/Origin scene.png"), preset: art-transitions.side_standard),
  side: left,
  amount: 214pt,
  h3-rule: 94pt,
)[
  #themebook(
    name: [\[Theme Name\]],
    might: "origin",
    examples: ([\[Example 1\]], [\[Example 2\]], [\[Example 3\]], [\[Example 4\]]),
  )[
    \[Description of Themebook\] Lorem ipsum dolor sit amet, consectetur
    adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae
    dictum erat fermentum sed. Donec non augue id elit laoreet consequat.
    Quisque in urna in lorem posuere semper non ac augue. Proin quis urna
    tincidunt, pellentesque velit in, blandit erat.

    - \[Prompt \#1 about Themebook\]
    - \[Prompt \#2 about Themebook\]
    - \[Prompt \#3 about Themebook\]
    - \[Prompt \#4 about Themebook\]
    - \[Prompt \#5 about Themebook\]
  ]

  === Power Tag Questions
  #question-list(
    [\[Power Tag Question A\]], [\[Power Tag Question B\]], [\[Power Tag Question C\]],
    [\[Power Tag Question D\]], [\[Power Tag Question E\]], [\[Power Tag Question F\]],
    [\[Power Tag Question G\]], [\[Power Tag Question H\]], [\[Power Tag Question I\]],
    [\[Power Tag Question J\]],
  )

  === Weakness Tag Questions
  #question-list(
    [\[Weakness Tag Question A\]], [\[Weakness Tag Question B\]],
    [\[Weakness Tag Question C\]], [\[Weakness Tag Question D\]],
  )

  === Quest Ideas
  - \[Quest prompt \#1\]
  - \[Quest prompt \#2\]
  - \[Quest prompt \#3\]
]

// --- Page 9: Special improvements & six example theme kits -------------------
// These dense catalog pages use a slightly smaller bottom margin so both card
// rows fit without weakening the document-wide H3 spacing.
#let _kit-page-margin = (top: 2cm, bottom: 2.05cm, x: 1.8cm)
#page(margin: _kit-page-margin)[
  === Special Improvements
  #checklist(
    ..range(1, 6).map(n => [*\[Theme Special \##n\]:* \[Theme Special description\]
    Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est.
    Phasellus ornare pretium ante, vitae dictum erat fermentum sed.]),
  )

  === Theme Kits
  #let _sample-kit = theme-kit(
    might: "origin",
    power-title: [\[Power Tag A\]],
    power-tags: (
      [\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]],
      [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]],
    ),
    weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
    quest: [\[Quest\]],
    special: [*\[Theme Special\]:* \[Theme Special description\]],
  )
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 4pt,
    row-gutter: 2pt,
    ..range(6).map(_ => _sample-kit),
  )
]

// --- Pages 10-15: Adventure / Greatness / Variable Might themebooks ----------
// The same two-page spread as the Origin themebook (pages 8-9), driven entirely
// by the `might` argument -- a compact showcase of the might system. The two
// bundled character portraits are reused across the pages.
#let _tb-questions = [
  === Power Tag Questions
  #question-list(
    [\[Power Tag Question A\]], [\[Power Tag Question B\]], [\[Power Tag Question C\]],
    [\[Power Tag Question D\]], [\[Power Tag Question E\]], [\[Power Tag Question F\]],
    [\[Power Tag Question G\]], [\[Power Tag Question H\]], [\[Power Tag Question I\]],
    [\[Power Tag Question J\]],
  )

  === Weakness Tag Questions
  #question-list(
    [\[Weakness Tag Question A\]], [\[Weakness Tag Question B\]],
    [\[Weakness Tag Question C\]], [\[Weakness Tag Question D\]],
  )

  === Quest Ideas
  - \[Quest prompt \#1\]
  - \[Quest prompt \#2\]
  - \[Quest prompt \#3\]
]

#let _themebook-page(might, art, intro) = art-page(art: art, side: left, amount: 214pt, h3-rule: 94pt)[
  #themebook(
    name: [\[Theme Title\]],
    might: might,
    examples: ([\[Example 1\]], [\[Example 2\]], [\[Example 3\]], [\[Example 4\]]),
  )[
    #intro

    - \[Prompt \#1 about Themebook\]
    - \[Prompt \#2 about Themebook\]
    - \[Prompt \#3 about Themebook\]
    - \[Prompt \#4 about Themebook\]
    - \[Prompt \#5 about Themebook\]
  ]

  #_tb-questions
]

#let _kit-page(kit-mights) = page(margin: _kit-page-margin)[
  === Special Improvements
  #checklist(
    ..range(1, 6).map(n => [*\[Theme Special \##n\]:* \[Theme Special description\]
    Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est.
    Phasellus ornare pretium ante, vitae dictum erat fermentum sed.]),
  )

  === Theme Kits
  #grid(
    columns: (1fr, 1fr, 1fr), column-gutter: 4pt, row-gutter: 2pt,
    ..kit-mights.map(m => theme-kit(
      might: m,
      power-title: [\[Power Tag A\]],
      power-tags: (
        [\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]],
        [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]],
      ),
      weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
      quest: [\[Quest\]],
      special: [*\[Theme Special\]:* \[Theme Special description\]],
    )),
  )
]

// Reference 10-11: Adventure Might.
#_themebook-page("adventure", transition-art(path("/assets/Adventure scene.png"), preset: art-transitions.side_standard), [\[Description of Themebook\] #lorem(64)])
#_kit-page(range(6).map(_ => "adventure"))

// Reference 12-13: Greatness Might.
#_themebook-page("greatness", transition-art(path("/assets/Greatness scene.png"), preset: art-transitions.side_shifted), [\[Description of Themebook\] #lorem(64)])
#_kit-page(range(6).map(_ => "greatness"))

// Reference 14-15: Variable Might -- the header shows all three badges and the
// kits mix the mights.
#_themebook-page("variable", transition-art(path("/assets/Variable scene.png"), preset: art-transitions.side_left), [
  \[Description of Themebook\] #lorem(34)

  *\[Theme Title\] Might:*
  #might-badge("origin", size: 12pt) \[Origin descriptors\]
  #might-badge("adventure", size: 12pt) \[Adventure descriptors\]
  #might-badge("greatness", size: 12pt) \[Greatness descriptors\]
])
#_kit-page(("origin", "adventure", "greatness", "origin", "adventure", "greatness"))

#pagebreak()

// --- Page 16: Theme kits reference + pre-made story themes -------------------
// A normal flow page: the "Theme Kits" title over three full kits (one per
// might), then "Pre-made Story Themes" with a lede intro and four lighter story
// themes -- one per might plus a neutral, might-less card.
== Theme Kits

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 4pt,
  ..("origin", "adventure", "greatness").map(m => theme-kit(
    might: m,
    power-title: [\[Power Tag A\]],
    power-tags: (
      [\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]],
      [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]],
    ),
    weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
    quest: [\[Quest\]],
    special: [*\[Theme Special\]:* \[Theme Special description\]],
  )),
)

// The H2 underline is a hand-placed brush that varies per page in the source; the
// "Pre-made Story Themes" rule is shorter than the default (ref ~228pt).
#heading-rules(h2: 228pt)[
  == Pre-made Story Themes
]

#lede[For companions, treasures, special items, etc. that can be given to Heroes.]

#let _story(m) = story-theme(
  might: m,
  power-title: [\[Power Tag A\]],
  power-tags: ([\[2nd Power Tag\]], [\[3rd Power Tag\]]),
  weakness-tags: ([\[Weakness Tag\]],),
)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 4pt,
  row-gutter: 8pt,
  _story("origin"), _story("adventure"), _story("greatness"), _story(none),
)

#pagebreak()

// --- Page 17: Action grimoire entry & rote ----------------------------------
// A two-column reference page: an action grimoire entry (title, boxed examples,
// description) on the left and a rote (title, flavour, practitioners,
// description) on the right, each followed by the shared Power / Success /
// Consequences sections built from the same composable functions.
// Gutter 20pt = the InDesign column gap (content 510pt -> two 245pt columns,
// right column at x316); 1.1cm was ~11pt too wide and squeezed the columns.
#columns(2, gutter: 20pt)[
  #action-grimoire-entry(
    title: [\[Action Grimoire Entry\]],
    examples: range(10).map(_ => [\[Action example\]]),
  )[
    \[Action description\] Lorem ipsum dolor sit amet, consectetur adipiscing
    elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat
    fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in
    lorem posuere semper.
  ]

  #power(
    positive: range(9).map(_ => [\[Positive tag/status category\]]),
    negative: range(6).map(_ => [\[Negative tag/status category\]]),
  )
  #success(
    effects: range(3).map(_ => ([\[Effect\]], [\[Effect description\]])),
    extra-feats: range(6).map(_ => [\[Extra feat\]]),
  )
  #consequence(..range(6).map(_ => [\[Consequence\]]))

  #colbreak()

  #rote(
    title: [\[Rote title\]],
    flavour: [\[Flavour text\] "Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec augue id elit laoreet consequat. Quisque in urna in lorem semper."],
    practitioners: [\[Who can use this rote\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.],
    description: [\[Rote description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium an],
  )

  #power(
    positive: range(9).map(_ => [\[Positive tag/status category\]]),
    negative: range(5).map(_ => [\[Negative tag/status category\]]),
  )
  #success(
    effects: range(3).map(_ => ([\[Effect\]], [\[Effect description\]])),
    extra-feats: range(6).map(_ => [\[Extra feat\]]),
  )
  #consequence(..range(6).map(_ => [\[Consequence\]]))
]

#pagebreak()

// --- Page 18: Cooking recipes & crafting designs ----------------------------
// Two columns of granted-item entries: recipes (which grant statuses) on the
// left, crafting designs (which grant power tags + a weakness) on the right.
// Page 18's Cooking/Crafting H2 rules are hand-placed shorter (ref ~226pt).
#heading-rules(h2: 226pt)[
  #columns(2, gutter: 0.5cm)[
    == Cooking Recipes

  #recipe(
    name: [\[Recipe name\]],
    ingredients: [\[ingredients\], Lorem, ipsum dolor, sit amet.],
    statuses: ([\[status\]], [\[status\]]),
  )[\[Description\] #lorem(16)]

  #recipe(
    name: [\[Recipe name\]],
    ingredients: [\[ingredients\], Lorem, ipsum dolor, sit amet.],
    statuses: ([\[status\]], [\[status\]]),
  )[\[Description\] #lorem(15)]

  #recipe(
    name: [\[Recipe name\]],
    ingredients: [\[ingredients\], Lorem, ipsum dolor, sit amet.],
    statuses: ([\[status\]], [\[status\]]),
  )[\[Description\] #lorem(16)]

    #colbreak()

    == Crafting Designs

  #crafting(
    name: [\[Crafting name\]],
    ingredients: [\[ingredients\], Lorem, ipsum dolor, sit amet.],
    main-tag: [\[main tag\]], tags: ([\[tag\]], [\[tag\]]), weakness: [\[weakness tag\]],
  )[\[Description\] #lorem(34)]

    #crafting(
      name: [\[Crafting name\]],
      ingredients: [\[ingredients\], Lorem, ipsum dolor, sit amet.],
      main-tag: [\[main tag\]], tags: ([\[tag\]], [\[tag\]]), weakness: [\[weakness tag\]],
    )[\[Description\] #lorem(24)]
  ]
]

// --- Page 19: Way of Magic intro --------------------------------------------
// A magic-theme opener composed from existing pieces: the full-height castle/eagle
// scene (extracted clean from the PDF and faded through the shared vertical mask,
// exactly like the themebook side-art on pages 8-14) over a warmer parchment, then
// the eyebrow, blackletter title, decorative divider, red kicker, lede description,
// and the magic entries (H3 header + bold ingredient + description) in the column.
#art-page(
  art: transition-art(path("/assets/Magic scene.png"), preset: art-transitions.side_dark),
  side: left,
  amount: 228pt,
  top-margin: 1.45cm,
  paper-image: image("/assets/magic-paper.jpg", width: 100%, height: 100%, fit: "cover"),
  h3-rule: 94pt,
)[
  #magic-intro(
    eyebrow: [Way of Magic],
    title: [\[Way of Magic Title\]],
    kicker-text: [\[Intro styled as a lede\]. Lorem ipsum dolor sit amet, consectetur adipiscing.],
  )[\[Description of themebook\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt, pellentesque velit in, blandit erat. Aenean tincidunt a elit in sodales. Aenean eleifend, justo sed egestas consectetur, nulla tellus lobortis ipsum, sed lobortis.]

  #magic-entry(header: [\[Magic Header\]], ingredient: [\[Ingredient\]])[
    \[Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt, pellentesque velit in, blandit erat. Aenean tincidunt a elit in sodales. Aenean eleifend, justo sed egestas consectetur, nulla tellus lobortis ipsum, sed lobortis orci lectus at nulla. Fusce finibus turpis at velit placerat sodales. In vitae mi vel ex vestibulum ultrices. Orci varius natoque penatibus et magnis dis parturient montes, nascetur ridiculus mus. Morbi vitae mi eros.

    Aenean convallis venenatis gravida. Nunc iaculis, tortor eu faucibus semper, ex mauris semper ipsum, id vehicula leo nisi a purus. Etiam erat nulla, blandit a lobortis quis, sollicitudin quis ipsum. Aliquam ac ultricies purus. Etiam nec placerat nunc. Aliquam erat volutpat. Morbi fermentum orci sem, sed tincidunt orci posuere sed. Fusce pellentesque eros id nibh scelerisque, id laoreet mi posuere.
  ]
  #magic-entry(header: [\[Magic Header\]], ingredient: [\[Ingredient\]])[\[Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt, pellentesque velit in, blandit erat. Aenean tincidunt a elit in sodales. Fusce finibus turpis at velit placerat sodales. In vitae mi vel ex vestibulum ultrices. Orci varius natoque penatibus et magnis dis parturient montes, nascetur ridiculus mus. Morbi vitae mi eros.]
]

// --- Page 20: Magic theme kits ----------------------------------------------
// Nothing new here -- the same theme-kit cards as page 10, reframed as magic
// theme kits: an H3 title, three H4-headed kit blurbs in a narrow measure, then
// the three kits in a row. A showcase that every piece is already a function.
=== Magic Theme Kits

==== \[Theme Kit\] (Origin/Adventure/Greatness)
#block(width: 63%)[\[Theme kit description\]. #lorem(40)]

==== \[Theme Kit\] (Origin/Adventure/Greatness)
#block(width: 63%)[\[Theme kit description\]. #lorem(40)]

==== \[Theme Kit\] (Origin/Adventure/Greatness)
#block(width: 63%)[\[Theme kit description\]. #lorem(40)]

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 4pt,
  ..("origin", "adventure", "greatness").map(m => theme-kit(
    might: m,
    power-title: [\[Power Tag A\]],
    power-tags: (
      [\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]],
      [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]],
    ),
    weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
    quest: [\[Quest\]],
    special: [*\[Theme Special\]:* \[Theme Special description\]],
  )),
)

#pagebreak()

// --- Page 21: Annotated magic theme kits ------------------------------------
// A two-column reference: a wide annotated column on the left and a theme-kit
// card as the aside on the right (with-sidebar draws no rule here). The H3 title
// wraps to two lines, so its tapered rule trails the LAST line -- the reason the
// H3 rule is now inline. The example lines are composed from the same pieces:
// yellow `tag`s, green `status`es, the `sparkle-badge` granted-effect marker,
// and the `weakness-chevron`.
#{
  let ex-tag = tag([\[tag\]]) // yellow example tag
  let ex-status = green-tag([status]) // green example status
  let bold-tag(body) = tag()[#text(weight: weights.bold)[#body]] // bold highlighted tag
  let bullet(body) = block(above: 0pt, below: 0.35em, grid(
    // The source hangs the bullet text 14.2pt from the paragraph left and CENTERS
    // the 13pt sparkle in that space (landing it at x51.6-64.6), leaving the
    // source's ~0.6pt gap before the text at x65.2.
    columns: (14.2pt, 1fr), column-gutter: 0pt,
    align: (center + horizon, left + horizon),
    sparkle-badge(), text(size: 11.5pt)[#body],
  ))
  let rote-ex(body) = block(above: 0pt, below: 0.55em)[#ex-tag \[Description\] #body]
  let checkbox = box(baseline: 15%, rect(
    width: 9pt, height: 9pt, radius: 1pt, stroke: 0.7pt + rgb("#9d8b6f"),
  ))
  let body-para = [\[Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt, pellentesque velit in, blandit erat.]

  with-sidebar(
    side: right,
    aside-width: 168pt,
    gutter: 7pt,
    [
      === \[Annotated Magic#linebreak()Theme Kits\]

      #body-para

      ==== \[Name of the Theme Kit\]

      #body-para

      ==== \[Optional - Rotes\]

      #rote-ex[Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec laoreet consequat. #sparkle-badge() Give \[#ex-status, #ex-status…\].]
      #rote-ex[Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec laoreet consequat. #sparkle-badge() Give \[#ex-status, #ex-status…\].]
      #rote-ex[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante.]

      ==== \[Optional - Typical Success Effects\]

      #bullet[Lorem ipsum dolor sit amet #ex-status.]
      #bullet[Lorem ipsum dolor sit amet #ex-tag.]
      #bullet[Lorem ipsum dolor sit amet augue id elit laoreet conse.]

      ==== \[Optional - Typical Success Effects - Story Themes\]

      #bullet[#bold-tag[\[Story theme tag\]], #ex-tag, #ex-tag, #weakness-tag[\[weakness tag\]]]
      #bullet[#bold-tag[\[Story theme tag\]], #ex-tag, #ex-tag, #weakness-tag[\[weakness tag\]]]
      #bullet[#bold-tag[\[Story theme tag\]], #ex-tag, #ex-tag, #weakness-tag[\[weakness tag\]]]

      ==== \[Optional - Typical Recipes or Designs\]

      #bold-tag[\[Recipe Name\]] (ingredient 1, ingredient 2, ingredient 3) \[Description\] Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. #sparkle-badge() Effects #ex-status.
    ],
    theme-kit(
      might: "origin",
      power-title: [\[Power Tag A\]],
      power-tags: (
        [\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]],
        [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]],
      ),
      weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
      quest: [\[Quest\]],
      special: [#text(weight: weights.bold)[\[Theme Special\]:] \[Theme Special description\]],
    ),
  )
}

#pagebreak()

// --- Page 22: Thaumaturgical Art --------------------------------------------
// The same annotated two-column frame as page 21, but the card holds a
// constellation (a "tag star-map") instead of a power-tag list. The ornate
// filigree band and glowing stars are the real `Shepherds Crook Stars` art; the
// card frame, header banner, and separators are also extracted from the source
// (assets/), not redrawn. Entries are body paragraphs at the document spacing.
#{
  let ex-status = green-tag([status])
  let ex-tag = tag([\[tag\]])
  let bold-tag(body) = tag()[#text(weight: weights.bold)[#body]]
  let give = [#sparkle-badge() Give \[#ex-status, #ex-status…\]]
  // Entries are plain paragraphs: they inherit the document body spacing
  // (`par.spacing`), the same as any other paragraph on the page.
  let entry(lead, body) = [#lead \[Description\] #body]
  let checkbox = box(baseline: 15%, rect(
    width: 9pt, height: 9pt, radius: 1pt, stroke: 0.7pt + rgb("#9d8b6f"),
  ))
  let wtags = ([\[weakness tag\]], [\[weakness tag\]], [\[weakness tag\]], [\[weakness tag\]])
  let sep = align(center, image("/assets/separator.png", width: 52%))
  let short = [Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante.]
  let long-give = [Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. #give.]

  // The Thaumaturgical Art card, built from the extracted source assets. The card
  // has a FIXED height (the source frame's proportions), so the content sits at the
  // top and the frame extends below it with a bottom GAP -- NOT stretched to the
  // content (which left no gap). Width matches the source's ~234pt visible frame.
  let card-w = 234pt
  let border = 12pt
  // The "[MIGHT TYPE]" header banner runs the FULL width of the frame BORDER TO
  // BORDER (the source banner spans, and slightly overhangs, the frame's outer side
  // edges -- it IS the top border), sitting at the very top OVERLAPPING it. It is
  // NOT inset within the body like the rest of the content.
  let banner-w = card-w + 4pt
  let banner-h = banner-w * 61 / 480
  let banner = box(width: banner-w, height: banner-h, {
    place(top + left, image("/assets/banner-adventure.png", width: banner-w))
    place(center + horizon, text(
      font: fonts.body, weight: weights.semibold, size: 11pt, fill: colors.paper_warm, tracking: 0.16em,
    )[\[MIGHT TYPE\]])
    place(right + horizon, dx: -14pt, might-glyph("adventure", height: 15pt))
  })
  let card = context {
    let content = block(width: card-w - 34pt, {
      set align(center)
      set par(leading: 0.5em, justify: false)
      // The source marks tags with an InDesign underline of ABSOLUTE weight -- 9pt
      // centred 3pt above the baseline -- so the band is a fixed +7.5pt..-1.5pt at
      // every text size, not a cap-height band that would grow with this 19pt title.
      block(below: 0.3em, highlight(
        fill: colors.tag_yellow, extent: 1.5pt, top-edge: 7.5pt, bottom-edge: -1.5pt, radius: 0pt,
      )[#text(font: fonts.display, weight: weights.medium, style: "italic", size: 19pt, fill: colors.ink)[\[Main tag\]]])
      // The constellation's top star-glow rises up behind the Main tag (the source
      // overlaps them), and its bottom glow overlaps the weakness line -- so both
      // adjacent lines tuck into its transparent padding with negative gaps.
      v(-27pt)
      constellation(width: card-w + 27pt)
      block(above: -10pt, below: 0.5em, text(size: 11pt)[#weakness-line(wtags)])
      sep
      block(above: 0.4em, below: 0.4em, text(font: fonts.note, size: 12pt, fill: colors.deep_brown)[\[Quest\]])
      sep
      block(above: 0.5em, text(size: 11pt)[#checkbox #text(weight: weights.bold)[\[Theme Special\]:] #emph[\[Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.]])
    })
    // The banner sits at the very top, overlapping (and slightly rising above) the
    // frame's top border like the source; the body starts ~14pt below it.
    let content-top = banner-h + 16pt
    // FIXED card height (the source card aspect ~485/234): the content sits at the
    // top and the frame extends below it with a bottom gap, as in the source.
    let h = calc.max(card-w * 485 / 234, content-top + measure(content).height + border)
    box(width: card-w, height: h, {
      place(top + left, image("/assets/card-frame.png", width: card-w, height: h, fit: "stretch"))
      place(top + center, dy: -8pt, banner)
      place(top + center, dy: content-top, content)
    })
  }

  with-sidebar(
    side: right,
    aside-width: 241pt,
    gutter: 21pt,
    [
      #block(below: 0.2em, text(font: fonts.display, style: "italic", size: 14pt, fill: colors.mustard)[Thaumaturgical Art])

      === \[Art name\]

      \[Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue. Proin quis urna tincidunt, pellentesque velit in, blandit erat.

      #entry(bold-tag[\[Main tag\]], long-give)

      #entry(ex-tag, long-give)

      #entry(ex-tag, short)

      #entry(ex-tag, short)

      #entry(ex-tag, [Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec non augue id elit laoreet consequat. #give.])

      #entry(ex-tag, [Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec non augue id elit laoreet consequat. #give.])

      #entry(ex-tag, short)

      #entry(ex-tag, short)

      #entry(ex-tag, short)
    ],
    card,
  )
}

// --- Page 23: Challenge (bestiary stat block) -------------------------------
// The reusable `challenge()` block: an art banner, a centred title + role, and
// a data-driven two-column body -- limits with numbered shields, tags, statuses
// and aspects, special features and torch-marked secrets on the left; ACTION
// threats with skull-diamond consequences on the right. The torch, countdown
// and shield are the extracted source icons. This page takes the tighter
// challenge-sheet margins so the art sits high, matching the reference.
#page(margin: (x: 1.25cm, top: 1.4cm, bottom: 2.4cm))[
  #challenge(
    name: [Challenge Name],
    role: [Challenge Role],
    difficulty: 3,
    art: auto,
    description: [\[Challenge Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est.],
    limits: (1, 2),
    countdown: [\[Count down Limit\]],
    tags: ([Tag],),
    statuses: ([Status],),
    aspects: (
      ("adventure", [\[Adventure aspect\]]),
      ("greatness", [\[Greatness aspect\]]),
    ),
    features: (
      ([\[SPECIAL FEATURE\]], [\[Special feature description\]]),
    ),
    secrets: (
      ([\[Secret name\]], [\[Secret description\]]),
    ),
    threats: (
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
    ),
  )
]

// --- Page 24: Challenge (no art) + Challenge Add-on -------------------------
// Two art-less challenges stacked with a beige divider. Same challenge() as
// page 23 but art: none -- which drops the art frame and moves the description
// to a full-width intro. `difficulty` is the configurable cross count after the
// name; the add-on variant (add-on: true) shows "+ <crosses>" and omits secrets.
#let _p24-threats = (
  ([\[Threat\] Lorem ipsum dolor sit amet.],
    ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
     [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
  ([\[Threat\] Lorem ipsum dolor sit amet.],
    ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
     [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
  ([\[Threat\] Lorem ipsum dolor sit amet.],
    ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
     [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
)
#let _p24-desc = [\[Challenge Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.]
#page(margin: (x: 1.75cm, top: 1.9cm, bottom: 2.4cm))[
  #challenge(
    name: [Challenge Name],
    role: [Challenge Role],
    difficulty: 3,
    description: _p24-desc,
    limits: (1, 2),
    countdown: [\[Count down Limit\]],
    tags: ([Tag],),
    statuses: ([Status],),
    aspects: (("adventure", [\[Adventure aspect\]]), ("greatness", [\[Greatness aspect\]])),
    features: (([\[SPECIAL FEATURE\]], [\[Special feature description\]]),),
    secrets: (([\[Secret name\]], [\[Secret description\]]),),
    threats: _p24-threats,
  )

  #block(above: 8pt, below: 10pt, image("/assets/icons/challenge-divider.png", width: 100%))

  #challenge(
    name: [Challenge Add-on],
    role: [Challenge Role],
    difficulty: 1,
    add-on: true,
    description: _p24-desc,
    limits: (1, 2),
    countdown: [\[Count down Limit\]],
    tags: ([Tag],),
    statuses: ([Status],),
    aspects: (("adventure", [\[Adventure aspect\]]), ("greatness", [\[Greatness aspect\]])),
    features: (([\[SPECIAL FEATURE\]], [\[Special feature description\]]),),
    threats: _p24-threats,
  )
]

// --- Page 25: Journey (full-bleed landscape banner + stat section) ----------
// Journey pages use the darker inverted-brown parchment (`journey-paper.jpg`).
// `transition-art` applies the source's smooth bottom gradient-feather mask to the ordinary
// landscape at compile time, so it dissolves into the dark page. Swap the art path freely;
// the user illustration itself contains no fade.
#journey(
  eyebrow: [Journey \[Occasion/Landscape/Undertaking\]],
  title: [\[Journey Title\]],
  description: [\[Journey Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat.],
  art: transition-art(path("/assets/Sorrowful Swamp alt.png"), preset: art-transitions.journey),
  paper-image: image("/assets/journey-paper.jpg", width: 100%, height: 100%, fit: "cover"),
  tags: ([\[Tag \#1\]], [\[Tag \#2\]], [\[Tag \#3\]], [\[Tag \#4\]], [\[Tag \#5\]]),
  consequences: ([\[Consequence \#1\]], [\[Consequence \#2\]], [\[Consequence \#3\]]),
)

// --- Page 26: Vignettes (2x3 grid of torn-paper cards on the dark parchment) -
// Journey vignettes -- each card reuses `vignette()` for the name/description
// and `icon("consequence")` for the skull bullets. The card texture and the
// dark page parchment are extracted assets (vignette-card.png, journey-paper.jpg).
#vignette-page(
  range(6).map(_ => vignette-card()),
  paper-image: image("/assets/journey-paper.jpg", width: 100%, height: 100%, fit: "cover"),
)

// --- Page 27: Adventure section opener (chapter template + drop-cap lede) ----
// The SAME chapter-opener template as page 5 (`art-page(side: top)` + centred `= H1`
// title + `dropcap` lede + body); only the title text and the illustration differ. The
// art is the official "Ritual" scene, passed raw through the same `transition-art`
// compositor as every other art-to-page dissolve.
#art-page(
  art: transition-art(path("/assets/Ritual scene.png"), preset: art-transitions.opener_ritual),
  side: top,
  amount: 505pt,
)[
  #align(center, block(width: 380pt, {
    set align(left)
    show heading.where(level: 1): set align(center)
    [= \[Adventure Title\]]
    dropcap("Highlight, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue, eget posuere urna pretium.")
    [
      Basic text, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut
      ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.
      Donec non augue id elit laoreet consequat.
    ]
  }))
]

// --- Page 28: Adventure "Background" (two-column: main body + sidebars) ------
// A composition, no new function -- headings (H2/H3/H4), a `lede` teaser, body
// text and a bullet list in the main column; `aside-note` handwritten sidebars
// in the aside. KEY DETAIL: "solo gated" headers are marked by the torch
// `icon("secret-torch")` placed INSIDE the heading body, so its `em`-based size
// scales with the header automatically -- small on the 12pt H4, larger on the
// 18pt H3 and the 20pt sidebar title.
#with-sidebar(
  aside-width: 168pt,
  gutter: 16pt,
  [
    == Background

    #lede[\[Teaser styled as lede.\] Lorem ipsum dolor sit amet, consectetur
    adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae
    dictum erat fermentum sed. Donec non augue id elit laoreet consequat.]

    \[Background and overview of the adventure. Include the history and important
    NPCs or locations.\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
    Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
    felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus
    eu ante pharetra tincidunt.

    ==== \[Background Section - Title\]

    \[Background section content, 2-4 paragraphs\] Lorem ipsum dolor sit amet,
    consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo
    volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
    Curabitur consectetur metus eu ante pharetra tincidunt.

    ==== #icon("secret-torch") \[Solo Gated, Background Section - Title\]

    \[Background section content, 2-4 paragraphs\] Lorem ipsum dolor sit amet,
    consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo
    volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
    Curabitur consectetur metus eu ante pharetra tincidunt.

    === #icon("secret-torch") Synopsis

    \[Synopsis of the adventure, 2-4 paragraphs\] Lorem ipsum dolor sit amet,
    consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo
    volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
    Curabitur consectetur metus eu ante pharetra tincidunt. Quisque hendrerit
    neque rhoncus lectus auctor scelerisque. Nunc laoreet egestas magna, ut
    gravida massa volutpat nec. Vivamus a aliquet elit, at semper metus. Nulla
    ligula urna, venenatis et est non, eleifend volutpat turpis.

    // "Hooks" is a full-width H3 title, so the reference omits the trailing rule
    // (it only fits after a short title like "Synopsis"). Render it as the H3
    // face without the rule via `entry-title`.
    #entry-title[Hooks: How Are The Heroes Involved?]

    The Heroes of your Fellowship -- if they are already united in a Fellowship
    -- may have different backgrounds and different motivations to become
    embroiled in this adventure. They may be:

    - \[Hook \#1\]
    - \[Hook \#2\]
    - \[Hook \#3\]
    - \[Hook \#4\]
    - \[Hook \#5\]
  ],
  [
    #aside-note(width: 145pt, title: [\[Sidebar Title\]])[
      \[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
      elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus
      ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur
      metus eu ante pharetra tincidunt.
    ]

    #aside-note(
      width: 145pt,
      title: [#icon("secret-torch", size: 1.1em) \[Solo Gated Sidebar Title\]],
    )[
      \[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
      elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus
      ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur
      metus eu ante pharetra tincidunt.
    ]
  ],
)

#pagebreak()

// --- Page 29: Scene (two-column: narration box + scene body + sidebar) -------
// Like page 28, with the NARRATION BOX -- an aged framed-parchment note
// (`narration-box.png`, extracted from the PDF) holding Kalam read-aloud text.
#with-sidebar(
  aside-width: 152pt,
  gutter: 10pt,
  [
    == \[Scene 1\]

    #lede[\[SUBTITLE\]]

    #narration[\[Narration Box, 1-2 paragraphs\] Lorem ipsum dolor sit amet,
    consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo
    volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
    Curabitur consectetur metus eu ante pharetra tincidunt. Quisque hendrerit
    neque rhoncus lectus auctor scelerisque. Nunc laoreet egestas magna, ut
    gravida massa volutpat nec. Vivamus a aliquet elit, at semper metus. Nulla
    ligula urna, venenatis et est non, eleifend volutpat turpis.]

    \[Scene Description, 2-4 paragraphs\] Lorem ipsum dolor sit amet, consectetur
    adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a.
    Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt. Curabitur
    consectetur metus eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus
    lectus auctor scelerisque.

    ==== Tags in this Scene

    \[Describe elements in the scene that are tags\] Lorem ipsum #tag[dolor] sit
    amet, consectetur adipiscing #tag[elit].

    === The Challenges

    - \[Challenge 1\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.
    - \[Challenge 2\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.
    - \[Challenge 3\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.

    === \[Scene Subheader\]

    \[Describe an element of the scene, 1-3 paragraphs, or divide into subsections
    with Heading 4\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
    Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
    felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu
    ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
    scelerisque.

    Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus a aliquet
    elit, at semper metus. Nulla ligula urna, venenatis et est non, eleifend
    turpis laoreet egestas magna, ut gravida massa volutpat nec. Vivamus a aliquet
    elit, at semper metus.
  ],
  [
    #aside-note(width: 140pt, title: [\[Sidebar Title\]])[
      \[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
      elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus
      ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur
      metus eu ante pharetra tincidunt.
    ]
  ],
)

#pagebreak()

// --- Page 30: Scene, continued (balanced two-column scene text) --------------
// A composition: `columns(2)` flows the scene subheaders (H3 + rule), subsections
// (H4), and body across two columns. The H3 rule auto-shrinks to fit the narrow
// columns. One subsection shows a mustard cross-reference (`gold-brown` text).
#columns(2, gutter: 16pt)[
  === \[Scene Subheader\]

  \[Describe an element of the scene, 1-3 paragraphs, or divide into subsections
  with Heading 4\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
  felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu
  ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
  scelerisque. Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus
  a aliquet elit, at semper metus.

  ==== \[Subsection\]

  \[Subsection paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
  elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex
  ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus
  eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
  scelerisque. Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus
  a aliquet elit, at semper metus. Nulla ligula urna, venenatis et est non,
  eleifend volutpat.

  ==== \[Subsection\]

  \[Subsection paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
  elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex
  ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus
  eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
  scelerisque. Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus
  a aliquet elit, at semper metus.

  === \[Scene Subheader\]

  \[Describe an element of the scene, 1-3 paragraphs, or divide into subsections
  with Heading 4\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
  felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu
  ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
  scelerisque. Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus
  a aliquet elit, at semper metus. Nulla ligula urna, venenatis et est non,
  eleifend volutpat.

  ==== \[Subsection\]

  \[Subsection paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
  elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex
  ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus
  eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor
  scelerisque. Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus
  a aliquet elit, at semper metus. Nulla ligula urna, venenatis et est non,
  eleifend volutpat.

  ==== \[Subsection\]

  \[Subsection paragraph\] #text(fill: colors.gold_brown)[Lorem ipsum dolor sit amet,
  conse]ctetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo
  volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
  Curabitur consectetur metus eu ante pharetra tincidunt. Quisque hendrerit neque
  rhoncus lectus auctor scelerisque. Nunc laoreet egestas magna, ut gravida massa
  volutpat nec. Vivamus a aliquet elit, at semper metus. Nulla ligula urna,
  venenatis et est non, eleifend volutpat.

  === Scene Aftermath

  \[Description of the aftermath of the scene, including rewards and
  consequences\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a.
]

#pagebreak()

// --- Page 31: Challenge + Vignette (art-less challenge stat block over a card)
// The top half is the SAME `challenge()` as pages 23/24 with `art: none` -- name
// + difficulty crosses, role, a centred description and the two-column body
// (limits, tags/statuses/aspects incl. the "origin" leaf, special features on the
// left; ACTION threats + skull consequences on the right). The `challenge-divider`
// torn rule splits the page, and the bottom half is a `vignette-panel`: the
// extracted `challenge-card.png` parchment with the vignette name/description on
// the left and a skull-bulleted CONSEQUENCES list on the right.
#page(margin: (x: 1.85cm, top: 2.2cm, bottom: 2.4cm))[
  #challenge(
    name: [\[Challenge Name\]],
    role: [Challenge Role],
    difficulty: 3,
    description: [\[Challenge Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed.],
    limits: (1, 2),
    countdown: [\[Count down Limit\]],
    tags: ([Tag],),
    statuses: ([Status],),
    aspects: (
      ("origin", [\[Origin tag\]]),
      ("adventure", [\[Adventure aspect\]]),
      ("greatness", [\[Greatness aspect\]]),
    ),
    features: (
      ([\[SPECIAL FEATURE\]], [\[Special feature description\]]),
    ),
    threats: (
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
      ([\[Threat\] Lorem ipsum dolor sit amet.],
        ([\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
         [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.])),
    ),
  )

  #block(above: 13pt, below: 11pt, image("/assets/icons/challenge-divider.png", width: 100%))

  #vignette-panel(
    name: [\[Vignette Name\]],
    description: [\[Vignette Description\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. Ut nec dolor scelerisque, venenatis tortor eget, molestie nulla. Pellentesque at urna libero. Sed feugiat massa enim, sit amet auctor nisl viverra vitae. Mauris viverra euismod pharetra. Mauris mattis mauris ut mi sagittis rhoncus.

    Ut tincidunt massa eu condimentum ultricies. Fusce scelerisque tellus lacus, ut porttitor eros ullamcorper quis.],
    consequences: (
      [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
      [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
      [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
      [\[Consequence\] Lorem ipsum dolor sit amet, consectetur adipiscing.],
    ),
  )
]

#pagebreak()

// --- Page 32: Scene (narration box above the split; sidebar aligns with body) -
// The SAME Scene elements as page 29, but the narration box spans the main column
// ABOVE the two-column `with-sidebar` split, so the handwritten sidebar lines up
// with the SCENE DESCRIPTION rather than the narration box (page 29's layout).
== \[Scene 2\]

#lede[\[SUBTITLE\]]

// The narration box matches the reference: the 321pt Kalam text with the parchment
// bleeding 18pt left / 5pt right (box x42->386), aligned like the reference and
// clearing the sidebar column.
#move(dx: 9pt, block(width: 321pt, narration[\[Narration Box, 1-2 paragraphs\] Lorem ipsum dolor
sit amet, consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo
justo volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt.
Curabitur consectetur metus eu ante pharetra tincidunt. Quisque hendrerit neque
rhoncus lectus auctor scelerisque. Nunc laoreet egestas magna, ut gravida massa
volutpat nec. Vivamus a aliquet elit, at semper metus. Nulla ligula urna,
venenatis et est non, eleifend volutpat turpis.]))

#with-sidebar(
  aside-width: 174pt,
  gutter: 3pt,
  [
    // The scene description sits a little below the sidebar title (the reference
    // offsets the body ~10pt so the CaveatBrush title rides above the first line).
    #v(9pt, weak: false)
    \[Scene Description, 2-4 paragraphs\] Lorem ipsum dolor sit amet, consectetur
    adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut
    rhoncus ex ut felis condimentum, eu euismod libero tincidunt. Curabitur
    consectetur metus eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus
    lectus auctor scelerisque.

    ==== Tags in this Scene

    \[Describe elements in the scene that are tags\] Lorem ipsum #tag[dolor] sit
    amet, consectetur adipiscing #tag[elit].

    === The Challenges

    - \[Challenge 1\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.
    - \[Challenge 2\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.
    - \[Challenge 3\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.

    === \[Scene Subheader\]

    \[Describe an element of the scene, 1-3 paragraphs, or divide into subsections
    with Heading 4\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
    Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
    felis condimentum, eu euismod libero tincidunt. Curabitur consectetur.

    === Scene Aftermath

    \[Description of the aftermath of the scene, including rewards and
    consequences\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
    Phasellus aliquet nulla enim, ac commodo justo volutpat a.
  ],
  [
    #aside-note(width: 148pt, title: [\[Sidebar Title\]])[
      \[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing
      elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus
      ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur
      metus eu ante pharetra tincidunt.
    ]
  ],
)

#pagebreak()

// --- Page 33: Scene (balanced TWO-COLUMN scene with a tall narration box) -----
// A `columns(2)` composition (like page 30): the left column carries the scene
// title, subtitle, a TALL 2-paragraph narration box, scene description, tags and
// challenges; the right column carries a scene subheader/subsection, the scene
// aftermath, and the adventure "THE AFTERMATH" (H2) with its summary questions.
#columns(2, gutter: 20pt)[
  // The source's left threaded frame begins 3.34pt below this page's default flow.
  #v(3.34pt, weak: false)

  == \[Scene 3\]

  #v(9.35pt, weak: false)

  #lede[\[SUBTITLE\]]

  #v(-5.94pt, weak: false)

  // The tall 2-paragraph narration uses the 4-piece parchment (narration-box-tall);
  // the text fills the column and the box bleeds 16pt left / 13pt right (into the
  // margin and gutter), matching the reference (box x35->311, text x51->298).
  #narration(bg: "/assets/narration-box-tall.png", bleed-l: 16pt, bleed-r: 13pt, leading: 0.415em)[\[Narration Box, 1-2 paragraphs\] Lorem ipsum dolor sit amet,
  consectetur adipiscing elit. Ut nec dolor scelerisque, venenatis tortor eget,
  molestie nulla. Pellentesque at urna libero. Sed feugiat massa enim, sit amet
  auctor nisl viverra vitae. Mauris viverra euismod pharetra. Mauris mattis mauris
  ut mi sagittis rhoncus.

  Ut tincidunt massa eu condimentum ultricies. Fusce scelerisque tellus lacus, ut
  porttitor eros ullamcorper quis. Maecenas accumsan lacus nunc, vitae lobortis
  nunc accumsan at. Integer auctor, ligula et varius maximus, magna nisl tincidunt
  nulla, ac imperdiet justo turpis tincidunt nisl.]

  #v(3.24pt, weak: false)

  \[Scene Description, 2-4 paragraphs\] Lorem ipsum dolor sit amet, consectetur
  adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut
  rhoncus ex ut felis condimentum, eu euismod libero tincidunt. Curabitur
  consectetur metus eu ante pharetra tincidunt. Quisque hendrerit neque rhoncus
  lectus auctor scelerisque.

  ==== Tags in this Scene

  \[Describe elements in the scene that are tags\] Lorem ipsum #tag[dolor] sit
  amet, consectetur adipiscing #tag[elit].

  #v(5.669pt, weak: false)

  === The Challenges

  #list(
    marker: text(fill: colors.ink)[•], indent: 0pt, body-indent: 4.724pt, spacing: 11.3pt,
    [\[Challenge 1\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
    [\[Challenge 2\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
    [\[Challenge 3\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
  )

  // InDesign threads one story through two fixed 245pt text frames. Paragraph 10
  // (`[Scene Subheader]`) starts the second frame, whose top is 10pt below the first.
  #colbreak()
  #v(10pt)

  === \[Scene Subheader\]

  #v(2.835pt, weak: false)

  \[Describe an element of the scene, 1-3 paragraphs, or divide into subsections
  with Heading 4\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut
  felis condimentum, eu euismod

  ==== \[Subsection\]

  \[Subsection paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut felis
  condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu ante
  pharetra tincidunt. Quisque hendrerit neque rhoncus lectus auctor scelerisque.
  Nunc laoreet egestas magna, ut gravida massa volutpat nec. Vivamus a aliquet
  elit, at semper metus. Nulla ligula urna, venenatis et est non, eleifend volutpat.

  #v(5.669pt, weak: false)

  === Scene Aftermath

  #v(2.835pt, weak: false)

  \[Description of the aftermath of the scene, including rewards and consequences\].
  Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus aliquet nulla
  enim, ac commodo justo volutpat a.

  == THE AFTERMATH

  #v(10.67pt, weak: false)

  \[Description of the aftermath of the adventure, including rewards and
  consequences\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
  Phasellus aliquet nulla enim, ac commodo justo volutpat a.

  Take a moment to sum up the adventure and take stock of all that happened.

  #v(-2.835pt, weak: false)

  #list(
    marker: text(fill: colors.ink)[•], indent: 0pt, body-indent: 4.724pt, spacing: 11.3pt,
    [\[Aftermath question\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
    [\[Aftermath question\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
    [\[Aftermath question\]. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
      Phasellus aliquet nulla enim, ac commodo justo volutpat a.],
  )
]

#pagebreak()

// --- Page 34: Alternative Adventure Title (dark full-page opener + central art)
// A dark full-bleed chapter opener. The central amulet illustration + dark
// watercolor background are rendered to `alt-title-bg.jpg` (reference text
// stripped); the blackletter title, the dropcap "Highlight" lede and the body are
// overlaid in Beige 3 (light-on-dark), with a white running footer.
#page(
  fill: rgb("#2b2620"),
  background: place(top + left, image("/assets/alt-title-bg.jpg", width: 100%, height: 100%, fit: "cover")),
  footer: book-footer(rule: true, fill: white),
)[
  #place(top + center, dy: 397pt, block(width: 380pt, {
    set align(center)
    block(below: 23pt, themebook-title([\[Alternative Adventure Title\]], fill: colors.panel_light, size: 55pt))
    set align(left)
    dropcap(
      "Highlight, Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.",
      cap-fill: rgb("#a13e29"),
      fill: colors.panel_light,
    )
    text(font: fonts.body, size: 11.5pt, fill: colors.panel_light)[Basic text, Lorem ipsum
    dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare
    pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet
    consequat.]
  }))
]

#pagebreak()

// --- Page 35: Location (centred blackletter title + flourish; LEFT skewed sidebar
// + origin theme card; RIGHT dropcap intro, "Outstanding Features" H3, KEY WORD
// entries). The twist vs pages 6/28/29: the handwritten sidebar is in the LEFT
// column, so its rule sits on the RIGHT and the text is right-aligned
// (aside-note side: left). The shear is the SAME -5deg the right sidebars use --
// only the alignment flips.
#[
  #set align(center)
  #themebook-title([Location Name], size: 53pt, top-edge: "bounds")
  // Flourish underline, pulled up to overlap the title like the source. In-flow
  // (a zero-height block clips the placed image), with a negative v after so it
  // adds little net vertical space.
  #v(-14pt)
  #move(dx: 5pt, image("/assets/location-flourish.png", width: 340pt))
  #v(-4pt)
  #block(width: 335pt, below: 14.1pt, lede([\[Teaser styled as lede.\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est.]))
  #text(size: 11.5pt)[#tag[tag 1], #tag[tag 2], #tag[tag 3], #tag[tag 4]]
]

#with-sidebar(
  side: left,
  aside-width: 163pt,
  gutter: 9pt,
  {
    // RIGHT column -- the location description.
    dropcap("SLorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.", lines: 4, size: 11.5pt, font: fonts.body, weight: "regular", leading: 5pt, cap-size: 66pt, cap-weight: "regular", cap-dy: 1pt, gap: 1pt)
    [=== Outstanding Features]
    for _ in range(5) [
      #key-word[Key Word:] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.

    ]
  },
  {
    // LEFT column -- handwritten note (right-aligned, sheared) + origin theme card.
    aside-note(side: left, width: 143pt)[\[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu ante pharetra tincidunt.]
    v(-8pt)
    theme-kit(
      might: "origin",
      power-title: [\[Power Tag A\]],
      power-tags: ([\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]], [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]]),
      weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
      quest: [\[Quest\]],
      special: [*\[Theme Special\]:* \[Theme Special description\]],
      frame: "/assets/theme-frame-origin.png",
      bleed-l: 10pt,
      bleed-r: 0pt,
    )
  },
)

#pagebreak()

// --- Page 36: Location details -- two parallel columns of KEY WORD entries under
// Adventure-Red H3 headings ("Notable Residents" / "Rumors & Tales"). Just text,
// reusing the `=== ` H3 (with its trailing rule) + the `key-word` lead-in.
// `columns(2, gutter: 20pt)` puts the right column at x316 like the source; a
// `colbreak()` splits the two independent sections.
#v(10pt) // Typst suppresses the first H3's above-spacing at the column top; the
         // source keeps it, so the headings sit ~10pt below the margin.
#let _kw(body) = [#key-word[Key Word:] #body]
#let _kw-plain = _kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.]
#columns(2, gutter: 20pt)[
  === Notable Residents

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus #tag[ornare] pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit _laoreet_ consequat. Quisque in urna in lorem posuere semper non ac augue.]

  #_kw-plain

  #_kw-plain

  #_kw-plain

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit #tag[laoreet consequat]. Quisque in urna in lorem posuere semper non ac augue. making her a popular guest.]

  #colbreak()
  === Rumors & Tales

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus #tag[ornare] pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit _laoreet_ consequat. Quisque in urna in lorem posuere semper non ac augue.]

  #_kw-plain

  #_kw-plain

  #_kw-plain

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit #tag[laoreet] consequat. Quisque in urna in lorem posuere semper non ac augue.]
]

#pagebreak()

// --- Page 37: Location with a full-bleed banner -- reuses page-35 pieces (the
// blackletter title + flourish, the "S" dropcap, the origin theme card) laid over
// a top banner. The raw market scene is dissolved through the location transition preset.
// Overlaid on the banner: the Beige title, the
// (dark) flourish, a white lede and yellow tags. Below: a right-sidebar split --
// the main body (dropcap intro + "Outstanding Features" H3 + KEY WORD entries) on
// the LEFT, the origin theme card (bleeding right) on the RIGHT.
#{
  // The shared compositor applies the source art feather + torn-band mask at compile time and
  // adds the extracted ink spray detail. The raw illustration remains replaceable.
  place(top + left, dx: -1.8cm, dy: -2cm, transition-art(path("/assets/Location scene.png"), preset: art-transitions.location))
  // Title + flourish + white lede + yellow tags, overlaid on the banner.
  place(top + center, dy: 190pt, block(width: 490pt, {
    set align(center)
    themebook-title([Location Name], fill: colors.beige, size: 53pt, top-edge: "bounds")
    v(-14pt)
    move(dx: 5pt, image("/assets/location-flourish-light.png", width: 340pt))
    v(-4pt)
    block(width: 480pt, below: 14.1pt, lede([The largest Dale, crowned with the Dales' only town; farming and trade in this bountiful breadbasket and tacit heart of the Dales rival all others], fill: white))
    // Deeper gold marker (tag-yellow-dark #af966a) so the white tag text reads on
    // the dark banner -- the light-parchment tag-yellow #e7d182 is too pale for white.
    let dtag(b) = tag(b, fill: colors.tag_yellow_dark)
    text(size: 11.5pt, fill: white)[#dtag[hub of trade and culture], #dtag[Gwyrdolan stonemasonry], #dtag[strong Red Marshals presence], #dtag[breadbasket region]]
  }))
  // Reserve the banner's flow space; the body starts below it.
  v(359pt)
  with-sidebar(side: right, aside-width: 165pt, gutter: 10pt, {
    dropcap("SLorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.", lines: 4, size: 11.5pt, font: fonts.body, weight: "regular", leading: 5pt, cap-size: 66pt, cap-weight: "regular", cap-dy: 1pt, gap: 1pt, cap-hang: 5pt)
    [=== Outstanding Features]
    [#key-word[Key Word:] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus _ornare_ pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit _laoreet_ consequat. Quisque in urna in lorem posuere semper non ac augue.]
    for _ in range(3) [
      #key-word[Key Word:] Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.

    ]
  }, {
    theme-kit(
      might: "origin",
      power-title: [\[Power Tag A\]],
      power-tags: ([\[Power Tag B\]], [\[Power Tag C\]], [\[Power Tag D\]], [\[Power Tag E\]], [\[Power Tag F\]], [\[Power Tag G\]], [\[Power Tag H\]], [\[Power Tag I\]], [\[Power Tag J\]]),
      weakness-tags: ([\[Weakness Tag A\]], [\[Weakness Tag B\]], [\[Weakness Tag C\]], [\[Weakness Tag D\]]),
      quest: [\[Quest\]],
      special: [*\[Theme Special\]:* \[Theme Special description\]],
      frame: "/assets/theme-frame-origin.png",
      bleed-r: 8pt,
    )
  })
}

#pagebreak()

// --- Page 38: Location details (continued) -- the SAME two-column KEY WORD layout
// as page 36 ("Notable Residents" / "Rumors & Tales", 5 entries each), PLUS a
// handwritten note at the bottom of the LEFT column. The interesting part: the note
// reuses `aside-note` but HORIZONTAL (angle: 0deg) -- it sits IN the body column,
// not a sheared floating frame, so the Caveat text is upright while the left brush
// rule + style stay identical to the p28/29/35 sidebars.
#v(10pt) // Typst suppresses the first H3's above-spacing at the column top.
#let _kw(body) = [#key-word[Key Word:] #body]
#let _kw-accented = _kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus #tag[ornare] pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit #green-tag[laoreet] consequat. Quisque in urna in lorem posuere semper non ac augue.]
#let _kw-plain = _kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit laoreet consequat. Quisque in urna in lorem posuere semper non ac augue.]
#columns(2, gutter: 20pt)[
  === Notable Residents

  #_kw-accented

  #_kw-plain

  #_kw-plain

  #_kw-plain

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit #tag[laoreet consequat]. Quisque in urna in lorem posuere semper non ac augue. making her a popular guest.]

  // Handwritten note IN the body column: horizontal (not sheared), left brush rule.
  #aside-note(angle: 0deg, inset: 9pt, width: 205pt)[\[Sidebar paragraph\] Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus aliquet nulla enim, ac commodo justo volutpat a. Ut rhoncus ex ut felis condimentum, eu euismod libero tincidunt. Curabitur consectetur metus eu ante pharetra tincidunt.]

  #colbreak()
  === Rumors & Tales

  #_kw-accented

  #_kw-plain

  #_kw-plain

  #_kw-plain

  #_kw[Lorem ipsum dolor sit amet, consectetur adipiscing elit. In ut ultrices est. Phasellus ornare pretium ante, vitae dictum erat fermentum sed. Donec non augue id elit #tag[laoreet consequat]. Quisque in urna in lorem posuere semper non ac augue.]
]

// --- Page 39: Premade Profile Oracle -- a configurable d66 random-generator TABLE.
// The table is wider than the normal text block, so this page uses tighter margins.
// Built from the reusable `oracle()` + `d6-list()`; every body here is placeholder
// "Lorem ipsum" so a local `dl(..labels)` shortcut fills that in.
#page(margin: (x: 24pt, top: 26pt, bottom: 2.4cm), footer: book-footer())[
  // Title aligns with the first column's text (the header bar bleeds ~11pt further
  // left); the width caps the trailing rule to the short flourish the source uses.
  #pad(left: 11pt, block(width: 265pt)[=== Premade Profile Oracle])
  #v(3pt)
  #let L = [Lorem ipsum]
  #let dl(..labels) = d6-list(..labels.pos().map(l => (l, L)))
  #oracle(
    widths: (65pt, 159pt, 143pt, 157pt),
    columns: (
      [Challenge Category],
      [Creatures: Monsters, Beasts, or Strange Beings],
      [Persons & People],
      [Places & Events],
    ),
    rows: (
      ("11-14", L, dl("1-2", "3-4", "5-6"), dl("1", "2", "3", "4", "5", "6"), dl("1", "2", "3", "4", "5", "6")),
      ("15-22", L, dl("1", "2", "3", "4", "5", "6"), dl("1", "2-3", "4-5", "6"), dl("1", "2", "3-4", "5", "6")),
      ("23-26", L, dl("1-2", "3-4", "5", "6"), dl("1", "2-3", "4", "5", "6"), dl("1-4", "5", "6")),
      ("31-34", L, dl("1", "2", "3", "4", "5", "6"), dl("1", "2", "3", "4", "5", "6"), dl("1", "2", "3", "4", "5-6")),
      ("35-42", L, dl("1", "2", "3", "4", "5-6"), dl("1-2", "3", "4", "5", "6"), dl("1-2", "3", "4", "5-6")),
      ("43-46", L, dl("1-2", "3", "4", "5", "6"), dl("1-3", "4-6"), dl("1-2", "3-4", "5-6")),
      ("51-54", L, dl("1", "2", "3", "4", "5", "6"), dl("1-2", "3", "4", "5", "6"), dl("1", "2", "3-4", "5-6")),
      ("55-56", L, dl("1", "2", "3", "4", "5", "6"), dl("1", "2", "3", "4-5", "6"), dl("1-2", "3", "4-6")),
      ("61-63", L, dl("1-2", "3", "4", "5", "6"), dl("1-2", "3", "4", "5", "6"), dl("1", "2", "3-6")),
      ("64-66", [*Roll again twice*], [*Roll again twice*], [*Roll again twice*], [*Roll d6. Make a Journey out of that many Vignettes.*]),
    ),
  )
]

// --- Pages 40-41: Incorporating art -- a title + one feathered illustration that dissolves
// into the parchment, placed with the shared `art-page`. Page 40 = art on the RIGHT with its
// LEFT edge feathered; the short title overlays the faded edge (no reserved column, so
// `amount` is just the normal margin). Page 41 = a full-width band across the TOP feathered on
// its BOTTOM edge; a big `amount` (top strip) drops the title low, over the faded lower edge.
#art-page(
  art: transition-art(path("/assets/Incorporating side scene.png"), preset: art-transitions.incorporating_left),
  side: right,
  amount: 1.8cm,
  top-margin: 1.5cm,
)[
  === Incorporating art
]

#art-page(
  art: transition-art(path("/assets/Incorporating top scene.png"), preset: art-transitions.incorporating_top),
  side: top,
  amount: 13.9cm,
)[
  === Incorporating art
]
