# Typst Universe asset contract

This document inventories the visual assets used by the Typst implementation
and defines the stable keys that the portable and full-fidelity asset providers
will share.

It began as an architectural contract and now records the implemented provider
boundary and migration status.

## Scope and baseline

Before migration, the `src/` modules contained 42 expressions rooted at
`/assets/`. Dynamic families such as named icons, might variants, card frames,
and transition presets expanded those expressions to **75 distinct runtime
files**:

| Module | Literal expressions | Expanded responsibility |
| --- | ---: | --- |
| `src/document.typ` | 1 | Footer decoration |
| `src/elements.typ` | 5 | Inline icons, limit badges, and narration frame |
| `src/blocks.typ` | 36 | Theme, challenge, journey, card, sidebar, oracle, and transition visuals |
| **Total** | **42** | **75 distinct files** |

The 75-file count remains the migration coverage baseline. Step 8 moves every
family below to the provider or an intentional procedural implementation; the
package source now contains zero hard-coded `/assets/` loads.

This runtime count excludes:

- User illustrations passed to page constructors or `transition-art`.
- Branding, page backgrounds, and optional design assets currently passed by
  the full showcase.
- The 18 decoration-catalog images, which are author-supplied decoration and
  not implementation dependencies.

Those exclusions are classified separately later in this document.

## Provider rules

Both providers implement the same nested record:

- `portable-assets` is distributed with the Universe package. Its media values
  are package-owned original SVG content or paths, or `none` where the portable
  design intentionally uses a procedural fallback.
- `full-assets` is generated into the user's project as `assets/full.typ` by
  `scripts/setup-assets.py`. Its 95 media values are Typst 0.15 `path` values
  resolved in that project.
- A media value is `none`, `content`, or `path`. Package APIs must not turn a
  resolved `path` back into a string.
- Ordinary public media parameters share the same rule through the internal
  `asset-media` normalizer. Prebuilt content controls its own dimensions; paths
  and clone-local strings receive component sizing. `transition-art` accepts
  paths, strings, bytes, and data URIs through its SVG embedding path.
- Explicit function arguments override the provider. Existing author-supplied
  art remains an argument, not mutable global state.
- Missing optional branding or illustration renders a labelled or procedural
  placeholder. It does not trigger file-existence probing.
- Provider keys describe semantic roles, not current filenames. Generated file
  names can change without changing the public contract.
- The provider is document configuration. Components receive it through the
  owning document/page function or an internal scoped state; authors should not
  need to pass it to each inline icon call.

The intended top-level shape is:

```typ
(
  papers: (...),
  rules: (...),
  icons: (...),
  frames: (...),
  banners: (...),
  flourishes: (...),
  diagrams: (...),
  transitions: (...),
  branding: (...),
  backgrounds: (...),
)
```

Keys use `snake_case` within records so they can be accessed consistently as
fields. Hyphenated public function names remain unchanged.

## Runtime implementation assets

### Page rules and separators

| Provider key | Current full asset | Owner or callers | Portable treatment |
| --- | --- | --- | --- |
| `rules.footer` | `icons/footer-rule.png` | `book-footer`, therefore `litm-book` and `art-page` | Original light brush SVG; plain rule fallback is acceptable |
| `rules.heading_h3` | `heading-rule-red.png` | `magic-entry`; also supplied to `litm-book` for H3 headings | Original tapered brush SVG |
| `rules.magic_divider` | `magic-divider.png` | `magic-intro` | Original asymmetric flourish SVG |
| `rules.theme_separator` | `theme-separator.png` | Framed `theme-kit` sections | Original faint separator SVG |
| `rules.challenge_section` | `icons/section-rule.png` | `challenge` section labels | Original short flourish SVG |
| `rules.challenge_section_wide` | `icons/section-rule-wide.png` | `challenge` threats heading | Original wide flourish SVG |
| `rules.challenge_action` | `icons/action-rule.png` | Between `challenge` action blocks | Original organic line SVG |
| `rules.challenge_column` | `icons/column-divider.png` | `challenge` right-column divider | Original irregular vertical rule SVG |
| `rules.sidebar` | `icons/sidebar-rule.png` | `sidebar-section`, `aside-note`, `icon-legend`, `tag-list` | Original vertical brush SVG |

These nine keys account for nine runtime files.

### Named inline icons

`icons.named` backs the public `icon(name)` function. Its keys remain the
currently documented icon names after replacing hyphens with underscores for
record access:

| Provider key | Current full asset | Primary callers | Portable treatment |
| --- | --- | --- | --- |
| `icons.named.success` | `icons/success.png` | `sparkle-badge`, recipes and success effects | Original star/diamond SVG |
| `icons.named.success_consequence` | `icons/success-consequence.png` | Icon legend and author content | Original combined marker SVG |
| `icons.named.consequence` | `icons/consequence.png` | Challenge, journey, vignette, and consequence lists | Original consequence marker SVG |
| `icons.named.backpack` | `icons/backpack.png` | Trope and icon legend content | Original pack SVG |
| `icons.named.scratch` | `icons/scratch.png` | Icon legend content | Original scratch-mark SVG |
| `icons.named.origin` | `icons/origin.png` | Inline might references | Original leaf-like might SVG |
| `icons.named.adventure` | `icons/adventure.png` | Inline might references | Original crossed-tools might SVG |
| `icons.named.greatness` | `icons/greatness.png` | Inline might references | Original crown-like might SVG |
| `icons.named.dice` | `icons/dice.png` | Dice-strip references | Original six-face strip SVG |
| `icons.named.die_1` | `icons/die-1.png` | Individual die result | Original one-face die SVG |
| `icons.named.die_2` | `icons/die-2.png` | Individual die result | Original two-face die SVG |
| `icons.named.die_3` | `icons/die-3.png` | Individual die result | Original three-face die SVG |
| `icons.named.die_4` | `icons/die-4.png` | Individual die result | Original four-face die SVG |
| `icons.named.die_5` | `icons/die-5.png` | Individual die result | Original five-face die SVG |
| `icons.named.die_6` | `icons/die-6.png` | Individual die result | Original six-face die SVG |
| `icons.named.skippable` | `icons/skippable.png` | Scene/icon legend | Original skip marker SVG |
| `icons.named.solo_coop` | `icons/solo-coop.png` | Scene/icon legend | Original solo/co-op marker SVG |
| `icons.named.core_revelation` | `icons/core-revelation.png` | Scene/icon legend | Original core-revelation marker SVG |
| `icons.named.lore_revelation` | `icons/lore-revelation.png` | Scene/icon legend | Original lore-revelation marker SVG |
| `icons.named.secret_torch` | `icons/secret-torch.png` | `challenge` secrets and gated headings | Original torch marker SVG |
| `icons.named.countdown_limit` | `icons/countdown-limit.png` | `challenge` countdown | Original countdown marker SVG |
| `icons.named.limit_shield` | `icons/limit-shield.png` | `limit-tag`; also available through `icon` | Original blank shield SVG |

This family contains 22 files.

### Specialized inline and challenge icons

| Provider key | Current full asset | Owner or callers | Portable treatment |
| --- | --- | --- | --- |
| `icons.weakness_chevron` | `icons/weakness-chevron.png` | `weakness-chevron`, `weakness-tag`, `weakness-line` | Original double-chevron SVG |
| `icons.limit_badge` | `icons/limit-badge.png` | Tierless `limit-tag` with baked `4` | Original shield SVG with numeral, or procedural numeral over `limit_shield` |
| `icons.might_light.origin` | `icons/origin-light.png` | `might-glyph`, `might-badge`, theme cards | Original light origin glyph SVG |
| `icons.might_light.adventure` | `icons/adventure-light.png` | Same | Original light adventure glyph SVG |
| `icons.might_light.greatness` | `icons/greatness-light.png` | Same | Original light greatness glyph SVG |
| `icons.might_color.origin` | `icons/origin-color.png` | `story-theme` headers | Original origin-colour glyph SVG |
| `icons.might_color.adventure` | `icons/adventure-color.png` | `story-theme` headers | Original adventure-colour glyph SVG |
| `icons.might_color.greatness` | `icons/greatness-color.png` | `story-theme` headers | Original greatness-colour glyph SVG |
| `icons.action_chevron.up` | `icons/chevron-up.png` | `power` positive tags | Original positive marker SVG |
| `icons.action_chevron.down` | `icons/chevron-down.png` | `power` negative tags | Original negative marker SVG |
| `icons.challenge_cross` | `icons/challenge-cross.png` | `challenge` difficulty | Original cross-like difficulty SVG |

These keys account for 11 runtime files.

### Frames, papers, and diagrams

| Provider key | Current full asset | Owner or callers | Portable treatment |
| --- | --- | --- | --- |
| `frames.narration` | `narration-box.png` | Default `narration` background | Original restrained parchment-frame SVG |
| `frames.theme.origin` | `theme-frame-origin.png` | `theme-kit(frame: auto)` | Original green card-frame SVG |
| `frames.theme.adventure` | `theme-frame-adventure.png` | Same | Original red card-frame SVG |
| `frames.theme.greatness` | `theme-frame-greatness.png` | Same | Original purple card-frame SVG |
| `frames.story.origin` | `story-frame-origin.png` | `story-theme` | Original green story-frame SVG |
| `frames.story.adventure` | `story-frame-adventure.png` | Same | Original red story-frame SVG |
| `frames.story.greatness` | `story-frame-greatness.png` | Same | Original purple story-frame SVG |
| `frames.story.neutral` | `story-frame-neutral.png` | Mightless `story-theme` | Original neutral story-frame SVG |
| `frames.challenge` | `icons/challenge-frame.png` | Optional-art `challenge` | Original open challenge-frame SVG |
| `frames.journey_notes` | `notes-paper.png` | `journey` stat section | Original folded-note SVG |
| `frames.vignette_card` | `vignette-card.png` | `vignette-card` | Original card-paper SVG |
| `frames.vignette_panel` | `challenge-card.png` | `vignette-panel` | Original wide card-paper SVG |
| `diagrams.constellation` | `constellation.png` | Default `constellation` | Original abstract constellation SVG |

These keys account for 13 runtime files.

### Banners and themebook flourishes

| Provider key | Current full asset | Owner or callers | Portable treatment |
| --- | --- | --- | --- |
| `banners.action.power` | `icons/section-banner-power.png` | `power` | Original labelled ribbon SVG |
| `banners.action.success` | `icons/section-banner-success.png` | `success` | Original labelled ribbon SVG |
| `banners.action.consequence` | `icons/section-banner-consequence.png` | `consequence` | Original labelled ribbon SVG |
| `banners.oracle_header` | `oracle-header.png` | Default `oracle` header | Original textured/plain header SVG |
| `flourishes.themebook.green` | `underline 3 green.png` | Origin `themebook` | Original green flourish SVG |
| `flourishes.themebook.red` | `underline 3 red.png` | Adventure `themebook` | Original red flourish SVG |
| `flourishes.themebook.blue` | `underline 3 blue.png` | Greatness `themebook` | Original blue flourish SVG |
| `flourishes.themebook.mustard` | `underline 3 mustard.png` | Variable `themebook` | Original mustard flourish SVG |

These keys account for eight runtime files.

### Transition media

Transition geometry remains in `art-transitions`. The provider supplies only
the media used by that geometry:

| Provider key | Current full asset | Portable treatment |
| --- | --- | --- |
| `transitions.opener_thaumaturge.mask` | `transitions/opener-thaumaturge-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.trope.mask` | `transitions/trope-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.side_standard.mask` | `transitions/side-standard-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.side_shifted.mask` | `transitions/side-shifted-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.side_left.mask` | `transitions/side-left-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.side_dark.mask` | `transitions/side-dark-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.journey.mask` | `transitions/journey-final-mask.png` | Original smooth SVG mask with the same canvas |
| `transitions.opener_ritual.mask` | `transitions/opener-ritual-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.location.mask` | `transitions/location-art-mask.png` | Original SVG mask with the same canvas |
| `transitions.location.band` | `transitions/location-band.png` | Original coloured portable band, or `none` with a procedural underlay |
| `transitions.incorporating_left.mask` | `transitions/incorporating-left-final-mask.png` | Original SVG mask with the same canvas |
| `transitions.incorporating_top.mask` | `transitions/incorporating-top-final-mask.png` | Original SVG mask with the same canvas |

These keys account for 12 runtime files.

### Runtime coverage total

| Family | Files |
| --- | ---: |
| Page rules and separators | 9 |
| Named inline icons | 22 |
| Specialized icons | 11 |
| Frames, papers, and diagrams | 13 |
| Banners and themebook flourishes | 8 |
| Transition media | 12 |
| **Total** | **75** |

## Caller-supplied design assets

The full showcase currently supplies these assets explicitly. They are not part
of the 75-file runtime baseline, but the provider needs stable optional keys so
the full setup can select them without page-local filename knowledge.

| Provider key | Current full asset | Current use | Portable disposition |
| --- | --- | --- | --- |
| `papers.book` | `2 PAPER Portrait LitM BG.jpg` | `litm-book(paper-image:)` | Procedural warm-paper fill; optional user path |
| `papers.magic` | `magic-paper.jpg` | Magic pages | Procedural warm-paper variant |
| `papers.journey` | `journey-paper.jpg` | Journey and vignette pages | Procedural dark-paper fill |
| `rules.heading_h2` | `heading-rule-h2.png` | `litm-book(h2-rule-image:)` | Original tapered SVG |
| `rules.disclaimer` | `disclaimer-rule.png` | Showcase disclaimer page | Original faint rule SVG |
| `rules.challenge_divider` | `icons/challenge-divider.png` | Challenge/add-on and page-31 divisions | Original wide divider SVG |
| `rules.thaumaturgy_separator` | `separator.png` | Thaumaturgy card | Original wavy separator SVG |
| `frames.cover` | `Cover frame.png` | `cover-page(frame:)` | `none`; the official frame is an ornate hand-drawn vine border and a geometric substitute reads as an unrelated box over the cover |
| `frames.trope_card` | `trope-card-paper.png` | `trope-card(texture:)` | Original paper-card SVG; existing plain panel remains fallback |
| `frames.thaumaturgy_card` | `card-frame.png` | Showcase thaumaturgy card | Original generic frame SVG |
| `frames.narration_tall` | `narration-box-tall.png` | Tall `narration(bg:)` variant | Original tall frame SVG |
| `banners.thaumaturgy` | `banner-adventure.png` | Showcase thaumaturgy card | Original coloured banner SVG |
| `flourishes.location_dark` | `location-flourish.png` | Light-background location title | Original dark flourish SVG |
| `flourishes.location_light` | `location-flourish-light.png` | Dark-background location title | Recoloured portable flourish SVG |
| `backgrounds.cover` | `Cover background.png` | `cover-page(background:)` | Procedural/abstract portable background |
| `backgrounds.alternative_title` | `alt-title-bg.jpg` | Showcase alternative title page | Procedural dark wash; no amulet reproduction |
| `branding.cauldron` | `Cauldron of Mist logo.png` | `title-page` | `none`; render the existing labelled slot |
| `branding.cauldron_light` | `Cauldron of Mist logo white.png` | `cover-page` | `none`; render a labelled slot or omit |
| `branding.litm` | `Legend in the Mist logo.png` | `title-page` | `none`; render the existing labelled slot |
| `branding.litm_light` | `Legend in the Mist logo white.png` | `cover-page` | `none`; render a labelled slot or omit |

The provider does not make branding mandatory. Portable files must not recreate
the official wordmarks. `frames.cover` is likewise `none`: `cover-page` skips the
frame and shows the background with the central art slot.

## User-supplied illustrations

Illustrations remain explicit arguments to `chapter`, `cover-page`,
`trope-page`, `journey`, `art-page`, and `transition-art`. They do not receive
provider defaults in the portable package.

The full showcase's current sample files are:

- `3-4.png`
- `Character - Blacksmith 9_16.png`
- `Character - Thaumaturge 9_16.png`
- `Thaumaturge scene.png`
- `Origin scene.png`
- `Adventure scene.png`
- `Greatness scene.png`
- `Variable scene.png`
- `Magic scene.png`
- `Sorrowful Swamp alt.png`
- `Ritual scene.png`
- `Location scene.png`
- `Incorporating side scene.png`
- `Incorporating top scene.png`

Universe examples use labelled placeholders or original demonstration art that
is explicitly licensed for redistribution. The package must not ship the sample
files above without documented permission.

## Decoration catalog

The 18 files under `assets/decorations/` are optional author artwork, not
component dependencies. They remain exclusive to the local full workflow and
are not represented by provider keys:

- Stains and paper textures.
- Botanical pieces and feathers.
- Blood and coffee marks.

Authors can pass any decoration they have the right to use directly to Typst's
`image` function.

## Implementation order for Step 3

Introduce the provider without migrating all 75 files at once:

1. Add the complete record shape with every key above.
2. Implement `portable-assets` with `none` placeholders initially.
3. Add an internal scoped provider state owned by `litm-book` and page-owning
   constructors.
4. Migrate `rules.footer`, `rules.heading_h3`,
   `icons.weakness_chevron`, and `frames.narration` first.
5. Generate the corresponding first four `full-assets` values.
6. Validate the assetless starter and unchanged full showcase before expanding
   to the remaining families.

The complete record is introduced early so later migrations add media values,
not new public configuration concepts.

## Step 3 and Step 4 implementation status

The complete schema now lives in `src/assets.typ`:

- `portable-assets` is public and maps all 90 substitutable non-branding roles to
  original, package-owned SVG paths. The four official wordmark roles and the
  cover frame remain `none`.
- `litm-book` defaults to `portable-assets`.
- Setup writes the shape-identical project-owned `assets/full.typ`, using
  resolved paths for all 95 full-fidelity files.
- The clone starter and showcase import `full-assets` explicitly, so the shared
  package default remains portable without weakening the local workflow.

Step 3 initially migrated four consumer expressions to provider keys:

- `rules.footer`
- `rules.heading_h3`
- `icons.weakness_chevron`
- `frames.narration`

Step 8 migrates the remaining 38 expressions. The consumer-module hard-coded
literal count is now zero.

## Step 5 media compatibility

`src/assets.typ` now owns the internal `asset-media` normalizer. It preserves
Typst 0.15 `path` values across the package boundary, accepts clone-local path
strings for backward compatibility, and accepts prebuilt content without
resizing it.

The following public media surfaces were verified through a local package with
both project-owned paths and prebuilt content:

- `litm-book` paper and H3 rule.
- `heading-rule`, `inline-icon`, and `narration` overrides.
- Custom `theme-kit` frame and `challenge` art.
- `journey`, `vignette-page`, and `art-page` paper/art.
- `title-page`, `cover-page`, and `chapter` media.
- `trope-card`, `trope-page`, `constellation`, and `oracle` media.

The H2 rule accepts a resolved path or clone-local string because its natural
image aspect is part of length calculation. Existing manual crop branches for
`journey`, `trope-page`, `chapter`, and `art-page` retain explicit content/path
handling. Unsupported values fail with an actionable shared error.

## Step 6 transition media

Transition presets now contain only source geometry plus a provider asset key.
The selected provider supplies mask and optional band media; custom presets can
override those values with `source` (or the legacy `path` field).

`transition-art` accepts resolved paths, clone-local strings, raw image bytes,
and image data URIs. It reads path values without losing their project/package
identity and embeds all images into the generated SVG as data URIs through the
small MIT-licensed `@preview/based:0.2.0` plugin. A pure Typst encoder was
rejected after benchmarking: it took about 17 seconds for a 2 MB scene, while
the plugin took about 0.66 seconds. The complete 41-page showcase, containing
12 transition calls, compiles in about 1.5 seconds on the development machine.

Verified combinations:

- Project-owned art with a package-owned SVG mask.
- Project-owned art with a project-owned full PNG mask.
- Full provider masks/band across all 12 showcase transitions.
- Pixel-identical 41-page output compared with the pre-refactor checkpoint.

## Step 7 portable visual catalog

`scripts/build-portable-assets.py` deterministically generates 90 SVG files
under `assets/portable/`, one for every substitutable non-branding provider
value. The files are committed because Universe cannot run a setup hook.
`--check` verifies that the committed catalog matches the generator.

The catalog includes generic papers, rules, icons, card frames, banners,
flourishes, a constellation diagram, 11 transition masks, the location band,
and two abstract backgrounds. Transition SVG view boxes use the exact canvas
dimensions declared by `art-transitions`. Existing labelled component
placeholders cover user-supplied illustration slots, so no sample illustration
is bundled.

All drawings originate from geometric primitives in the generator. It does not
read or derive from the full-fidelity files. Official wordmarks, illustrations,
distinctive botanical decoration, and source torn-paper contours remain absent.
The generator and SVGs are covered by the repository MIT license, documented
in `assets/portable/README.md` and in each SVG's metadata.

Validation covers all 90 files as XML, a one-to-one provider/path comparison,
a deterministic regeneration check, a complete two-page Typst contact-sheet
render from a copied package, and live package use of the footer/H3 rule,
weakness chevron, narration frame, and a transition mask.

## Step 8 component migration

All package-source asset loads now resolve through `litm-assets`. This includes
named and specialized icons, might glyphs, theme/story frames, action banners,
challenge rules, Journey/vignette papers, sidebar rules, constellation/oracle
defaults, and reusable title/cover visuals. `litm-book` selects provider book
paper plus H2/H3 rules by default; explicit `none` retains procedural fallbacks.

User illustrations remain explicit inputs. `chapter`, `cover-page`,
`trope-page`, and `journey` show labelled placeholders when art is omitted;
`transition-art`, which requires art, rejects unsupported values at its public
boundary with an actionable message. Missing required provider roles likewise
identify the absent semantic asset.

Verification compiled every callable exported by `lib.typ` from a copied
portable package (five flow pages and eight page-constructor pages), confirmed
an import-only document has no eager font warning, built the full starter to one
page, and kept the full 41-page showcase pixel-identical to the Step 7
checkpoint.

## Step 9 portable typography

`src/fonts.typ` defines two shape-identical role profiles. `portable-fonts` uses
only Typst-embedded families: Libertinus Serif for body/title, New Computer
Modern for display/blackletter/note, and DejaVu Sans Mono for handwritten/heavy
roles. `full-fonts` retains Labrada, Texturina 12pt, UnifrakturCook, IM FELL
English, Caveat, Caveat Brush, Kalam, and Roboto.

`litm-book` defaults to `portable-fonts` and publishes the selected profile to
contextual role wrappers used by every component. The clone starter and full
showcase select `full-fonts` explicitly. Custom `entry-title` and `dropcap`
family overrides remain supported.

An exhaustive copied-package smoke compiled every exported callable with
`--ignore-system-fonts`, no font path, and no unknown-family warnings (six flow
pages and eight constructor pages). Portable metrics intentionally differ from
the preferred faces. With `--font-path fonts`, the clone starter remains one
page and the full showcase remains 41 pages, pixel-identical to checkpoint
`29418fa`.

## Step 10 full-fidelity verification

The clone workflow passes its complete local preflight against the pinned
Python dependencies, 45-page v4 PDF signature, and required linked resources.
`assets/full.typ` contains 95 unique resolved paths, every target exists, and a
copied-project contact sheet renders all 95 media values across two pages.

With system fonts disabled and only `--font-path fonts`, the clone starter
compiles to one page and the full showcase compiles to 41 pages without
warnings. The showcase PDF contains only the preferred font families, with no
portable fallback families. Rendering every page and comparing pixel hashes to
checkpoint `29418fa` reports zero changed pages. This all-page comparison
subsumes the representative-page checks performed after each shared migration.

## Step 11 Universe source layer

The package-specific source files live under `universe/`: `typst.toml`,
`README.md`, `LICENSE-MIT-0.txt`, `template/main.typ`, `thumbnail.typ`, and
`thumbnail.png`. The final package spec is `@preview/soulguard-litm:0.1.0`. The
`soulguard` prefix identifies Soul Guardian Games across future RPG templates,
while `litm` identifies this template's target game. The starter uses that
absolute versioned import and selects `portable-assets` plus `portable-fonts`
explicitly.

`thumbnail.typ` includes the starter directly, so the thumbnail renders exactly
what initialization produces. A manually assembled preview package containing
only the shared runtime, portable SVGs, metadata, template, and licenses passes
both direct compilation and `typst init`. The initialized project contains one
`main.typ` and compiles to one page with system fonts disabled and no warnings.

## Step 12 generated distribution

`scripts/build-universe-package.py` assembles an explicit allowlist into the
ignored `dist/universe/` directory. The deterministic bundle is 105 files and
640,987 bytes: shared runtime, 90 portable SVGs, Universe metadata, starter,
thumbnail source and PNG, and two license files. The builder copies
`universe/thumbnail.png` byte-for-byte as the only permitted PNG.

The builder validates the manifest, exact versioned imports, source tree shape,
portable SVG count, UTF-8 text, and package-relative paths before writing.
Synthetic tests confirm that fonts, full/restricted assets, project-root local
paths, and unexpected files are rejected. `--check` detects missing, changed,
or unexpected generated files without modifying output; a normal rebuild then
restores the exact source-derived bundle.

The generated package passes direct starter and thumbnail-source compilation,
local `typst init`, and initialized compilation with system fonts disabled and
no warnings.

## Step 14 license split

The Universe manifest declares `MIT AND MIT-0`, following Typst's guidance for
licenses that apply selectively to different package files. The repository MIT
`LICENSE` covers `lib.typ`, `src/`, `assets/portable/`, package metadata, and
documentation. `LICENSE-MIT-0.txt` covers only `template/main.typ`, which starts
with `SPDX-License-Identifier: MIT-0`.

The package README maps both licenses to their file sets and explains that the
copied starter requires neither attribution nor inclusion of the license text.
The builder requires both license texts, the exact manifest expression, the
starter SPDX header, and the README mapping. Synthetic mutations for a missing
MIT-0 file, an `OR` expression, a missing SPDX header, and an undocumented split
are all rejected.

`typst init` copies only the MIT-0-marked `main.typ`; it does not copy either
license file into the user's project. The initialized file retains its SPDX
header and compiles without warnings.

## Step 15 final thumbnail

`universe/thumbnail.png` is a lossless 1275×1650 RGBA PNG rendered at 150 PPI
from a freshly initialized portable project. It is 167,683 bytes, well below
the 3 MiB limit, and its 1650-pixel long edge exceeds the 1080-pixel minimum.

Independent 150 PPI renders from `thumbnail.typ` and from a fresh `typst init`
project are byte-for-byte and pixel-for-pixel identical to the committed PNG.
Their RGBA pixel SHA-256 is
`d41c8870fd9cc5b94d6e3f9f9f0b3b0c2192629ef47abf1f79770bfc9002f548`.
All renders use embedded fonts only and emit no warnings.

The builder now requires the PNG and validates its signature, IHDR dimensions,
long edge, file size, and isolation from runtime Typst files. Synthetic tests
confirm rejection of a missing, malformed, undersized, oversized, or
runtime-referenced thumbnail.

## Step 16 release matrix

`scripts/test-universe-package.py` runs the complete clone and Universe matrix
in isolated temporary directories. The shared fixtures under `tests/universe/`
exercise every asset-backed exported component; portable and full modes compile
the same fixture bodies and differ only in their provider/profile configuration.

The final matrix passes with these results:

- Clone starter: 1 page; full showcase: 41 pages.
- Package import without fonts or project assets: 1 page.
- Empty-directory `typst init` plus embedded-font compilation: 1 page.
- Portable provider smoke: 5 flow pages plus 7 constructor pages.
- Full provider smoke: the same 5 flow pages plus 7 constructor pages.
- Project-owned `path("assets/test-art.svg")` through package
  `transition-art`: 1 page.
- Bundle isolation: 106 files, 359,803 bytes, with no fonts, full assets,
  private references, scripts, tests, or restricted file types.
- Both README Typst examples use `@preview/soulguard-litm:0.1.0` and compile to
  one page each.

The runner rejects Typst warnings and requires `dist/universe/` to pass the
deterministic builder's `--check` before package tests begin.
