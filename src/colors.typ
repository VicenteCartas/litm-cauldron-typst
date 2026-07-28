// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Color palette
//
// Values are the *rendered* sRGB equivalents of the InDesign CMYK swatches,
// sampled from the official "LitM Templates v4" PDF so screen output matches.
// =============================================================================

// --- Ink / browns -----------------------------------------------------------
#let ink = rgb("#000000") // body text
#let deep-brown = rgb("#302522") // H1 / darkest titles
#let dark-brown = rgb("#4f311d") // action samples, challenge name text
#let medium-brown = rgb("#724b32") // challenge role / type
#let gold-brown = rgb("#6e5a34") // mustard text: vignette title, labels
#let gold-rule = rgb("#946535") // decorative rules & flourishes

// --- Reds -------------------------------------------------------------------
#let dark-red = rgb("#762b2c") // H2, H3, sidebar title, drop cap, "Disclaimer"
#let dark-red-soft = rgb("#8b4c47") // H4 (Dark RED at ~80%)
#let red = rgb("#a13e29") // bright "RED" swatch / H5
#let adventure = rgb("#7d3c3d") // Adventure theme accent

// --- Theme-type colors (Origin / Adventure / Greatness) ---------------------
#let origin = rgb("#4d8061") // Origin theme green
#let origin-dark = rgb("#3b5a47")
#let greatness = rgb("#5c5c92") // Greatness theme blue-violet
#let greatness-dark = rgb("#3a3159")
#let consequences = rgb("#3a3159") // consequences purple

// --- Success / gold ---------------------------------------------------------
#let success-gold = rgb("#dd9328")
#let mustard = rgb("#6e5a34")

// --- Tag highlighter fills (the marker swipe behind tag words) --------------
// The source draws these as opaque underline strokes, so the value declared in
// the reference PDF and the value it renders to agree within a rounding step.
// Each one below is that measured colour.
#let tag-yellow = rgb("#efd693") // power tag (yellow)
#let tag-yellow-dark = rgb("#957338") // the same marker over the dark p37 banner
#let tag-green = rgb("#bccdb0") // green tag / status
#let tag-red = rgb("#d1a18d") // story tag (red)
#let tag-orange = rgb("#ecb985") // weakness tag
#let tag-negative = rgb("#c8a24e") // negative / inverted

// --- Paper & panels ---------------------------------------------------------
#let paper = rgb("#eae5db") // base page cream (sampled from the books)
#let paper-warm = rgb("#ece1d0") // warmer cream
#let panel-light = rgb("#d6d0c7") // light beige panel / muted text on dark
#let beige = rgb("#e9e4e0") // brighter "Beige" swatch: light title on dark (p37)
#let panel-taupe = rgb("#aa9b82") // taupe panel
#let panel-shadow = rgb("#8e7565") // deeper taupe

// --- Convenience: theme-type lookup -----------------------------------------
#let theme-color(kind) = {
  assert(type(kind) == str and lower(kind) in ("origin", "adventure", "greatness"),
    message: "theme-color: kind must be origin, adventure, or greatness")
  let k = lower(kind)
  if k == "origin" { origin } else if k == "adventure" { adventure } else if (
    k == "greatness"
  ) { greatness }
}

// Public palette namespace. Internal modules use the direct constants above;
// authors import only this record through lib.typ.
#let colors = (
  ink: ink,
  deep_brown: deep-brown,
  dark_brown: dark-brown,
  medium_brown: medium-brown,
  gold_brown: gold-brown,
  gold_rule: gold-rule,
  dark_red: dark-red,
  dark_red_soft: dark-red-soft,
  red: red,
  adventure: adventure,
  origin: origin,
  origin_dark: origin-dark,
  greatness: greatness,
  greatness_dark: greatness-dark,
  consequences: consequences,
  success_gold: success-gold,
  mustard: mustard,
  tag_yellow: tag-yellow,
  tag_yellow_dark: tag-yellow-dark,
  tag_green: tag-green,
  tag_red: tag-red,
  tag_orange: tag-orange,
  tag_negative: tag-negative,
  paper: paper,
  paper_warm: paper-warm,
  panel_light: panel-light,
  beige: beige,
  panel_taupe: panel-taupe,
  panel_shadow: panel-shadow,
  theme: theme-color,
)
