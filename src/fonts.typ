// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Typography profiles and font-role helpers.
// =============================================================================

#let full-fonts = (
	body: "Labrada",
	display: "Texturina 12pt",
	blackletter: "UnifrakturCook",
	title: "IM FELL English",
	hand: "Caveat",
	hand_brush: "Caveat Brush",
	note: "Kalam",
	heavy: "Roboto",
)

// Typst embeds these families in CLI and web-app builds. The portable package
// can therefore compile without system fonts or uploaded font files.
#let portable-fonts = (
	body: "Libertinus Serif",
	display: "New Computer Modern",
	blackletter: "New Computer Modern",
	title: "Libertinus Serif",
	hand: "DejaVu Sans Mono",
	hand_brush: "DejaVu Sans Mono",
	note: "New Computer Modern",
	heavy: "DejaVu Sans Mono",
)

#let _font-roles = (
	"body", "display", "blackletter", "title",
	"hand", "hand_brush", "note", "heavy",
)

#let validate-fonts(profile) = {
	assert(type(profile) == dictionary, message: "typography must be a dictionary")
	assert(
		profile.keys().sorted() == _font-roles.sorted(),
		message: "typography must define body, display, blackletter, title, hand, hand_brush, note, and heavy",
	)
	assert(
		profile.values().all(value => type(value) == str),
		message: "typography role values must be font-family strings",
	)
	profile
}

#let litm-fonts = state("litm-fonts", portable-fonts)
#let font-family(role) = litm-fonts.get().at(role)
#let _role-text(role, body, ..args) = context {
	text(font: font-family(role), ..args, body)
}

#let font-body(body, ..args) = _role-text("body", ..args, body)
#let font-display(body, ..args) = _role-text("display", ..args, body)
#let font-blackletter(body, ..args) = _role-text("blackletter", ..args, body)
#let font-title(body, ..args) = _role-text("title", ..args, body)
#let font-hand(body, ..args) = _role-text("hand", ..args, body)
#let font-hand-brush(body, ..args) = _role-text("hand_brush", ..args, body)
#let font-note(body, ..args) = _role-text("note", ..args, body)
#let font-heavy(body, ..args) = _role-text("heavy", ..args, body)

// Weight names used across the template (Typst numeric weights).
#let w-regular = 400
#let w-medium = 500
#let w-semibold = 600
#let w-bold = 700
#let w-extrabold = 800
#let w-black = 900

// Public typography namespaces. Internal modules retain the direct constants.
// Backward-compatible namespace for authors explicitly selecting the preferred
// clone fonts. Document-wide selection uses `portable-fonts` or `full-fonts`.
#let fonts = full-fonts

#let weights = (
	regular: w-regular,
	medium: w-medium,
	semibold: w-semibold,
	bold: w-bold,
	extrabold: w-extrabold,
	black: w-black,
)
