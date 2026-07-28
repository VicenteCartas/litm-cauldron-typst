# Typst API

This is the author-facing API for the Legend in the Mist / Cauldron of Mist
Typst template.

The stable entrypoint is [`lib.typ`](lib.typ). Functions or variables that exist
only in `src/` are implementation details unless this document says otherwise.

## Import

From a file in the repository root:

```typ
#import "lib.typ": *
```

From `template/`, `examples/`, or another subdirectory, adjust the relative
path:

```typ
#import "../lib.typ": *
```

For the clone's preferred fonts, compile from the repository root with the
bundled font directory:

```sh
typst compile --root . --font-path fonts your-file.typ output/your-file.pdf
```

Portable mode needs neither a font path nor generated assets. The clone's full
mode requires `python scripts/setup-assets.py`; see
[assets/README.md](assets/README.md).

This release supports repository-relative imports from a clone. Universe source
metadata and a portable starter exist under `universe/`, but the package bundle
has not been generated or published yet.

## Package structure

Authors should import only `lib.typ`. The files under `src/` organize the
implementation by responsibility; they are not separate public entrypoints.

| File | Responsibility |
| --- | --- |
| [`lib.typ`](lib.typ) | Stable public facade. Explicitly exports the supported functions and token namespaces documented here. |
| [`src/assets.typ`](src/assets.typ) | Shared visual-asset provider schema, portable baseline, and scoped provider state. |
| [`src/document.typ`](src/document.typ) | Document-wide setup: Letter page, body defaults, heading hierarchy, running footer, paper state, and scoped heading-rule configuration. |
| [`src/elements.typ`](src/elements.typ) | Inline and paragraph-level semantics: tags, statuses, limits, icons, labels, ledes, drop caps, narration, quotes, and simple sidebars. |
| [`src/blocks.typ`](src/blocks.typ) | Larger compositions and page constructors: themes, challenges, journeys, tropes, cards, tables, transitions, and multi-column layouts. |
| [`src/colors.typ`](src/colors.typ) | Internal palette constants and the public `colors` namespace. |
| [`src/fonts.typ`](src/fonts.typ) | Portable and full typography profiles, scoped role helpers, and the public `fonts` and `weights` namespaces. |
| [`src/spacing.typ`](src/spacing.typ) | InDesign-derived spacing constants and the public `spacing` namespace. |
| [`template/main.typ`](template/main.typ) | Minimal starter document intended for authors to copy and edit. |
| [`examples/litm-templates.typ`](examples/litm-templates.typ) | Full implementation/reference showcase used to exercise and validate the API. |
| [`universe/`](universe) | Universe manifest, package README, absolute-import portable starter, and thumbnail source. |
| [`scripts/build-universe-package.py`](scripts/build-universe-package.py) | Deterministic `dist/universe/` builder and CI-style source comparison. |
| [`scripts/test-universe-package.py`](scripts/test-universe-package.py) | Complete clone/Universe release matrix using shared portable and full-provider smoke fixtures. |

This separation is useful when maintaining the package, but source-file
location is not part of the compatibility contract. A function may move between
`src/` files without changing its public API through `lib.typ`.

## API conventions

- **Content** arguments use Typst brackets: `body: [Text]` or `#function[Text]`.
- **Collections** are tuples: `([first], [second])`.
- **Records** are tuples with named fields: `(name: [Value], count: 2)`.
- Ordinary media parameters accept a Typst `path`, a path string, or prebuilt
  content unless noted otherwise. With a package import, construct project-owned
  files with `path("assets/...")` or pass `image(...)` content so package code
  can access them. Legacy strings remain supported for clone-relative imports,
  where the media operation and project root are shared. `transition-art` also
  accepts raw bytes and data URIs as documented in its section.
- Functions marked **page-owning** emit a complete page. Do not add a
  `pagebreak()` immediately before or after them.
- Closed options such as `might`, `side`, and `fit` reject unknown values with
  an error instead of silently choosing a fallback.
- Placeholder-heavy defaults are scaffolding for the reference showcase. Pass
  your own content in production documents.

## Recommended starting structure

```typ
#import "lib.typ": *
#import "assets/full.typ": full-assets

#show: litm-book.with(
  title: "My Adventure",
  running: "My Adventure",
  assets: full-assets,
  typography: full-fonts,
  paper-image: image(
    full-assets.papers.book,
    width: 100%,
    height: 100%,
    fit: "stretch",
  ),
  h2-rule-image: full-assets.rules.heading_h2,
)

= Adventure Title

#dropcap("Open with a strong hook that introduces the adventure before the regular body text begins.")

Write body text normally.
```

## Document setup

### `litm-book`

Applies the Letter page, margins, body typography, heading hierarchy,
parchment, running footer, and list defaults.

```typ
#show: litm-book.with(
  title: "My Adventure",
  running: "My Adventure",
  assets: portable-assets,
  typography: portable-fonts,
  paper-image: path("assets/paper.jpg"),
  paper-fill: colors.paper,
  rule-image: path("assets/heading-rule-red.png"),
  h2-rule-image: path("assets/heading-rule-h2.png"),
)
```

Signature:

```typ
litm-book(
  title: "[Sample Title]",
  running: none,
  assets: portable-assets,
  typography: portable-fonts,
  paper-image: auto,
  paper-fill: colors.paper,
  rule-image: auto,
  h2-rule-image: auto,
  body,
)
```

- `assets: portable-assets` is the redistributable default, backed by original
  package-owned SVG substitutes. After running setup, import `assets/full.typ`
  and pass `assets: full-assets` to select locally generated full-fidelity
  visuals.
- `typography: portable-fonts` uses only families embedded in Typst. Pass
  `full-fonts` with `--font-path fonts` for the preferred LitM mapping.
- `paper-image: auto` uses the selected provider's book paper. It also accepts a
  resolved path, clone-local path string, or prebuilt content. Pass `none` to
  use `paper-fill` instead.
- `rule-image: auto` uses the selected provider's H3 rule. Pass `none` for the
  procedural tapered rule. `h2-rule-image: auto` uses the provider's H2 rule;
  it also accepts a resolved path, clone-local path string, or content, while
  `none` disables the image rule.
- `running` falls back to `title`.
- `art-page` inherits this paper configuration unless explicitly overridden.

### Heading markup

The standard Typst heading levels are styled by `litm-book`:

```typ
= TITLE 1
== TITLE 2
=== TITLE 3
==== TITLE 4
===== TITLE 5
```

Use `heading-rules` when one source layout needs a nonstandard H2 or H3 brush
length. It restores the previous values after its body.

```typ
#heading-rules(h2: 226pt)[
  == Cooking Recipes
]

#heading-rules(h3: 94pt)[
  === Power Tag Questions
]
```

Signature:

```typ
heading-rules(body, h2: none, h3: none)
```

## Page constructors

These functions own their page.

### `cover-page`

Creates a full product cover with background, central art, optional frame,
logos, title, and subtitle.

```typ
#cover-page(
  title: [The Hollow Crown],
  subtitle: [An Adventure],
  background: path("assets/Cover background.png"),
  central-art: path("assets/my-cover.jpg"),
  frame: path("assets/Cover frame.png"),
  cauldron-logo: path("assets/Cauldron of Mist logo white.png"),
  litm-logo: path("assets/Legend in the Mist logo white.png"),
)
```

Signature:

```typ
cover-page(
  title: "[Sample Title]",
  subtitle: none,
  background: auto,
  central-art: none,
  frame: auto,
  cauldron-logo: auto,
  litm-logo: auto,
  title-fill: colors.panel_light,
)
```

`auto` selects reusable media from the provider. Portable branding values are
intentionally `none`, while the cover background and frame have original SVG
substitutes. `central-art` remains user-supplied and shows a labelled slot when
omitted. Media parameters also accept paths or prebuilt content.

### `title-page`

Creates the Cauldron of Mist front-matter page.

```typ
#title-page(
  title: [The Hollow Crown],
  subtitle: [An Adventure],
  cauldron-logo: path("assets/Cauldron of Mist logo.png"),
  litm-logo: path("assets/Legend in the Mist logo.png"),
)
```

Signature:

```typ
title-page(
  title: "[Sample Title]",
  subtitle: none,
  cauldron-logo: auto,
  litm-logo: auto,
  cauldron-width: 37%,
  litm-width: 59%,
  background: none,
)
```

`auto` selects branding from the provider. The portable provider intentionally
contains no official wordmarks, so labelled slots are shown. `background`
accepts a path or page-background content.

### `chapter`

Creates a full-bleed chapter opener with a blackletter title at the bottom.

```typ
#chapter(
  title: [The Drowned Road],
  background: path("assets/chapter.jpg"),
  focus: left + horizon,
)
```

Signature:

```typ
chapter(
  title: "[Chapter Title]",
  background: none,
  focus: center + horizon,
  title-fill: rgb("#e9e4e0"),
  title-size: 70pt,
)
```

### `art-page`

Creates a page whose art occupies one edge while the body flows in the
remaining area. Pass `transition-art(...)` for source-style dissolves.

```typ
#art-page(
  art: transition-art(
    path("assets/my-art.png"),
    preset: art-transitions.side_standard,
  ),
  side: left,
  amount: 214pt,
  h3-rule: 94pt,
)[
  #themebook(name: [Theme Name], might: "origin")[
    Theme description.
  ]
]
```

Signature:

```typ
art-page(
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
)
```

- `side` is `left`, `right`, `top`, or `bottom`.
- `amount` is a page ratio or an absolute length.
- `paper-image` overrides the paper configured by `litm-book` and accepts a
  resolved path, clone-local string, or prebuilt content.
- `h3-rule` is scoped to the body and restores the previous rule length.

### `journey`

Creates the Journey banner/stat page.

```typ
#journey(
  title: [Across the Ash Fields],
  description: [The road passes through an old battlefield.],
  art: transition-art(
    path("assets/my-landscape.png"),
    preset: art-transitions.journey,
  ),
  paper-image: path("assets/journey-paper.jpg"),
  tags: ([ash storms], [buried relics]),
  consequences: ([Lose the road], [Wake the dead]),
)
```

Signature:

```typ
journey(
  eyebrow: [Journey [Occasion/Landscape/Undertaking]],
  title: [[Journey Title]],
  description: placeholder,
  art: none,
  focus: center + horizon,
  title-size: 45pt,
  tags: placeholder,
  consequences: placeholder,
  paper-image: auto,
)
```

`paper-image: auto` uses the selected provider's Journey paper. Pass `none` for
the solid dark fallback.

### `vignette-page`

Tiles Journey vignette cards in a two-column page.

```typ
#vignette-page(
  cards,
  paper-image: path("assets/journey-paper.jpg"),
)
```

Signature:

```typ
vignette-page(cards, paper-image: auto)
```

### `trope-page`

Creates the full-page trope layout with one art region and three trope cards.

```typ
#trope-page(
  category: [Wanderers],
  art: transition-art(
    path("assets/my-character.png"),
    preset: art-transitions.trope,
  ),
  art-side: left,
  tropes: (card-one, card-two, card-three),
)
```

Signature:

```typ
trope-page(
  category: [Trope Category],
  eyebrow: [Tropes],
  art: none,
  art-side: left,
  tropes: (),
)
```

## Art and layout composition

### `transition-art`

Applies a provider-selected transition mask to ordinary art at compile time.
`art` accepts a resolved path, clone-local path string, raw image bytes, or an
already encoded image data URI. Paths and bytes are embedded into the generated
SVG through the MIT-licensed `@preview/based:0.2.0` encoder.

```typ
#let transitioned = transition-art(
  path("assets/my-art.png"),
  preset: art-transitions.side_standard,
  fit: "cover",
  focus: center + horizon,
)
```

Signature:

```typ
transition-art(
  art,
  preset: none,
  background: none,
  fit: "cover",
  focus: center + horizon,
)
```

- `preset` is required.
- `fit` is `"cover"`, `"contain"`, or `"stretch"`.
- `background` accepts a path or prebuilt content.
- Preset geometry is shared. Masks and bands come from the selected asset
  provider; a custom preset may override either with a `source` or legacy
  `path` field.

Available `art-transitions` presets:

- `opener_thaumaturge`
- `trope`
- `side_standard`
- `side_shifted`
- `side_left`
- `side_dark`
- `journey`
- `opener_ritual`
- `location`
- `incorporating_left`
- `incorporating_top`

### `with-sidebar`

Creates a main/aside grid. It does not draw a divider; each aside section owns
its own brush rule.

```typ
#with-sidebar(
  [Main content],
  [#aside-note(title: [Notes])[Sidebar text]],
  side: right,
  aside-width: 172pt,
  gutter: 24pt,
)
```

Signature:

```typ
with-sidebar(
  body,
  aside,
  side: right,
  aside-width: 172pt,
  gutter: 24pt,
)
```

### `sidebar-section`

Wraps custom aside content with the extracted brush rule.

```typ
#sidebar-section(inset: 14pt, side: right)[Custom aside content]
```

Signature:

```typ
sidebar-section(body, inset: 14pt, side: right)
```

### `aside-note`

Creates a Caveat handwritten note. It is built on `sidebar-section`.

```typ
#aside-note(title: [Sidebar Title], width: 145pt)[
  Handwritten note text.
]
```

Signature:

```typ
aside-note(
  title: none,
  body,
  angle: -5deg,
  width: 132pt,
  side: right,
  inset: 14pt,
)
```

### `icon-legend`

Creates a handwritten sidebar legend. Each item is
`(icon-content, name, description)`.

```typ
#icon-legend(
  title: [Icons Legend],
  (icon("skippable"), [Skippable], [An optional scene.]),
)
```

Signature:

```typ
icon-legend(title: [Icons Legend], angle: -5deg, ..items)
```

### `tag-list`

Creates a titled sidebar list of highlighted tags.

```typ
#tag-list(title: [Example Tags], [ember dust], [calming tea])
```

Signature:

```typ
tag-list(title: [Example Tag List], ..tags)
```

## Inline semantics

### Tags

```typ
#tag[generic]
#power-tag[keen blade]
#green-tag[friendly contact]
#story-tag[core clue]
#weakness-tag[haunted past]
```

Signatures:

```typ
tag(body, fill: colors.tag_yellow)
power-tag(body)
green-tag(body)
story-tag(body)
weakness-tag(body, chevron: true)
weakness-chevron(down: true)
weakness-line(tags)
```

`weakness-line` accepts one tuple and puts the chevron only on its first tag.

### `status`

Creates a green status tag with an optional numeric tier.

```typ
#status(tier: 3)[Burning]
```

Signature:

```typ
status(body, tier: none, fill: colors.tag_green)
```

### `limit-tag`

Creates a limit label and optional tier shield.

```typ
#limit-tag(tier: 2, italic: false)[LIMIT]
```

Signature:

```typ
limit-tag(body, tier: none, italic: true)
```

### `key-word`

Creates an inline Texturina extra-bold uppercase label.

```typ
#key-word[Notable Residents]
```

Signature:

```typ
key-word(body)
```

### Icons

Use `icon` for canonical provider icons and `inline-icon` for your own resolved
path or prebuilt content.

```typ
#icon("success")
#icon("die-4", size: 1em, dy: -1pt)
#inline-icon(path("assets/icons/my-icon.png"))
```

Signatures:

```typ
icon(name, size: 1.2em, baseline: 20%, dy: 0pt)
inline-icon(path, size: 1.2em, baseline: 20%, dy: 0pt)
```

Canonical names:

- `success`, `success-consequence`, `consequence`
- `backpack`, `scratch`
- `origin`, `adventure`, `greatness`
- `dice`, `die-1` through `die-6`
- `skippable`, `solo-coop`
- `core-revelation`, `lore-revelation`
- `secret-torch`, `countdown-limit`, `limit-shield`

### Might symbols

```typ
#might-badge("origin", size: 32pt)
#might-glyph("greatness", height: 12pt, colored: true)
```

Signatures:

```typ
might-badge(kind, size: 32pt)
might-glyph(kind, height: 12pt, colored: false)
```

`kind` is `"origin"`, `"adventure"`, `"greatness"`, or `"variable"`.

### `sparkle-badge`

`#sparkle-badge()` is the canonical 13pt success/granted-effect marker.

## Text blocks

### `lede`

```typ
#lede[A strong opening line.]
```

```typ
lede(body, fill: colors.ink, below: 14.1pt)
```

### `dropcap`

Takes a string because it splits and reflows the first characters.

```typ
#dropcap("Highlight, the opening paragraph begins here.")
```

```typ
dropcap(
  s,
  lines: 3,
  size: 16pt,
  leading: 8pt,
  fill: colors.ink,
  font: auto,
  weight: weights.semibold,
  cap-size: 70pt,
  cap-fill: colors.dark_red,
  cap-font: auto,
  cap-weight: weights.semibold,
  cap-dy: 0pt,
  gap: 0pt,
  cap-hang: 0pt,
)
```

`font: auto` and `cap-font: auto` use the active display role. Pass an explicit
family string to override either one.

### `narration`

Creates a Kalam read-aloud box. `bg: auto` uses the selected provider's frame;
when that value is `none`, narration draws a simple portable panel.

```typ
#narration[The door opens onto a silent hall.]
```

```typ
narration(
  body,
  bg: auto,
  bleed-l: 18pt,
  bleed-r: 5pt,
  pad-y: 13pt,
  leading: 0.42em,
)
```

### `quote-note`

```typ
#quote-note[We remember the road differently.]
```

```typ
quote-note(body)
```

### `sidebar`

Creates a simple boxed sidebar. Use `aside-note` for the slanted marginal-note
style.

```typ
#sidebar(title: [Optional Rule])[Sidebar body.]
```

```typ
sidebar(title: none, body)
```

### `action` and `sample`

```typ
#action(name: [Strike])[Roll Might to land a blow.]
#sample[“I swing for the troll's knee.”]
```

```typ
action(name: "[Action]", body)
sample(body)
```

### `vignette`

Creates a short vignette heading and optional description.

```typ
#vignette(
  title: [The Long Road],
  description: [Dusk on the mountain pass],
)[Scene text.]
```

```typ
vignette(
  title: "[Vignette Name]",
  description: none,
  desc-inset: 17pt,
  body,
)
```

## Theme system

### `themebook`

Creates the might eyebrow, badge, blackletter name, flourish, examples, and body.

```typ
#themebook(
  name: [The Wandering Flame],
  might: "origin",
  examples: ([Guide], [Healer]),
)[
  Description and tag questions.
]
```

```typ
themebook(
  name: [Theme Name],
  might: "origin",
  eyebrow: auto,
  examples: (),
  body,
)
```

### `question-list`

Creates lettered A/B/C question rows.

```typ
#question-list([First question], [Second question])
```

```typ
question-list(..items, first-bold: true)
```

### `checklist`

Creates a first-line-aligned checkbox list.

```typ
#checklist([*Improvement:* Description], [*Improvement:* Description])
```

```typ
checklist(..items)
```

### `theme-kit`

Creates the framed Theme Kit card and owns its separators and Theme Special
checkbox.

```typ
#theme-kit(
  might: "origin",
  power-title: [Ember Sight],
  power-tags: ([walking coal], [warm hearth]),
  weakness-tags: ([guttering wick],),
  quest: [Rekindle a cold hearth],
  special: [*Theme Special:* Description],
)
```

```typ
theme-kit(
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
)
```

- `frame: auto` chooses the extracted frame for the might.
- `frame: none` uses the simple drawn card.
- Pass Theme Special text only; the checkbox is automatic.

### `story-theme`

Creates a lighter pre-made Story Theme card.

```typ
#story-theme(
  might: "adventure",
  power-title: [Sworn Blade],
  power-tags: ([keen edge], [oath-bound]),
  weakness-tags: ([reckless],),
)
```

```typ
story-theme(
  might: "origin",
  theme-label: auto,
  power-title: [Power Tag A],
  power-tags: (),
  weakness-tags: (),
  width: 100%,
)
```

Use `might: none` for the neutral card.

### `constellation`

Places labels at fractional coordinates over constellation art.

```typ
#constellation(
  art: path("assets/my-constellation.png"),
  labels: ([flame], [crown], [gate]),
  positions: ((0.2, 0.1), (0.7, 0.4), (0.5, 0.8)),
  width: 212pt,
)
```

```typ
constellation(
  art: auto,
  labels: auto,
  positions: default-positions,
  width: 212pt,
)
```

`art: auto` uses the selected provider's diagram. `labels` and `positions` must
have the same length. `labels: auto` produces placeholder `[tag]` labels for
every position.

## Adventure and rules blocks

### `challenge`

Creates the complete challenge/stat block. It is data-only and does not take a
trailing body.

```typ
#challenge(
  name: [Grave Hound],
  role: [Relentless Hunter],
  difficulty: 3,
  art: auto,
  description: [It never tires.],
  limits: (1, 2),
  countdown: [Dawn breaks],
  tags: ([fast], [savage]),
  statuses: ([wounded],),
  aspects: (
    ("adventure", [Pack leader]),
    ("greatness", [Undying]),
  ),
  features: (
    ([Keen Nose], [Tracks any scent.]),
  ),
  secrets: (
    ([True Name], [Speak it to bind the hound.]),
  ),
  threats: (
    ([It lunges.], ([You are bitten.], [You fall.])),
  ),
)
```

```typ
challenge(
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
)
```

`art` values:

- `none`: no art region.
- `auto`: framed illustration placeholder.
- a Typst `path`, clone-local path string, or content: your framed artwork.

### Action grimoire composition

Use one header followed by the shared result sections.

```typ
#action-grimoire-entry(
  title: [Cut the Threads],
  examples: ([sever a bond], [break an oath]),
)[Description.]

#power(
  positive: ([sharp], [precise]),
  negative: ([exposed],),
)
#success(
  effects: (([EFFECT], [Description]),),
  extra-feats: ([A bonus feat],),
)
#consequence([A cost], [A complication])
```

Signatures:

```typ
action-grimoire-entry(
  title: [Action Grimoire Entry],
  examples: (),
  body,
)

rote(
  title: [Rote title],
  flavour: none,
  practitioners: none,
  description: none,
)

power(positive: (), negative: ())
success(effects: (), extra-feats: ())
consequence(..items)
```

### Recipes and crafting

```typ
#recipe(
  name: [Elven Waybread],
  ingredients: [flour, honey, starlight],
  statuses: ([nourished], [heartened]),
)[Description.]

#crafting(
  name: [Warded Cloak],
  ingredients: [wool, salt],
  main-tag: [warding weave],
  tags: ([travel-worn],),
  weakness: [heavy when wet],
)[Description.]
```

```typ
recipe(
  name: [Recipe name],
  ingredients: none,
  statuses: (),
  body,
)

crafting(
  name: [Crafting name],
  ingredients: none,
  main-tag: none,
  tags: (),
  weakness: none,
  body,
)
```

### Magic composition

```typ
#magic-intro(
  eyebrow: [Way of Magic],
  title: [Way of Fire],
  kicker-text: [A blazing discipline.],
)[Description.]

#magic-entry(
  header: [Embercall],
  ingredient: [ash and a spark],
)[What it does.]
```

```typ
magic-intro(
  eyebrow: none,
  title: [Way of Magic Title],
  kicker-text: none,
  title-size: 45pt,
  body,
)

magic-entry(
  header: [Magic Header],
  ingredient: none,
  body,
)
```

### Journey vignette components

```typ
#vignette-card(
  name: [The Long Road],
  threat: [A storm closes the pass.],
  consequences: ([Lose the trail], [Supplies are ruined]),
)
```

```typ
vignette-card(
  name: placeholder,
  threat: placeholder,
  consequences: placeholder,
  height: 207pt,
)
```

`vignette-panel` is the wide description/consequences card used below a
challenge.

```typ
#vignette-panel(
  name: [Crossing the Ford],
  description: [The river is rising.],
  consequences: ([Lose supplies], [Someone is swept away]),
)
```

```typ
vignette-panel(
  name: placeholder,
  description: placeholder,
  consequences: placeholder,
  height: 216pt,
  bleed: 13pt,
)
```

### Trope components

```typ
#trope(title: [Brooding Wanderer])[Description.]
```

```typ
trope(title: "[Character trope]", body)
```

`trope-card` creates one torn-paper card used by `trope-page`.

```typ
#trope-card(
  title: [Brooding Wanderer],
  desc: [A drifter carrying an old grief.],
  texture: path("assets/trope-card-paper.png"),
  kits: (
    ([Long Road], (([Adventure], [p.42]),)),
  ),
  choose: (
    ([Hidden Blade], (([Adventure], [p.44]),)),
  ),
  backpack: ([worn map], [silver locket]),
)
```

```typ
trope-card(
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
)
```

`texture: auto` uses the selected provider's card frame. Pass `none` for the
plain procedural card.

## Tables and generators

### `litm-table`

Creates a general table with a simple header and zebra rows.

```typ
#litm-table(
  columns: 2,
  header: ([Roll], [Result]),
  rows: (
    ([11], [A stranger offers aid.]),
    ([12], [The weather turns.]),
  ),
)
```

```typ
litm-table(
  columns: 2,
  aligns: auto,
  header: (),
  rows: (),
)
```

### `oracle`

Creates the source-style d66 oracle. Each row is `(roll-range, ..cells)`.

```typ
#oracle(
  columns: ([Origin], [Trouble]),
  rows: (
    ("11-12", [A forgotten shrine], [A watcher approaches]),
    ("13-14", [An old friend], [The road collapses]),
  ),
)
```

```typ
oracle(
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
)
```

`header-art: auto` uses the selected provider's oracle banner, and
`header-aspect: auto` measures that media's natural aspect ratio.

### `d6-list`

Creates labelled sub-results inside an oracle cell.

```typ
#d6-list(
  ("1-2", [First result]),
  ("3-4", [Second result]),
  ("5-6", [Third result]),
)
```

```typ
d6-list(..items)
```

## Advanced styling

These helpers are public for custom components but are not needed for normal
page authoring.

### Display helpers

```typ
entry-title(
  body,
  size: 18pt,
  fill: colors.dark_red,
  weight: weights.extrabold,
  style: "normal",
  font: auto,
  below: spacing.md,
)


`font: auto` uses the active display role; an explicit family string overrides
it for this title only.
themebook-title(
  body,
  fill: colors.deep_brown,
  size: 45pt,
  leading: 0.75em,
  top-edge: "cap-height",
  bottom-edge: "baseline",
)

kicker(body, indent: 0pt)
```

### Drawing helpers

```typ
notched-box(
  body,
  fill: rgb("#c7bcab"),
  radius: 5.669pt,
  inset: 8pt,
  width: auto,
)

heading-rule(
  length,
  rule-image: none,
  thickness: 2.4pt,
  fill: colors.dark_red,
  height: 5pt,
)

book-footer(fill: colors.ink, bar: auto, rule: false)
```

### Token namespaces

Visual tokens are available only through namespaces, avoiding collisions with
generic function and content names such as `red`, `paper`, `action`, `power`,
and `success`.

```typ
#text(fill: colors.dark_red)[Heading]
#text(font: fonts.display, weight: weights.bold)[Label]
#block(below: spacing.lg)[Content]
```

Available namespaces:

- `colors`: palette and tag/panel fills.
- `fonts`: preferred clone family names, equivalent to `full-fonts`.
- `portable-fonts`: document profile using only Typst-embedded families.
- `full-fonts`: preferred LitM document profile for use with `--font-path fonts`.
- `weights`: regular through black.
- `spacing`: `xs`, `sm`, `md`, `lg`, and `xl`.

The typography profiles share these roles: `body`, `display`, `blackletter`,
`title`, `hand`, `hand_brush`, `note`, and `heavy`. Pass a complete profile to
`litm-book(typography: ...)`. Portable mode prioritizes reliable compilation;
its substitutes do not reproduce the blackletter, old-style, or handwritten
faces, and their metrics can change wrapping and pagination.

`portable-assets` is the public redistributable provider record. Its 91
non-branding values are package-owned original SVG substitutes; the four
official wordmark slots remain `none`. Components are being moved to these
values incrementally as part of the Universe migration. `assets/full.typ` is
project-owned generated source rather than part of the stable package facade.

`colors.theme(kind)` returns the accent for `"origin"`, `"adventure"`, or
`"greatness"` and rejects other values.

## Public boundary

Only names explicitly exported by [`lib.typ`](lib.typ) are stable. In
particular, these are internal and intentionally unavailable through the public
facade:

- underscore-prefixed helpers;
- mutable heading and running-title state;
- `apply-headings`;
- transition SVG serialization helpers;
- internal card and icon lookup records;
- internal might metadata lookup.

When adding a new reusable component, add it deliberately to `lib.typ`, document
it here, and include a compiling example.
