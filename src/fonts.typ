// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Font families
//
// All families are open-source (SIL OFL / Apache) and bundled in /fonts.
// Compile with:  typst compile --font-path fonts your-file.typ
// =============================================================================

#let font-body = "Labrada" // serif body text
#let font-display = "Texturina 12pt" // high-contrast display serif (titles, labels)
#let font-blackletter = "UnifrakturCook" // H1 / themebook / chapter titles
#let font-title = "IM FELL English" // cover & chapter "SAMPLE TITLE" old-style serif
#let font-hand = "Caveat" // handwritten sidebar body
#let font-hand-brush = "Caveat Brush" // handwritten sidebar title
#let font-note = "Kalam" // narration boxes, GM notes, quotes
#let font-heavy = "Roboto" // heavy sans accents / bullet glyphs

// Weight names used across the template (Typst numeric weights).
#let w-regular = 400
#let w-medium = 500
#let w-semibold = 600
#let w-bold = 700
#let w-extrabold = 800
#let w-black = 900

// Public typography namespaces. Internal modules retain the direct constants.
#let fonts = (
	body: font-body,
	display: font-display,
	blackletter: font-blackletter,
	title: font-title,
	hand: font-hand,
	hand_brush: font-hand-brush,
	note: font-note,
	heavy: font-heavy,
)

#let weights = (
	regular: w-regular,
	medium: w-medium,
	semibold: w-semibold,
	bold: w-bold,
	extrabold: w-extrabold,
	black: w-black,
)
