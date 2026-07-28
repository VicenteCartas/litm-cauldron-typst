# Portable visuals

This directory contains 90 original SVG substitutes for the portable Typst
package. They cover every substitutable non-branding value in `portable-assets`:
papers, rules, icons, frames, banners, flourishes, diagrams, transition media,
and abstract backgrounds.

The drawings are generated entirely from geometric primitives in
[`scripts/build-portable-assets.py`](../../scripts/build-portable-assets.py).
The generator does not read, trace, simplify, or transform the licensed
full-fidelity assets. Official logos, illustrations, botanical decorations,
and distinctive source contours are intentionally absent.

Regenerate or verify the committed files from the repository root:

```sh
python scripts/build-portable-assets.py
python scripts/build-portable-assets.py --check
```

The SVGs and their generator are covered by the repository's
[MIT license](../../LICENSE). Generated full-fidelity assets elsewhere under
`assets/` retain their source terms and remain git-ignored.
