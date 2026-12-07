# HODOR — UI Redesign Handoff (Flutter)

This package holds the new visual design for the HODOR employee app: **Log in, Home, Attendance, Requests, Account, Sales**.

**The redesign changes only the look.** Every screen keeps the same data, fields, actions and texts as the current app. Names, dates and counts in the mockups are sample data.

## Start here

1. **Open `design/HODOR-App-Screens.html` in Chrome.** It's the live reference: all six screens, top to bottom, with every animation. Scroll down to see each screen's entrance animation.
2. **Read `DESIGN_SPEC.md`.** It has every token (colours, gradients, fonts, sizes, radii), each component, each screen's layout, the full animation table with durations and curves, and the icon mapping.
3. **Drop the `flutter/` files into the project.** They already implement the tokens and the main reusable widgets.

## What's inside

| Path | What it is |
|---|---|
| `design/HODOR-App-Screens.html` | Interactive reference of all screens + animations. Open it in a browser. |
| `screens/01-login.png` … `06-sales.png` | Full-length image of each screen at @2x (780 px wide). |
| `DESIGN_SPEC.md` | The design system and per-screen specs. |
| `assets/icons/*.svg` | Every icon used: 24 × 24, 2 px stroke, `currentColor` (tint in Flutter). |
| `assets/icons/_chip-template.svg` | How an icon chip is built: gradient tile + highlight + glyph. |
| `assets/background/hodor-bg@3x.png` | The screen background (orbs + light streaks) at 1170 × 2532, for a static or cheaper version. |
| `assets/logo/hodor-logo.png` | HODOR wordmark, **placement only**. Get the vector logo from the designer. |
| `flutter/hodor_theme.dart` | `HodorColors`, `HodorGradients`, `HodorText`, `HodorTheme.dark`, `HodorSize`, `HodorMotion` |
| `flutter/hodor_widgets.dart` | `HodorBackground`, `GlassCard` (+ `.hero`, `.idCard`), `IconChip`, `GradientButton`, `HodorNavBar`, `PulseRing`, `HodorIcon`, and the `.riseIn()` entrance animation |
| `flutter/example_requests_screen.dart` | One screen put together from those widgets, as a pattern to follow |

## Packages

```yaml
dependencies:
  google_fonts: ^6.2.1
  flutter_svg: ^2.0.10
  flutter_animate: ^4.5.0

flutter:
  assets:
    - assets/icons/
    - assets/background/
    - assets/logo/
```

Fonts: **Quicksand** (headings, numbers) and **Manrope** (everything else), both through `google_fonts`. Bundle them as assets if the app must work offline on first launch.

The Dart starter files were written against the APIs of these packages but have **not been compiled or run**. Expect small fixes.

## Open points to confirm with product / design

- **Log in:** the mock shows **"Remember me"** and **Face ID / Fingerprint** buttons, which the current login screen doesn't have. Confirm before building them; otherwise keep the login fields and actions as they are today.
- **Light mode:** only the dark theme is designed. The sun/moon toggle stays where it is today.
- **RTL / Arabic:** the layouts are designed LTR. If the app supports Arabic, mirror them with `Directionality`.
- **Logo:** replace `hodor-logo.png` with the vector source from the designer.
- **Performance:** `BackdropFilter` and the looping glows cost GPU. Wrap loops in `RepaintBoundary`, and on low-end Android consider `HodorBackground(useImage: true)`. Turn off looping motion when `MediaQuery.disableAnimations` is true; the widgets already do this.
