// Asset-free source for docs/preview.png.
// Regenerate from the repository root with:
//   typst compile --root . --font-path fonts docs/preview.typ docs/preview.png --ppi 100

#import "../lib.typ": *

#show: litm-book.with(
  title: "Sample Adventure",
  running: "Sample Adventure",
  paper-fill: colors.paper,
)

// Avoid the extracted footer brush so this preview needs only source and OFL fonts.
#set page(footer: book-footer())

= Adventure Title

#dropcap("Highlight, open with the event that sets the adventure in motion and gives the heroes a reason to step into the unknown. Let its consequences point toward the choices ahead.")

Write body text normally. The road ahead is marked by #power-tag[half-heard songs]
and #green-tag[old promises], while every answer reveals another choice.

== Signs and Portents

#lede[Give each section a concise introduction that tells the reader what matters here.]

Use the regular body style for explanations, procedures, and examples. Paragraph
spacing remains visible without separating related thoughts too widely.

=== A Bargain Offered

Headings introduce a clear change of subject. Their rules and spacing are part of
the document style, so authors can concentrate on the text itself.

==== Questions at the Table

Use smaller headings for subdivisions that belong to the same discussion.

#sidebar(title: [Designer Note])[
  Sidebars hold optional rules, examples, and advice that should remain distinct
  from the main text.
]

#quote-note[Every path through the mist leaves a story behind.]