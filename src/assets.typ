// =============================================================================
// Legend in the Mist — visual asset providers
//
// `portable-assets` uses original, redistributable SVG substitutes. Paths are
// resolved here so package-owned media retain their package root when passed
// through public component APIs.
//
// =============================================================================

#let _portable(name) = path("../assets/portable/" + name)

#let portable-assets = (
  papers: (
    book: _portable("papers/book.svg"),
    magic: _portable("papers/magic.svg"),
    journey: _portable("papers/journey.svg"),
  ),
  rules: (
    footer: _portable("rules/footer.svg"),
    heading_h2: _portable("rules/heading-h2.svg"),
    heading_h3: _portable("rules/heading-h3.svg"),
    magic_divider: _portable("rules/magic-divider.svg"),
    theme_separator: _portable("rules/theme-separator.svg"),
    challenge_section: _portable("rules/challenge-section.svg"),
    challenge_section_wide: _portable("rules/challenge-section-wide.svg"),
    challenge_action: _portable("rules/challenge-action.svg"),
    challenge_column: _portable("rules/challenge-column.svg"),
    challenge_divider: _portable("rules/challenge-divider.svg"),
    sidebar: _portable("rules/sidebar.svg"),
    disclaimer: _portable("rules/disclaimer.svg"),
    thaumaturgy_separator: _portable("rules/thaumaturgy-separator.svg"),
  ),
  icons: (
    named: (
      success: _portable("icons/named/success.svg"),
      success_consequence: _portable("icons/named/success-consequence.svg"),
      consequence: _portable("icons/named/consequence.svg"),
      backpack: _portable("icons/named/backpack.svg"),
      scratch: _portable("icons/named/scratch.svg"),
      origin: _portable("icons/named/origin.svg"),
      adventure: _portable("icons/named/adventure.svg"),
      greatness: _portable("icons/named/greatness.svg"),
      dice: _portable("icons/named/dice.svg"),
      die_1: _portable("icons/named/die-1.svg"),
      die_2: _portable("icons/named/die-2.svg"),
      die_3: _portable("icons/named/die-3.svg"),
      die_4: _portable("icons/named/die-4.svg"),
      die_5: _portable("icons/named/die-5.svg"),
      die_6: _portable("icons/named/die-6.svg"),
      skippable: _portable("icons/named/skippable.svg"),
      solo_coop: _portable("icons/named/solo-coop.svg"),
      core_revelation: _portable("icons/named/core-revelation.svg"),
      lore_revelation: _portable("icons/named/lore-revelation.svg"),
      secret_torch: _portable("icons/named/secret-torch.svg"),
      countdown_limit: _portable("icons/named/countdown-limit.svg"),
      limit_shield: _portable("icons/named/limit-shield.svg"),
    ),
    weakness_chevron: _portable("icons/weakness-chevron.svg"),
    limit_badge: _portable("icons/limit-badge.svg"),
    might_light: (
      origin: _portable("icons/might-light/origin.svg"),
      adventure: _portable("icons/might-light/adventure.svg"),
      greatness: _portable("icons/might-light/greatness.svg"),
    ),
    might_color: (
      origin: _portable("icons/might-color/origin.svg"),
      adventure: _portable("icons/might-color/adventure.svg"),
      greatness: _portable("icons/might-color/greatness.svg"),
    ),
    action_chevron: (
      up: _portable("icons/action-chevron/up.svg"),
      down: _portable("icons/action-chevron/down.svg"),
    ),
    challenge_cross: _portable("icons/challenge-cross.svg"),
  ),
  frames: (
    narration: _portable("frames/narration.svg"),
    narration_tall: _portable("frames/narration-tall.svg"),
    theme: (
      origin: _portable("frames/theme-origin.svg"),
      adventure: _portable("frames/theme-adventure.svg"),
      greatness: _portable("frames/theme-greatness.svg"),
    ),
    story: (
      origin: _portable("frames/story-origin.svg"),
      adventure: _portable("frames/story-adventure.svg"),
      greatness: _portable("frames/story-greatness.svg"),
      neutral: _portable("frames/story-neutral.svg"),
    ),
    challenge: _portable("frames/challenge.svg"),
    journey_notes: _portable("frames/journey-notes.svg"),
    vignette_card: _portable("frames/vignette-card.svg"),
    vignette_panel: _portable("frames/vignette-panel.svg"),
    // The official cover frame is an ornate hand-drawn vine border. A geometric
    // substitute reads as an unrelated box over the cover, so portable mode shows
    // the background and the art slot without one.
    cover: none,
    trope_card: _portable("frames/trope-card.svg"),
    thaumaturgy_card: _portable("frames/thaumaturgy-card.svg"),
  ),
  banners: (
    action: (
      power: _portable("banners/action-power.svg"),
      success: _portable("banners/action-success.svg"),
      consequence: _portable("banners/action-consequence.svg"),
    ),
    oracle_header: _portable("banners/oracle-header.svg"),
    thaumaturgy: _portable("banners/thaumaturgy.svg"),
  ),
  flourishes: (
    themebook: (
      green: _portable("flourishes/themebook-green.svg"),
      red: _portable("flourishes/themebook-red.svg"),
      blue: _portable("flourishes/themebook-blue.svg"),
      mustard: _portable("flourishes/themebook-mustard.svg"),
    ),
    location_dark: _portable("flourishes/location-dark.svg"),
    location_light: _portable("flourishes/location-light.svg"),
  ),
  diagrams: (
    constellation: _portable("diagrams/constellation.svg"),
  ),
  transitions: (
    opener_thaumaturge: (mask: _portable("transitions/opener-thaumaturge-mask.svg"),),
    trope: (mask: _portable("transitions/trope-mask.svg"),),
    side_standard: (mask: _portable("transitions/side-standard-mask.svg"),),
    side_shifted: (mask: _portable("transitions/side-shifted-mask.svg"),),
    side_left: (mask: _portable("transitions/side-left-mask.svg"),),
    side_dark: (mask: _portable("transitions/side-dark-mask.svg"),),
    journey: (mask: _portable("transitions/journey-mask.svg"),),
    opener_ritual: (mask: _portable("transitions/opener-ritual-mask.svg"),),
    location: (
      mask: _portable("transitions/location-mask.svg"),
      band: _portable("transitions/location-band.svg"),
    ),
    incorporating_left: (mask: _portable("transitions/incorporating-left-mask.svg"),),
    incorporating_top: (mask: _portable("transitions/incorporating-top-mask.svg"),),
  ),
  branding: (
    cauldron: none,
    cauldron_light: none,
    litm: none,
    litm_light: none,
  ),
  backgrounds: (
    cover: _portable("backgrounds/cover.svg"),
    alternative_title: _portable("backgrounds/alternative-title.svg"),
  ),
)

// Normalize public media values without losing Typst 0.15 path identity.
// Prebuilt content controls its own sizing; paths and legacy strings receive
// the requested image sizing here. Strings remain useful in clone-local code,
// while package callers should construct project-owned media with `path(...)`.
#let asset-media(value, width: auto, height: auto, fit: "cover", label: "media") = {
  let kind = type(value)
  assert(
    kind in (content, path, str),
    message: label + " must be content, a path, or a path string",
  )
  if kind == content {
    value
  } else {
    image(value, width: width, height: height, fit: fit)
  }
}

// Outside `litm-book`, public components use the portable provider. The clone
// workflow explicitly passes the project-owned provider generated at
// assets/full.typ.
#let litm-assets = state("litm-assets", portable-assets)
