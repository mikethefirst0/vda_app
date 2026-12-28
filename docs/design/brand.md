# Brand: colours and app icon

Status: decided 2026-12-27 (autopilot Feature 2). Scope: default palette «Вишня»
and the launcher icon. Layout, reader page tones and other palettes are unchanged.

The app is independent and is not official ACA (ВДА) material. Nothing here copies
ACA logos, the triangle-in-circle mark, wordmarks or fonts. We take only the
general mood (warm burgundy, cream paper, gold accents) from public community
websites and draw our own mark.

## Sources (public pages, read 2026-12-27)

| Source | What was observed |
|---|---|
| [adultchildren.org](https://adultchildren.org/) (ACA WSO, English) | Theme CSS colours: burgundy `#7E171B` for links and accents, cream `#F9F5EE` for section backgrounds, gold `#E1A34B` for icon circles; fonts Open Sans and Caveat. |
| [adultchildren.ru](https://adultchildren.ru/) (РКО, Russian-speaking service structure) | Custom CSS over a WordPress theme: burgundy `#880016` for the site title and menu, logo in red on white. |
| [acawso.org](https://acawso.org/) | Not checked in this pass. |

These hex values are references only and are not used in the app.

## Chosen values

| Token | Hex | Name | Use |
|---|---|---|---|
| Seed | `#7A2E35` | «Вишня» (cherry) | Default palette seed in `lib/style.dart`; Android adaptive icon background `@color/opora_background`; start of the icon gradient. |
| Cream | `#F9F5EE` | Paper | Icon body/figure and highlight text on burgundy. Not a new app surface (the existing «Тёплый фон бумаги» switch stays opt-in). |
| Gold | `#E8B26A` | Warm gold | Icon head, leaves and accents. Decoration only, never body text on light surfaces. |
| Deep cherry | `#2B1215` | Shadow | End of the icon background gradient; dark-surface reference. |

The other palettes («Лес», «Лаванда», «Море», «Терракота») stay available in
Настройки → Внешний вид. A saved `_palette` always wins; users who never chose a
palette move to «Вишня» and can pick another one.

## Contrast (WCAG 2.1 relative luminance)

| Foreground | Background | Ratio | Result |
|---|---|---|---|
| `#7A2E35` seed | `#FFFFFF` | 9.25 | AA / AAA text |
| `#7A2E35` seed | `#F9F5EE` cream | 8.51 | AA / AAA text |
| `#E8B26A` gold | `#7A2E35` seed | 4.85 | AA text, graphical objects |
| `#F9F5EE` cream | `#7A2E35` seed | 8.51 | AA / AAA text |
| `#E8B26A` gold | `#2B1215` deep cherry | 9.17 | AA / AAA text |
| `#F9F5EE` cream | `#2B1215` deep cherry | 16.10 | AA / AAA text |
| `#E8B26A` gold | `#FFFFFF` | 1.91 | Decoration only, not text |
| `#E1A34B` site gold (reference) | `#FFFFFF` | 2.20 | Why we do not use it for text |

The app themes are generated with `ColorScheme.fromSeed`; `test/brand_test.dart`
checks AA contrast (4.5:1) for `primary`/`onPrimary` and `onSurface`/`surface`
in light and dark for every palette.

## Risk review: primary close to error

With a burgundy seed the generated `primary` sits near `error` in hue (light:
`#8F4A4E` vs `#BA1A1A`; dark: `#FFB3B5` vs `#FFB4AB`). Reviewed all places that
use colour as a signal:

- Timer page and floating bubble: expiry is not colour-only — the digits read
  `00:00`, the ring is empty, the page says «Время вышло» and the button becomes
  «Ещё раз»; the bubble has a state-aware semantics label. In dark mode the
  bubble ring colours are close, the digits and empty ring carry the state.
- Crisis and support actions are labelled buttons («Заполнить кризисную»,
  «Мне нужна поддержка», «Позвонить 112» with icon), not colour-coded.
- Destructive actions are text buttons with explicit labels («Удалить»,
  «Удалить книгу», «Удалить преамбулу») and a confirmation dialog.
- No icon-only control relies on colour alone.

## Icon

`assets/opora.svg` is redrawn in the new colours: a burgundy gradient background
(`#7A2E35` → `#2B1215`), a gold circle head, a cream figure with raised arms and
two gold leaves — the app's own "supported person / sprout" motif. There is no
triangle, no circle frame and no lettering.

Android adaptive icon: solid `#7A2E35` background (`values/colors.xml`), the
scaled PNG foreground (`opora_foreground.png`) and a white single-colour vector
`drawable/opora_monochrome.xml` declared in `mipmap-anydpi-v33/ic_launcher.xml`
for themed icons on Android 13+.

All raster sizes (assets, Android mipmaps, iOS AppIcon, Windows `.ico`) are
regenerated from the SVG; the SVG is the single source of truth.

The adaptive foreground (`opora_foreground.png`) is the mark group scaled into the
108 dp layer as `translate(143.36 147.32) scale(.72)` (SVG viewBox units), which
keeps it inside the 66 dp safe zone while filling the mask. `drawable/opora_monochrome.xml`
uses the same placement in the 108 viewport (`translate(15.12 15.54) scale(0.0759375)`).
`tool/icons.cjs` is not modified in this pass (changes under `tool/` are not
committed); when re-running it, use that transform for the adaptive foreground.
