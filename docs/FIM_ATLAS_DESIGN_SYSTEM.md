# FIM Atlas Design System

FIM Atlas is the shared visual system for Foreigner in Malaysia. Every screen
uses the same brand palette regardless of the user's nationality or selected
language. Country flags remain part of country-specific content, not the
application's primary theme.

## Brand palette

| Token | Hex | Usage |
|---|---|---|
| Midnight Slate | `#153047` | Primary brand and hero surfaces |
| Deep Teal | `#117C72` | Main actions and active states |
| Champagne Gold | `#C3A46A` | Restrained premium accent |
| Graphite Ink | `#182B36` | Main text |
| Soft Mist | `#F4F6F5` | Light app background |
| White | `#FFFFFF` | Cards and elevated surfaces |
| Slate Grey | `#657781` | Secondary text |
| Soft Border | `#E3E9E8` | Outlines and dividers |

Dark mode uses `#0B1820` for the background, `#12232E` for surfaces,
`#192F3B` for elevated surfaces, `#EAF0F2` for primary text and
`#24A394` for primary actions.

Semantic feedback colors are success `#23836D`, warning `#C18B3B`, and
error `#C3545C`.

## Typography by language

| Languages | Typeface |
|---|---|
| English, Malay, Indonesian, Filipino, Vietnamese, German, French, Spanish, Russian | Inter |
| Bangla | Noto Sans Bengali |
| Tamil | Noto Sans Tamil |
| Urdu | Noto Nastaliq Urdu |
| Hindi, Nepali | Noto Sans Devanagari |
| Burmese | Noto Sans Myanmar |
| Thai | Noto Sans Thai |
| Khmer | Noto Sans Khmer |
| Chinese | Noto Sans SC |
| Sinhala | Noto Sans Sinhala |
| Korean | Noto Sans KR |
| Japanese | Noto Sans JP |
| Arabic | Noto Sans Arabic |

The existing Noto Sans Bengali files stay bundled as an offline fallback. The
other font families use the `google_fonts` package and are cached on-device
after successful retrieval. Native Android font fallback remains available if
a user is offline before a font has been cached. For fully deterministic
offline production typography, bundle the approved font files and their OFL
licences in the app, then disable runtime fetching.

## Component rules

- Use 20px card corners, 14–16px control corners and an 8px spacing scale.
- Prefer subtle borders and low-elevation surfaces over heavy shadows.
- Use 400–500 for body copy and 600–700 for headings.
- Keep semantic status colors meaningful; do not use country flag colors as
  the application's primary theme.
- Preserve right-to-left direction and test Urdu and Arabic on narrow screens.
- Screens should consume shared theme and palette tokens instead of
  introducing unrelated one-off gradients or accent colors.
