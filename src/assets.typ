// =============================================================================
// Legend in the Mist — visual asset providers
//
// `portable-assets` is the asset-free baseline for Typst Universe. Original
// portable SVGs will replace its `none` values incrementally.
//
// =============================================================================

#let portable-assets = (
  papers: (
    book: none,
    magic: none,
    journey: none,
  ),
  rules: (
    footer: none,
    heading_h2: none,
    heading_h3: none,
    magic_divider: none,
    theme_separator: none,
    challenge_section: none,
    challenge_section_wide: none,
    challenge_action: none,
    challenge_column: none,
    challenge_divider: none,
    sidebar: none,
    disclaimer: none,
    thaumaturgy_separator: none,
  ),
  icons: (
    named: (
      success: none,
      success_consequence: none,
      consequence: none,
      backpack: none,
      scratch: none,
      origin: none,
      adventure: none,
      greatness: none,
      dice: none,
      die_1: none,
      die_2: none,
      die_3: none,
      die_4: none,
      die_5: none,
      die_6: none,
      skippable: none,
      solo_coop: none,
      core_revelation: none,
      lore_revelation: none,
      secret_torch: none,
      countdown_limit: none,
      limit_shield: none,
    ),
    weakness_chevron: none,
    limit_badge: none,
    might_light: (
      origin: none,
      adventure: none,
      greatness: none,
    ),
    might_color: (
      origin: none,
      adventure: none,
      greatness: none,
    ),
    action_chevron: (
      up: none,
      down: none,
    ),
    challenge_cross: none,
  ),
  frames: (
    narration: none,
    narration_tall: none,
    theme: (
      origin: none,
      adventure: none,
      greatness: none,
    ),
    story: (
      origin: none,
      adventure: none,
      greatness: none,
      neutral: none,
    ),
    challenge: none,
    journey_notes: none,
    vignette_card: none,
    vignette_panel: none,
    cover: none,
    trope_card: none,
    thaumaturgy_card: none,
  ),
  banners: (
    action: (
      power: none,
      success: none,
      consequence: none,
    ),
    oracle_header: none,
    thaumaturgy: none,
  ),
  flourishes: (
    themebook: (
      green: none,
      red: none,
      blue: none,
      mustard: none,
    ),
    location_dark: none,
    location_light: none,
  ),
  diagrams: (
    constellation: none,
  ),
  transitions: (
    opener_thaumaturge: (mask: none,),
    trope: (mask: none,),
    side_standard: (mask: none,),
    side_shifted: (mask: none,),
    side_left: (mask: none,),
    side_dark: (mask: none,),
    journey: (mask: none,),
    opener_ritual: (mask: none,),
    location: (mask: none, band: none),
    incorporating_left: (mask: none,),
    incorporating_top: (mask: none,),
  ),
  branding: (
    cauldron: none,
    cauldron_light: none,
    litm: none,
    litm_light: none,
  ),
  backgrounds: (
    cover: none,
    alternative_title: none,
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

// Outside `litm-book`, public components use the asset-free provider. The clone
// workflow explicitly passes the project-owned provider generated at
// assets/full.typ.
#let litm-assets = state("litm-assets", portable-assets)
