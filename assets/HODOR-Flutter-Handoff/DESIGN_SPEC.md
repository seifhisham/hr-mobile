# HODOR — Design Spec for Flutter

The design system behind the new HODOR app UI. Use it with:
- `design/HODOR-App-Screens.html`: the live reference. Open it in Chrome to see every screen and all the animations.
- `screens/*.png`: static images of each screen, 390 pt wide at @2x.
- `flutter/`: starter theme and widgets that already implement the tokens below.

All sizes are logical pixels (Flutter `double`), measured on a **390 × 844** screen (iPhone 14/15).
**The redesign changes only the look.** Every screen keeps the same data, fields, actions and texts as the current app. The values in the mockups (names, dates, counts) are sample data.

---

## 1. Colour tokens

| Token | Hex | Use |
|---|---|---|
| `cyan` | `#00D8FF` | Brightest brand blue, highlights, gradient start |
| `sky` | `#00B4FF` | Links ("Privacy policy", "Clear filters", "FORGOT?"), gradient middle |
| `electric` | `#0030FF` | Gradient end, primary depth |
| `royal` | `#0021AD` | Deep blue for hero backgrounds and orbs |
| `ink` | `#040714` | Screen background |
| `text` | `#EAF2FF` | Primary text |
| `muted` | `#8C98B8` | Labels ("Email", "Shift hours"…) |
| `body` | `#AEB8D3` | Secondary paragraphs (HR note, biometric description) |
| `dim` | `#5F6B8C` | Placeholders, off-days |
| Late badge | text `#FFCB7A`, bg `#FFB43C` @14 %, border `#FFBE5A` @35 % | "Late" status |
| Danger | text `#FF9C9C`, bg `#FF5A64` @14 %, border `#FF7882` @35 % | "Sign out" |

**The app is dark only in this design.** The current app's light/dark toggle is kept as an icon, but no light theme has been designed yet.

## 2. Gradients

| Name | Angle | Stops |
|---|---|---|
| **Primary** (buttons, active chips, icon chips, workday pills, progress bar) | 120° (top-left → bottom-right) | `#00D8FF` 0 % → `#00B4FF` 35 % → `#0030FF` 100 % |
| **Hero card** (Home header, Attendance header) | 150° | `#0030FF` @70 % → `#0021AD` @55 % (at 55 %) → `#00B4FF` @35 % |
| **ID card** (Account) | 150° | `#0030FF` @78 % → `#0021AD` @62 % (at 55 %) → `#00B4FF` @38 % |
| **Glass surface** | 160° | white @12 % → white @4 % (at 45 %) → `#0030FF` @6 % |
| **Input / select fill** | 180° | white @7.5 % → white @3 % |
| **Gradient text** (e.g. "Standard workweek", KPI numbers, "December 2026") | 120° | Primary gradient via `ShaderMask` |

## 3. Typography

Use the `google_fonts` package.

| Style | Font | Size / weight | Use |
|---|---|---|---|
| Display | Quicksand | 46 / 700 | "8h 1m" |
| H1 | Quicksand | 32 / 700, height 1.15 | Page titles ("Attendance", "Account"…). On Log in it's 36. |
| H2 | Quicksand | 19–22 / 700 | Section titles ("Request type", "Needs your attention") |
| Name | Quicksand | 26 / 700 | Employee name on the ID card |
| Big number | Quicksand | 30–34 / 700 | Stats and KPIs |
| Value | Manrope | 15.5–16 / 800 | Field values |
| Body | Manrope | 14.5 / 600 | Subtitles |
| Label | Manrope | 12–13 / 700, colour `muted` | Field labels |
| Button | Manrope | 16–17 / 800 | Buttons |
| Small | Manrope | 11–12.5 / 600–800 | Nav labels, notes, badges |

## 4. Spacing, radius, elevation

- **Screen padding:** 18–20 horizontal. Content starts 62 below the top of the screen, under the status bar.
- **Gap between cards:** 12–14. **Section title:** 28–30 above it, 12 below it.
- **Card padding:** 20–22.
- **Radius:** hero and ID cards 30–32, glass cards 26–28, list tiles and tiles 24, inputs 20, selects 16–20, pill buttons 30 (fully round), chips 22, icon chip 11 on a 36 tile.
- **Card shadow:** `BoxShadow(color: black 30 %, blur 50, offset (0, 24))`.
- **Hero shadow:** `BoxShadow(color: #0030FF 35–40 %, blur 50–60, offset (0, 20–24))`.

## 5. Components

### 5.1 Background (every screen)
`ink` base, then:
- **Three blurred radial "orbs":**
  - A: 440 at top-right (-170, -170), `#0030FF` → `#0021AD` → transparent, 85 % opacity.
  - B: 340 at 42 % height, left -190, `#00B4FF` @45 %.
  - C: 380 at bottom-right, `#0030FF` @55 %.
  - All three are blurred with sigma ≈ 15.
- **Blurred light streaks** (soft curved blue/cyan lines).
- **Film grain** at 6 % opacity.

You can paint this with widgets (see `HodorBackground` in `flutter/hodor_widgets.dart`), or use `assets/background/hodor-bg@3x.png` as a static base with `BoxFit.cover` and animate only the orbs on top.

### 5.2 Glass card
- `ClipRRect` + `BackdropFilter(blur sigma 13)`.
- Glass gradient fill.
- 1 px white @15 % border.
- Inner top highlight: 1 px white @22 % (optional).

Variants: **Hero** (hero gradient, border white @22 %), **ID card** (ID gradient plus a large fingerprint watermark at 13 % opacity in the bottom-right corner).

### 5.3 Icon chip
Template: `assets/icons/_chip-template.svg`.

- A 36 × 36 tile inside a 48 box. When rendered at other sizes, scale everything proportionally.
- Primary gradient fill, radius ≈ 30 % of the tile.
- White top-half highlight (32 % → 0).
- 0.8 px white @35 % border.
- Glyph: white, 2 px stroke, about 61 % of the tile.
- Glow: `BoxShadow(#00B4FF @55 %, blur 18)`, which breathes (see §6).

Sizes used: 40–46 in rows, 42 in tiles, 48 in the Requests grid, 64 in the empty state, 34 in the login biometric buttons.

### 5.4 Primary button
- Height 56, fully round, primary gradient.
- Top-half white highlight 25 % → 0.
- Shadows: `#0078FF` @40 % blur 30 offset (0, 12) + `#00D8FF` @20 % blur 34.
- Optional 20 px white icon on the left.
- Log in only: on the right, a 30 px circle (white @20 %, border white @40 %) with an arrow inside.
- Light shine sweep (§6).

Danger variant ("Sign out"): danger colours above, no gradient.

### 5.5 Input field (Log in)
- Height 62, radius 20, field gradient, border white @12 %.
- Icon chip 42 on the left.
- Small label (11 / 700 `muted`) above the value (15 / 600).
- **Focused:** fill `#0A1230` @85 %, 1.5 px primary-gradient border, outer glow `#00B4FF` @25 % blur 26 plus a 4 px spread ring `#00B4FF` @12 %.

### 5.6 Select / dropdown
Height 50–58, radius 16–20, field gradient, value 14–15.5 / 800, chevron-down 18 on the right.

### 5.7 Info tile (Account)
Glass, radius 24, padding 16, min height 120. Icon chip at the top, label and value at the bottom.

### 5.8 List row (Account security list)
Padding 16, icon chip 46, title 15.5 / 800, chevron-right 18 `muted`, divider white @7 %. Sign out row: red tile 46 (danger colours) and danger text.

### 5.9 Toggle (Face ID / fingerprint unlock)
52 × 30, track white @10 % with a white @22 % border, knob 20 `muted`. On state: primary gradient track, white knob, glow `#00B4FF` @45 %.

### 5.10 Chips (Sales "Activity history")
Height 40, radius 22, white @5 % fill, white @16 % border.
- **Selected:** dark fill with a 1.5 px primary-gradient border, a cyan check icon and a glow.
- Rows scroll horizontally and fade out on the right edge.

### 5.11 Badges
- **Late:** pill, padding 6 × 14, late colours.
- **Active:** pill, `#00D8FF` @16 % fill, `#00D8FF` @50 % border, text `#BFF4FF`, an 8 px cyan dot that blinks.

### 5.12 Bottom navigation
- **Bar:** floating, inset 14 left and right, 26 from the bottom, height 76, radius 30. Gradient `#141C3C` @72 % → `#080C1E` @82 %, plus `BackdropFilter` blur 12 and a white @14 % border.
- **Items** (Attendance, Requests, Account, Sales): 62 wide, 20 px icon in a 34 × 34 tile (radius 12), label 11 / 800 `#A7B2CE`.
- **Active item:** the tile gets the primary gradient and a glow, and the label turns white.
- **Home (centre):** a 64 circle raised 34 above the bar. Fill `#0A1438` → `#050A1E`, border `#00D8FF` @45 %, a 6 px `ink` ring, glow `#00B4FF` @40 %, and a cyan house icon.

## 6. Motion

Suggested package: `flutter_animate`. Respect `MediaQuery.of(context).disableAnimations` and turn off all looping motion when it's true.

| Animation | Where | Spec |
|---|---|---|
| **Rise in** (entrance) | Every top-level block of a screen, then items inside grids and lists | Fade 0 → 1, translateY 18 → 0, scale 0.985 → 1. **750 ms**, curve `Cubic(0.2, 0.75, 0.25, 1)`. Stagger: blocks every **90 ms**; inner items start at 250 ms, every **55 ms**. Plays once when the screen opens. |
| **Orb float** | Background | Orb A: translate (-26, 22), scale 1.06, **11 s** ease-in-out, reverse-repeat. Orb B: (24, -30), scale 1.08, 13 s. Orb C: like A, 15 s. |
| **Streak drift** | Background | translate (-18, 12), **16 s**, reverse-repeat |
| **Button shine** | Primary buttons | A 70 px white @42 % band skewed -20° sweeps left → right. **4.8 s** loop: idle for the first 55 %, sweeps in the last 45 %. |
| **Chip glow** | Icon chips | Glow blur 6 → 13, opacity 40 % → 75 %, **3.6 s** loop. Offset alternate chips by 1.2 s. |
| **Nav active glow** | Active nav tile | Glow blur 18 → 26, **2.6 s** loop |
| **Home button glow** | Centre nav button | Outer glow 26 → 36, **3 s** loop |
| **Check-in pulse** | Home "Check in" | A ring that scales 0.9 → 1.15 while fading 1 → 0, **2.4 s** ease-out loop |
| **Shift bar fill** | Account schedule | Clip reveal left → right, **1.3 s**, delay 0.5 s |
| **Workday pop** | Account schedule | Each pill scales 0.6 → 1 and fades in, **0.5 s**, curve `Cubic(0.3, 1.6, 0.5, 1)` (overshoot). Starts at 0.6 s, one every 60 ms. |
| **Active dot blink** | "Active" badge | Opacity 1 → 0.35, **1.8 s** loop |
| **Caret blink** | Focused input | 1 s steps |
| **Press feedback** | Tiles, rows, chips | Scale 0.97 on tap down, 150 ms (the web mock shows hover; use press feedback on mobile) |

**Performance:** keep `BackdropFilter` to the visible cards, and wrap the looping glows in `RepaintBoundary`. On low-end Android, consider swapping the live orbs for the static background PNG.

## 7. Screens

### 7.1 Log in (`screens/01-login.png`)
- **Top:** HODOR logo (left) and the theme toggle (moon icon, glass circle 44).
- **Glass card:**
  - "HODOR" gradient label, title "Log in", subtitle.
  - Fields: Company code, Email, Password (with show/hide eye).
  - "FORGOT?", then the primary **Sign In** button with the arrow.
- **Below the card:** HR note, "Privacy policy" link.
- **No bottom nav.**

> ⚠️ The mock also shows **Remember me** and **Face ID / Fingerprint** buttons. The current app's login screen does not have them; the app only has biometric unlock as a setting under Account. **Confirm with product before building these.**

### 7.2 Home (`screens/02-home.png`)
- **Hero card:** app icon + company name, bell, avatar (initials, gradient ring), "Good afternoon, {name}", date.
- **Glass card:**
  - Assigned shift (icon chip + time) │ status dot + "Not checked in".
  - Branch name.
  - **Check in** button: a 158 gradient circle in rings with the pulse.
  - Location instructions text.
- **"Needs your attention":** glass row with a check-circle chip and a message.

### 7.3 Attendance (`screens/03-attendance.png`)
- **Hero card:** title, sun and bell buttons, "Completed time", big duration. Then a divider and 2 stats (Recorded visits, Late arrivals), each with an icon chip, number and label. Then the footer note.
- **"Recent attendance":**
  - Glass "Filter records" row (sliders chip, chevron).
  - Record card: date, Late badge, Arrival (log-in icon) / Departure (log-out icon) times, time zone, "Record details" expandable select.

### 7.4 Requests (`screens/04-requests.png`)
- **Header:** title, subtitle, full-width **New request** button.
- **"Request type":** one glass panel, 2 columns × 4 rows, hairline dividers. Each cell: icon chip 48 + label.
  - Normal vacation (palm), Sick leave (thermometer), Unpaid leave (cash-off), Urgent leave (warning triangle)
  - Excuse (hourglass), Mission (plane), Personal holiday (calendar-heart), Forgotten check-out (exit-question)
- **Filter card:** Status and Request type selects side by side, divider, "Clear filters" link on the right.
- **Empty state:** inbox chip 64 + "No requests yet…".

### 7.5 Account (`screens/05-account.png`)
- **Title** + sun and bell.
- **Employee ID card** ("EMPLOYMENT DETAILS"):
  - Active badge, avatar tile 76 (radius 24, gradient border), name, job title.
  - Dashed divider, then a 2 × 2 grid: Employee number, Department, National ID, Employment start date.
- **"Your employee profile":** Email row (full width), then a 2 × 2 tile grid: Company, Company code, Company timezone, Company date.
- **"Assigned schedule"** card:
  - Schedule name in gradient text.
  - Shift hours as a gradient bar with white end-knobs, start and end times, time zone.
  - Workdays as 7 pills (Sun–Sat; workdays use the gradient, the others are dim).
  - Grace period strip.
- **Security list:** Face ID / fingerprint unlock (toggle + description), Change password, Privacy policy, Sign out (danger).

### 7.6 Sales (`screens/06-sales.png`)
- **Title** + sun and bell.
- **Record completed work** primary button.
- **Month switcher:** a glass pill with chevrons and the gradient month text.
- **KPI glass panel:** 2 × 2 tiles (Meetings + viewings, Signed deals, Awaiting review, Returned) with gradient numbers.
- **"Performance breakdown & targets"** expandable row.
- **"Activity history":** 2 rows of filter chips (status, then type).

## 8. Icons

Files: `assets/icons/*.svg`. All use a 24 × 24 viewBox, 2 px stroke and `currentColor`, so recolour them with `ColorFilter` in `flutter_svg`. Most match **Lucide** icons, so `lucide_icons_flutter` is an alternative.

| File | Lucide equivalent | Used for |
|---|---|---|
| building | building-2 | Company, Company code (login) |
| mail | mail | Email |
| lock | lock | Password, Change password |
| eye | eye | Show password |
| moon / sun | moon / sun | Theme toggle |
| bell | bell | Notifications |
| arrowR | arrow-right | Sign In arrow |
| faceid | scan-face | Face ID |
| fp | fingerprint | Fingerprint |
| calendar | calendar | Shift, dates |
| calendarCheck | calendar-check | Recorded visits |
| calendarGrid | calendar-days | Nav: Attendance, schedule title |
| calHeart | calendar-heart | Personal holiday |
| clock | clock | Late arrivals, Grace period |
| login / logout | log-in / log-out | Check in, Arrival / Departure, Sign out |
| exitQ | *(custom)* | Forgotten check-out |
| sliders | sliders-horizontal | Filter records |
| checkCircle / check | circle-check / check | Caught up, selected chip |
| palm | tree-palm | Normal vacation |
| thermo | thermometer | Sick leave |
| cashOff | *(custom: banknote + slash)* | Unpaid leave |
| warn | triangle-alert | Urgent leave |
| hourglass | hourglass | Excuse |
| plane | plane | Mission |
| inbox | inbox | Empty state |
| user | user | Avatar, nav Account |
| hash | hash | Company code (Account) |
| globe | globe | Company timezone |
| shield | shield-check | Privacy policy |
| plus | plus | New request, Record completed work |
| home / file / trend | house / file-text / trending-up | Nav: Home, Requests, Sales |
| chev / chevL / chevR | chevron-down / -left / -right | Selects, month switcher, rows |

## 9. Logo

`assets/logo/hodor-logo.png` is the HODOR wordmark: a swoosh above "HOD" + fingerprint + "R".

**It was cut from a low-resolution image, so it's for placement only.** Get the vector logo (SVG/AI) from the designer for production. Use it on dark backgrounds with a soft cyan glow (`#00D8FF` @45 %, blur 14).
