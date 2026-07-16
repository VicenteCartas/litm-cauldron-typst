// =============================================================================
// Legend in the Mist — Cauldron of Mist community template
// Vertical spacing scale, taken from the InDesign template (1 mm = 2.835 pt).
// =============================================================================
//
// How spacing works here, and why it differs from InDesign:
//
//   * InDesign ADDS a paragraph's SpaceAfter to the next paragraph's SpaceBefore.
//     Typst instead COLLAPSES adjacent block spacing to the LARGER of the two
//     (like CSS margins). So put the FULL gap you want in ONE property rather
//     than splitting it across the two neighbouring blocks.
//
//   * A block owns the space AFTER itself with `below:` (its InDesign SpaceAfter).
//     A heading or title additionally claims the space BEFORE itself with
//     `above:`, set to the whole lead-in gap — since Typst keeps the larger of
//     the two neighbours rather than their sum, `above` has to carry the full gap.
//
//   * Always use these POINT constants for block `above:` / `below:`, never `em`.
//     An em there resolves against the SURROUNDING font size, not the block's own
//     size, so e.g. `0.4em` after an 18 pt title collapses to a sliver. (Inside a
//     block that has already `set text(size: …)` a size-relative em is fine, but
//     prefer the named points so a value reads the same everywhere.)
//
//   * CRITICAL — between two blocks/paragraphs of body text the VISIBLE gap is
//     `spacing − leading`, because adjacent blocks have no leading between them
//     (baseline advance = line box + spacing, vs line box + leading within a
//     paragraph). So a gap equal to a bare constant barely shows: with leading
//     ~7 pt, a `space-md` (5.669 pt) block/paragraph spacing renders ~0 gap. To
//     leave a visible gap you must fold the leading back in. The body/heading
//     styles in document.typ are converted from the InDesign values this way —
//     see docs/InDesignConversionToTypst.md for the full method and the exact
//     leading/spacing/heading numbers. These constants are the InDesign
//     SpaceBefore/After amounts (the *visible* gaps); a bare constant is correct
//     only where there is no competing leading (e.g. space BEFORE a display face).
//
//   * A few display faces (blackletter, big drop-titles) draw glyphs outside
//     their line box, which visually eats the neighbouring gap. Reserve the real
//     glyph box with `top-edge` / `bottom-edge: "bounds"` on that text so the
//     spacing below still lands where these constants say it will.

#let space-xs = 1.417pt // 0.5 mm — tight bullet / list items, eyebrow -> title
#let space-sm = 2.835pt // 1 mm   — snug pair (a label sitting above its own box)
#let space-md = 5.669pt // 2 mm   — the visible gap after a body paragraph / entry title (set par/block spacing = leading + this)
#let space-lg = 8.504pt // 3 mm   — lead-in before a heading; gap between entries
#let space-xl = 14.173pt // 5 mm  — after a very large / chapter title

// Public spacing namespace. Values remain direct constants inside src/.
#let spacing = (
	xs: space-xs,
	sm: space-sm,
	md: space-md,
	lg: space-lg,
	xl: space-xl,
)
