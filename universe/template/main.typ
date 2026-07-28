// SPDX-License-Identifier: MIT-0
// Portable starter for the unofficial Legend in the Mist community template.
#import "@preview/soulguard-litm:0.1.0": *

#show: litm-book.with(
  title: "My Adventure",
  running: "My Adventure",
  assets: portable-assets,
  typography: portable-fonts,
)

= Chapter Title

#dropcap("Open with a strong hook. This highlighted introduction establishes the scene before the regular body text begins.")

Write your body text normally. Mark important fictional details with tags: a
hero with #power-tag[sharp instincts] and #green-tag[loyal hound], haunted by a
#weakness-tag[fear of fire] and now #status("shaken", tier: 2).

== A Section

=== A Subsection

#sidebar(title: [Designer Note])[
  Use sidebars for optional rules and table-facing advice.
]

#narration[
  Read-aloud narration goes in a framed box like this.
]
