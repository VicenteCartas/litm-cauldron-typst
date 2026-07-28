# Typst Universe migration plan

This document tracks the work required to support two distributions from one
codebase:

- The existing clone-based workflow, with local Python extraction, generated
  licensed assets, and the bundled OFL fonts.
- A portable Typst Universe package and template that compiles without local
  setup, bundled fonts, or restricted assets.

The shared Typst implementation and public API remain canonical. The Universe
distribution is generated from this repository rather than maintained as a
separate implementation.

## Verified constraints

- Typst Universe packages may include required image assets, including SVGs,
  when their redistribution terms are documented and permitted.
- Universe packages may not include font files. The portable template must use
  available fallback fonts and document how users can install the preferred
  families.
- Universe cannot run the Python extraction pipeline or an installation hook.
- A template must compile immediately after `typst init` and must import its
  library with a full versioned `@preview/...` package specification.
- Package code cannot construct paths into the user's project. With Typst 0.15
  or newer, the project can create a resolved `path(...)` and pass it into the
  package. Passing prebuilt image content also works.
- `transition-art` accepts Typst 0.15 project paths by reading and embedding
  their bytes through the `@preview/based:0.2.0` encoder.
- Published package versions are effectively immutable. Fixes require a new
  semantic version.
- The original source had 42 hard-coded `/assets/...` literals. Step 8 reduces
  the package source to zero; media now comes from the selected provider or an
  intentional procedural/user-art fallback.
- Portable SVGs must be original substitutes. Tracing or simplifying official
  artwork may still create a derivative work and does not establish permission
  to redistribute it.

## Distribution model

Use one repository, one shared implementation, and two starters:

1. `template/main.typ` remains the clone-based starter.
2. A Universe starter uses a versioned `@preview/...` import and portable
   assets by default.

Both visual modes implement the same asset-provider schema:

- `portable-assets` points to original SVG substitutes distributed with the
  Universe package.
- `full-assets` is generated locally by `scripts/setup-assets.py` and points to
  the extracted PNG/JPG assets.

Switching providers should not require changing document content or component
calls.

## Work plan

### 1. Isolate development

- [x] Create and switch to the `universe-portable` branch.
- [ ] Keep `main` stable until both local and Universe test matrices pass.

### 2. Inventory the asset contract

- [x] Catalog every hard-coded asset reference and its callers. See the
  [asset contract](TypstUniverseAssets.md).
- [x] Group assets into page rules, inline icons, frames/backgrounds,
  transitions, logos, and sample illustrations.
- [x] Assign one stable provider key to every reusable runtime asset.
- [x] Mark each asset as portable SVG, procedural fallback, user-supplied only,
  or full-workflow only.

### 3. Introduce the asset provider

- [x] Add the complete shared asset schema in `src/assets.typ`.
- [x] Export `portable-assets` through `lib.typ`.
- [x] Thread scoped provider state through `litm-book` and migrate the first
  footer, H3-rule, weakness-chevron, and narration-frame slice. Step 8 completes
  the remaining component migrations.
- [x] Avoid file-existence detection; choose behavior from explicit provider
  values.

### 4. Generate the full local provider

- [x] Extend `scripts/setup-assets.py` to write `assets/full.typ` and fail if
  any of its 95 outputs are missing.
- [x] Construct Typst 0.15 `path(...)` values in the generated project file.
- [x] Update the clone starter and full showcase to use `full-assets`.
- [x] Preserve the current generated filenames and extraction pipeline.

### 5. Adopt Typst 0.15 paths

- [x] Add `compiler = "0.15.0"` to the package manifest.
- [x] Accept `path`, `content`, and safe legacy string inputs for ordinary media
  APIs. `transition-art` remains the explicit Step 6 exception.
- [x] Document that external project assets should be passed as resolved paths
  or image content.

### 6. Refactor `transition-art`

- [x] Remove the `str(path)` conversion.
- [x] Read and embed resolved art and mask bytes in the generated SVG, using
  the plugin-backed `@preview/based:0.2.0` encoder rather than an impractical
  pure-Typst byte loop.
- [x] Separate transition geometry from provider-supplied masks and bands.
- [x] Test project-owned art with a package-owned portable SVG mask.
- [x] Test project-owned art with a project-owned full PNG mask.

### 7. Create original portable visuals

- [x] Heading brushes and footer rule.
- [x] Weakness chevron and limit shield.
- [x] Might glyphs and success/consequence markers.
- [x] Sidebar divider and section separators.
- [x] Narration and card frames.
- [x] Original transition masks with the same canvas geometry as the full
  presets.
- [x] Generic paper treatment and art placeholders where needed.
- [x] Document that these files are original portable substitutes covered by
  the repository license.

Do not recreate official logos, illustrations, distinctive botanical
decorations, exact torn-paper contours, or masks traced from the source.

### 8. Remove unconditional asset loads

- [x] Make `litm-book` compile with portable assets only.
- [x] Make every exported component compile with its portable provider value or
  an intentional procedural fallback.
- [x] Remove eager font-dependent placeholder evaluation.
- [x] Add useful errors when a component explicitly requires user-supplied art.

### 9. Add portable typography

- [x] Define fallback font families that compile in the Typst web app without
  uploaded fonts.
- [x] Keep the preferred LitM font mapping for the clone/full provider.
- [x] Document the expected fidelity difference.
- [x] Ensure a copied-package portable starter has no unknown-font warnings;
  the actual `typst init` check remains in Step 16.

### 10. Preserve full fidelity

- [x] Compile the clone starter with generated assets and bundled fonts.
- [x] Keep the full showcase at 41 pages.
- [x] Compare representative pages after each shared API migration.
- [x] Confirm that choosing `full-assets` restores every extracted visual.

### 11. Add Universe source files

- [x] Add a Universe-specific manifest, README, starter, and thumbnail source.
- [x] Use an absolute versioned package import in the Universe starter.
- [x] Keep the initialized content similar to the clone starter.
- [x] Do not include fonts, extraction scripts, generated full assets, private
  references, or the full-fidelity showcase in the package bundle.

### 12. Generate the distribution

- [x] Add `scripts/build-universe-package.py`.
- [x] Copy the shared runtime source, portable assets, Universe metadata,
  starter, license, thumbnail source, and thumbnail PNG when available into
  `dist/universe/`.
- [x] Ignore generated `dist/` output.
- [x] Fail the build on fonts, restricted assets, hard-coded local paths, or
  unexpected files.
- [x] Add `--check` so CI can verify generated output against source inputs.

### 13. Choose the package name

- [x] Select a short name that follows Universe's unique-prefix naming rule for
  unofficial entity templates.
- [x] Check existing packages and open submissions immediately before use.
- [x] Update the manifest, starter import, README examples, thumbnail metadata,
  and tests together.

The selected name is `soulguard-litm`: `soulguard` identifies the reusable Soul
Guardian Games package family, while `litm` is the descriptive entity suffix.
The published package index and open submissions had no `soulguard` or
`soulguard-litm` collision when checked on 2026-07-20.

### 14. Set package and template licensing

- [x] Keep the shared library and original SVGs under MIT unless requirements
  change.
- [x] License copied starter files under MIT-0 or 0BSD so generated documents
  do not carry an attribution obligation.
- [x] Use an accurate SPDX expression in the Universe manifest.
- [x] Explain the file-level license split in the package README.

### 15. Create the thumbnail

- [x] Render exactly what a freshly initialized portable template produces.
- [x] Use PNG or lossless WebP with a long edge of at least 1080 px.
- [x] Keep it below 3 MiB.
- [x] Do not reference the thumbnail from runtime package files.

### 16. Build the test matrix

- [x] Clone starter compiles to one page.
- [x] Full showcase compiles to 41 pages.
- [x] Package import succeeds without fonts or project assets.
- [x] `typst init` succeeds in an empty directory.
- [x] Initialized template compiles without system fonts.
- [x] Portable smoke document exercises all asset-backed public components.
- [x] Full-provider smoke document exercises the same API.
- [x] `transition-art` accepts project paths across the package boundary.
- [x] Universe bundle contains no fonts or restricted assets.
- [x] Package README examples use the exact release version and compile.

### 17. Submit and release

- [ ] Build `dist/universe/` from a tagged repository state.
- [ ] Copy it into `packages/preview/<name>/<version>` in a fork of
  `typst/packages`.
- [ ] Run `typst-package-check` and local package tests.
- [ ] Open a submission PR using the official checklist.
- [ ] After acceptance, create matching GitHub and Universe versions.

## First milestone

Complete a small end-to-end slice before drawing the full portable asset set:

1. Define the complete provider schema.
2. Add original portable footer-rule, heading-rule, weakness-chevron, and
   narration-frame SVGs.
3. Refactor `litm-book`, `weakness-tag`, and `narration` to use the provider.
4. Generate an initial `full-assets` provider.
5. Prove assetless package compilation and the unchanged 41-page showcase.

The milestone is complete. The four initial roles compile through a copied
package, and Step 7 expands the same provider boundary to 90 original SVGs.
