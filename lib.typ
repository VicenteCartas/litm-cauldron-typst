// =============================================================================
// Legend in the Mist — Cauldron of Mist community template for Typst
//
// Usage:
//   #import "lib.typ": *
//   #show: litm-book.with(title: "My Adventure", running: "My Adventure")
//
// Compile with the bundled fonts:
//   typst compile --root . --font-path fonts your-file.typ output/your-file.pdf
// =============================================================================

#import "src/colors.typ": colors
#import "src/fonts.typ": fonts, weights, portable-fonts, full-fonts
#import "src/spacing.typ": spacing
#import "src/assets.typ": portable-assets
#import "src/elements.typ": (
	tag, power-tag, green-tag, story-tag, weakness-chevron, weakness-tag,
	status, limit-tag, inline-icon, icon, key-word,
	entry-title, themebook-title, kicker, lede, dropcap,
	narration, quote-note, sidebar,
)
#import "src/document.typ": litm-book, heading-rules, heading-rule, book-footer
#import "src/blocks.typ": (
	might-glyph, might-badge, themebook, question-list, checklist, weakness-line,
	theme-kit, story-theme, notched-box,
	action-grimoire-entry, rote, power, success, consequence, sparkle-badge,
	recipe, crafting, magic-intro, magic-entry, challenge, journey,
	action, sample, vignette, vignette-card, vignette-page, vignette-panel,
	trope, trope-card, trope-page,
	litm-table, oracle, d6-list,
	title-page, cover-page, chapter,
	transition-art, art-transitions, art-page,
	with-sidebar, sidebar-section, aside-note, icon-legend, tag-list,
	constellation,
)
