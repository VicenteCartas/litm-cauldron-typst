#import "@preview/soulguard-litm:0.1.0": *
#import "smoke-config.typ": test-assets, test-fonts

#show: litm-book.with(
  title: "Provider Page Smoke",
  running: "Provider Page Smoke",
  assets: test-assets,
  typography: test-fonts,
)

#let test-art = path("assets/test-art.svg")

#journey(
  title: [Journey],
  description: [Provider-backed Journey page.],
  art: transition-art(test-art, preset: art-transitions.journey),
)

#vignette-page(range(6).map(_ => vignette-card(name: [Card])))

#let trope-sample = trope-card(
  desc: [Description],
  kits: (([Kit], [Reference]),),
  choose: (([Choice], [Reference]),),
  backpack: ([tag],),
)

#trope-page(
  art: transition-art(test-art, preset: art-transitions.trope),
  tropes: (trope-sample, trope-sample, trope-sample),
)

#title-page(title: "Title Page")
#cover-page(title: "Cover Page", central-art: test-art)
#chapter(title: [Chapter], background: test-art)

#let transitioned = transition-art(
  test-art,
  preset: art-transitions.side_standard,
)

#art-page(art: transitioned, side: left, amount: 214pt)[
  === Art Page
  Body beside project-owned art.
]
