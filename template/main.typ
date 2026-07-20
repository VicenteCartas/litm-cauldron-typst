// Quick-start for the Legend in the Mist — Cauldron of Mist Typst template.
//
// Compile from the project root with the bundled fonts, e.g.:
//   typst compile --root . --font-path fonts template/main.typ output/main.pdf
//
#import "../lib.typ": *
#import "../assets/full.typ": full-assets

#show: litm-book.with(
  title: "My Adventure",
  running: "My Adventure",
  assets: full-assets,
  typography: full-fonts,
  // The selected provider supplies the parchment and heading rules by default.
  // Pass paper-image: none to use the plain paper-fill fallback instead.
)

// Optional bleeding, edge-faded art on a page edge (supply your own image); art-page
// wraps the page content:
// #art-page(art: path("/assets/cover.png"), side: top, amount: 505pt)[ = Chapter Title ]

= Chapter Title

#dropcap("Open with a strong hook. This Highlight sets the scene in the larger display serif before the regular body text begins.")

Write your body text normally. Mark the fiction's moving parts with tags:
a hero with #power-tag[sharp instincts] and #green-tag[loyal hound], haunted by
a #weakness-tag[fear of fire] and now #status("shaken", tier: 2).

== A Section

=== A Subsection

#sidebar(title: [Designer Note])[
  Use sidebars for asides, optional rules, and table-facing advice.
]

#narration[
  Read-aloud narration goes in a box like this.
]
