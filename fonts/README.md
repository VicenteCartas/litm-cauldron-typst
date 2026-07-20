# Bundled fonts

All fonts here are free/libre and licensed under the **SIL Open Font License,
Version 1.1** (see [OFL.txt](OFL.txt)). They are bundled so the template
compiles out of the box. Compile with `--font-path fonts`.

| Family | Role in the template | Author / source |
| --- | --- | --- |
| **Labrada** | Body text and most paragraph styles | Omnibus-Type — <https://github.com/Omnibus-Type/Labrada> |
| **Texturina 12pt** | Display serif: titles, labels, tags | Omnibus-Type — <https://github.com/Omnibus-Type/Texturina> |
| **UnifrakturCook** | Blackletter H1 / themebook / chapter titles | j. 'mach' wust — <https://github.com/google/fonts/tree/main/ofl/unifrakturcook> |
| **IM FELL English** | Cover / chapter "title" old-style serif | Igino Marini — <https://github.com/google/fonts/tree/main/ofl/imfellenglish> |
| **Caveat** | Handwritten sidebar body | Google Fonts — <https://github.com/googlefonts/caveat> |
| **Caveat Brush** | Handwritten sidebar title | Google Fonts — <https://github.com/google/fonts/tree/main/ofl/caveatbrush> |
| **Kalam** | Narration boxes, GM notes, quotes | Indian Type Foundry — <https://github.com/google/fonts/tree/main/ofl/kalam> |
| **Roboto** | Heavy sans accents / bullet glyphs | Google Fonts — <https://github.com/googlefonts/roboto-3-classic> |

These are the same open-source families used by the official Cauldron of Mist
templates, so output matches the books without any paid or proprietary fonts.

## Portable profile

Typst Universe packages may not include font files. The exported
`portable-fonts` profile therefore maps the same semantic roles to families
embedded in Typst:

| Role | `full-fonts` | `portable-fonts` |
| --- | --- | --- |
| Body | Labrada | Libertinus Serif |
| Display | Texturina 12pt | New Computer Modern |
| Blackletter | UnifrakturCook | New Computer Modern |
| Cover title | IM FELL English | Libertinus Serif |
| Hand / hand brush | Caveat / Caveat Brush | DejaVu Sans Mono |
| Note | Kalam | New Computer Modern |
| Heavy | Roboto | DejaVu Sans Mono |

Portable mode needs no `--font-path`. It preserves readable role distinctions,
not exact glyph shapes or metrics, so wrapping and pagination can differ from
the full profile.

> Reserved Font Names (do not rename derivatives to these): `UnifrakturCook`,
> `IM FELL English Roman`. See the OFL for details.
