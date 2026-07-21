# Mistbound LitM

Create unofficial *Legend in the Mist* and *Cauldron of Mist* supplements with
portable page styles, tags, theme cards, challenges, sidebars, narration boxes,
and art transitions.

This distribution uses original portable SVG substitutes and fonts embedded in
Typst. It contains no official logos, illustrations, paper textures, game text,
or font files.

## Start a document

```sh
typst init @preview/mistbound-litm:0.1.0 my-adventure
cd my-adventure
typst compile main.typ
```

The initialized `main.typ` imports the exact package version:

```typ
#import "@preview/mistbound-litm:0.1.0": *

#show: litm-book.with(
  title: "My Adventure",
  assets: portable-assets,
  typography: portable-fonts,
)

= Chapter Title

#dropcap("Open with a strong hook before the regular body text begins.")
```

Portable typography prioritizes reliable compilation. Its metrics differ from
the preferred LitM fonts, so line wrapping and pagination can differ from the
full-fidelity workflow.

## Add your own art

Project-owned media should be passed as resolved Typst paths:

```typ
#let art = transition-art(
  path("assets/my-art.png"),
  preset: art-transitions.side_standard,
)

#art-page(art: art, side: left, amount: 214pt)[
  === A Section Beside Art
]
```

Only use artwork you have permission to distribute. For the clone-based
workflow with locally generated licensed assets and preferred fonts, see the
[project repository](https://github.com/VicenteCartas/litm-cauldron-typst).

## License and status

See `LICENSE` for the current source license. This is an unofficial community
tool and is not affiliated with or endorsed by Son of Oak Game Studio.
*Legend in the Mist* and related marks belong to their respective owners.
