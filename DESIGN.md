---
name: Quire
description: A private box of index cards; ringing cards together makes a notebook.
colors:
  box: "#1E5B57"
  on-box-day: "#F2F7F5"
  on-box-night: "#EEF3F1"
  ground-day: "#DCE7E4"
  on-ground-soft-day: "#4F5653"
  on-ground-night: "#F0F4F2"
  on-ground-soft-night: "#C9D6D2"
  card-day: "#FBFBF8"
  card-night: "#123A37"
  ink-day: "#1E1B18"
  ink-soft-day: "#5A5650"
  ink-night: "#E9EDE9"
  ink-soft-night: "#AFC0BB"
  head-rule-day: "#D8343F"
  head-rule-night: "#DB7378"
  ruling-day: "#B9D3EC"
  ruling-night: "#2B5A60"
  stamp-day: "#5A3E9B"
  stamp-night: "#BFAEF0"
  seal-day: "#7E1F2A"
  seal-night: "#9A2B37"
  seal-letter: "#F3D9D3"
  steel-day: "#7C878A"
  steel-night: "#9AA7AA"
  shadow-day: "#0B2A272E"
  shadow-night: "#00000059"
  fab-night: "#E9E4D6"
  stock-ink-night: "#F2EFE8"
  stock-canary-day: "#F2D23C"
  stock-canary-night: "#6E5E16"
  stock-tangerine-day: "#F2A541"
  stock-tangerine-night: "#7A4C17"
  stock-salmon-day: "#F08A6C"
  stock-salmon-night: "#7E3B2C"
  stock-rose-day: "#EE9BB5"
  stock-rose-night: "#7A3A50"
  stock-lilac-day: "#B9A3E3"
  stock-lilac-night: "#4E3F7A"
  stock-sky-day: "#7FB6E8"
  stock-sky-night: "#2C5378"
  stock-mint-day: "#7FCFA8"
  stock-mint-night: "#255E48"
  stock-kraft-day: "#C9A06A"
  stock-kraft-night: "#634A2A"
  guide-manila-fill-day: "#E9D29A"
  guide-manila-text-day: "#6E5A24"
  guide-manila-fill-night: "#5E4E22"
  guide-manila-text-night: "#F3E7C2"
  guide-pink-fill-day: "#F4C2CF"
  guide-pink-text-day: "#7A3A4B"
  guide-pink-fill-night: "#6B3444"
  guide-pink-text-night: "#F7D9E1"
  guide-blue-fill-day: "#BFD8F2"
  guide-blue-text-day: "#2E5378"
  guide-blue-fill-night: "#2B4A6B"
  guide-blue-text-night: "#D6E6F7"
  guide-green-fill-day: "#C6E5C3"
  guide-green-text-day: "#2F5E2C"
  guide-green-fill-night: "#2E5530"
  guide-green-text-night: "#D7EED5"
  guide-lilac-fill-day: "#DCCFF1"
  guide-lilac-text-day: "#4F3C7A"
  guide-lilac-fill-night: "#46386E"
  guide-lilac-text-night: "#E6DDF7"
  guide-peach-fill-day: "#F6CDA9"
  guide-peach-text-day: "#7A4A22"
  guide-peach-fill-night: "#6B4426"
  guide-peach-text-night: "#F8DEC8"
typography:
  headline:
    fontFamily: "Literata"
    fontSize: "28px"
    fontWeight: 620
    lineHeight: 1.1
    fontVariation: "'wght' 620"
  wordmark:
    fontFamily: "Literata"
    fontSize: "26px"
    fontWeight: 640
    lineHeight: 1.15
    fontVariation: "'wght' 640"
  title:
    fontFamily: "Literata"
    fontSize: "18px"
    fontWeight: 500
    lineHeight: 1.25
    fontVariation: "'wght' 500"
  body:
    fontFamily: "Literata"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.5
    fontVariation: "'wght' 400"
  label:
    fontFamily: "Literata"
    fontSize: "15px"
    fontWeight: 600
    lineHeight: 1.2
    fontVariation: "'wght' 600"
  typed:
    fontFamily: "Courier Prime"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.2
    letterSpacing: "0.6px"
  typed-stamp:
    fontFamily: "Courier Prime"
    fontSize: "11.5px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "0.6px"
  typed-tab:
    fontFamily: "Courier Prime"
    fontSize: "11px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "0.2px"
  typed-count:
    fontFamily: "Courier Prime"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.2
    letterSpacing: "0.6px"
rounded:
  stamp: "3px"
  card: "4px"
  tab: "5px"
spacing:
  tab-gap: "3px"
  heading-gap: "10px"
  card-gap: "14px"
  row-gap: "16px"
  gutter: "20px"
  ruling-pitch: "22px"
  section: "28px"
components:
  app-bar:
    backgroundColor: "{colors.box}"
    textColor: "{colors.on-box-day}"
    typography: "{typography.wordmark}"
  app-bar-lamplight:
    backgroundColor: "{colors.box}"
    textColor: "{colors.on-box-night}"
    typography: "{typography.wordmark}"
  fab-new-page:
    backgroundColor: "{colors.box}"
    textColor: "{colors.on-box-day}"
    typography: "{typography.label}"
  fab-new-page-lamplight:
    backgroundColor: "{colors.fab-night}"
    textColor: "{colors.card-night}"
    typography: "{typography.label}"
  index-card:
    backgroundColor: "{colors.card-day}"
    textColor: "{colors.ink-day}"
    typography: "{typography.title}"
    rounded: "{rounded.card}"
    padding: "14px 16px 0 18px"
  index-card-lamplight:
    backgroundColor: "{colors.card-night}"
    textColor: "{colors.ink-night}"
    typography: "{typography.title}"
    rounded: "{rounded.card}"
    padding: "14px 16px 0 18px"
  notebook-cover:
    backgroundColor: "{colors.stock-sky-day}"
    textColor: "{colors.ink-day}"
    typography: "{typography.title}"
    rounded: "{rounded.card}"
    padding: "30px 12px 12px 14px"
    width: "132px"
    height: "156px"
  notebook-cover-lamplight:
    backgroundColor: "{colors.stock-sky-night}"
    textColor: "{colors.stock-ink-night}"
    typography: "{typography.title}"
    rounded: "{rounded.card}"
    padding: "30px 12px 12px 14px"
    width: "132px"
    height: "156px"
  date-stamp:
    textColor: "{colors.stamp-day}"
    typography: "{typography.typed-stamp}"
    rounded: "{rounded.stamp}"
    padding: "2px 6px 3px 6px"
  date-stamp-lamplight:
    textColor: "{colors.stamp-night}"
    typography: "{typography.typed-stamp}"
    rounded: "{rounded.stamp}"
    padding: "2px 6px 3px 6px"
  tag-tab:
    backgroundColor: "{colors.guide-manila-fill-day}"
    textColor: "{colors.guide-manila-text-day}"
    typography: "{typography.typed-tab}"
    rounded: "{rounded.tab}"
    padding: "0 8px"
  tag-tab-lamplight:
    backgroundColor: "{colors.guide-manila-fill-night}"
    textColor: "{colors.guide-manila-text-night}"
    typography: "{typography.typed-tab}"
    rounded: "{rounded.tab}"
    padding: "0 8px"
  section-heading:
    textColor: "{colors.ink-day}"
    typography: "{typography.headline}"
    padding: "28px 20px 10px 20px"
---

# Design System: Quire

## Overview

**Creative North Star: "The Card Box"**

Quire is a deep teal card box full of index cards. Every loose page is a bright ruled card with a red head rule; a notebook is a stack of cards threaded on a steel binder ring, its cover cut from one of eight flat colored card stocks. Features are office-supply objects with one fixed form each: guide-card tabs for tags, a violet rubber date stamp, a steel paperclip for pins, an oxblood wax seal pressed with a serif Q for sealed items.

The world runs in two light modes from one palette structure. Daylight sets white cards on a pale teal-grey ground under a teal app bar. Lamplight opens the box: the teal box itself becomes the ground, the app bar merges into it, and cards turn to dark teal stock lifted off it. Hierarchy comes from the type scale, not from containers: section heads sit straight on the ground with a typed count beside them, and the cards are the only boxes on screen.

Color is flat. There is no grain, no gradient, no glow, no paper texture. Depth is the small, soft shadow of a real card resting on a surface, and nothing more.

**Key Characteristics:**
- Deep teal card-box shell; the same teal in both modes.
- Bright ruled index cards: red head rule, pale blue ruling at a 22px pitch.
- Eight flat card stocks for notebook covers, each with a day and a night value.
- Literata for everything read; Courier Prime only for typed card details (dates, counts, tag names).
- Book objects drawn as vector shapes in palette colors, never as images or emoji.
- Notebook thickness is drawn from the page count, one 1px edge per page.

## Colors

A cool teal shell holding warm-white cards, with a small set of stationery inks (red rule, blue ruling, violet stamp, oxblood wax, steel) and two curated sets of colored stock.

### Primary
- **Card-Box Teal** (box): the app bar in both modes, the Daylight FAB, and the whole ground in Lamplight. The one constant across modes; it is the identity of the world.

### Secondary
- **Rubber-Stamp Violet** (stamp-day / stamp-night): date stamps, the text cursor, selection handles and text selection (at 28% alpha). Mapped to Material `secondary`.

### Tertiary
- **Oxblood Wax** (seal-day / seal-night, with seal-letter for the pressed Q): the wax seal and nothing else. It appears as the logo in the app bar and on every sealed item.

### Neutral
- **Teal-Grey Ground** (ground-day): the inside of the box behind the cards in Daylight. Text set directly on it uses ink-day and on-ground-soft-day.
- **Card Stock White / Night Stock** (card-day / card-night): index card faces and the page-edge stack under notebook covers. Mapped to every Material surface-container step.
- **Card Ink** (ink-day / ink-night, ink-soft-day / ink-soft-night): titles and body on cards; the soft ink is Material `outline` and `onSurfaceVariant`.
- **Head-Rule Red** (head-rule-day / head-rule-night): the 1.6px line under every card title.
- **Ruling Blue** (ruling-day / ruling-night): 1px ruled lines on cards, page-edge lines on notebook stacks, and Material `outlineVariant`.
- **Binder Steel** (steel-day / steel-night): binder rings and paperclips.
- **Lamplight FAB Cream** (fab-night): the primary action in Lamplight, carrying card-night as its ink so it holds 3:1 against both ground and cards.

### Card stocks and guide colors
- **Eight card stocks** (Canary, Tangerine, Salmon, Rose, Lilac, Sky, Mint, Kraft): notebook covers only. Day stocks carry ink-day; night stocks are the same hues at low value and carry stock-ink-night. Both pass 4.5:1. This is the full set users can pick from.
- **Six guide colors** (Manila, Pink, Blue, Green, Lilac, Peach): tag tabs only, each with a day fill/text pair and a night fill/text pair.

### Named Rules
**The Wax Is Sacred Rule.** Oxblood wax marks sealed items and the logo. It is never used as an accent, a button, a badge or an alert.

**The Same Box Rule.** Card-Box Teal is identical in Daylight and Lamplight. Mode changes swap the ground and the card stock, never the box.

**The Paired Value Rule.** Every stock, guide and ink color exists as a day/night pair, and a widget picks its value from the active palette. Never hard-code one mode's value into a widget.

## Typography

**Text Font:** Literata (variable, bundled, with its italic; weights set on the `wght` axis)
**Typed Font:** Courier Prime (Regular and Bold, bundled)

**Character:** Literata is a warm reading serif that carries titles, headings and the wordmark with the weight of print. Courier Prime is the catalog-card typewriter: it appears only where a card would be typed or stamped.

### Hierarchy
- **Headline** (620, 28px, 1.1): section heads set directly on the ground ("Pinned", "Notebooks", "Loose pages"), with a typed count (14px, on-ground-soft) on the same baseline 10px after.
- **Wordmark** (640, 26px, 1.15): the "Quire" app-bar title, after a 30px wax seal.
- **Title** (500, 18px, 1.25): index card titles (max 2 lines) and notebook cover titles (max 3 lines; a word is never broken, the title shrinks instead).
- **Body** (400, 15px, 1.5): snackbars and short UI text.
- **Label** (600, 15px, 1.2): the extended FAB label.
- **Typed** (Courier Prime, 11 to 14px, 0.6px tracking): date stamps (11.5px bold, uppercase), cover page counts (12px bold, uppercase), tag names (11px bold, 0.2px tracking, as typed), section counts (14px regular).

### Named Rules
**The Typewriter Rule.** Courier Prime is for typed card details only: dates, counts, tag names. Titles, headings, body text and buttons are always Literata.

**The Scale Not Boxes Rule.** Sections are separated by the 28px headline and space, never by a container, divider or tinted band.

## Layout

Phone, portrait, single column. Content sits on a 20px side gutter. Each section opens with 28px above its heading and 10px below it. Loose pages stack vertically with 14px between cards; notebooks run in a horizontal scrolling row with 16px between stacks, top-aligned so deeper stacks hang lower. The row height grows with the deepest stack and with tab headroom at large text sizes. The list ends with 112px plus the system inset of bottom space so the extended FAB never covers the last card at rest.

Card interiors follow the ruling: a 22px pitch, two ruled lines under the head rule, and the date stamp sitting on the first ruled line at the right edge. Ruled lines run to the card's edges, past its padding.

Tag tabs follow the phone's text size (tab height = scaled 11px + 8px), and every layout that stacks tabs above a card makes room for that height.

## Elevation & Depth

Depth is physical and small: cards rest on the ground with a soft two-layer shadow, never a hard or offset one. The app bar has no elevation and no scroll-under tint. The extended FAB uses Material elevation 3. Notebooks show depth as an actual stack of page edges under the cover, closed by a 1.5px shadow line.

### Shadow Vocabulary
- **Card rest** (`0 1px 2px shadow` + `0 4px 10px shadow at half alpha`): every index card. shadow-day is a teal-tinted dark at 18%; shadow-night is black at 35%.
- **Stack foot** (1.5px line in shadow color under the last page edge): the base of a notebook's page stack.

### Named Rules
**The Resting Card Rule.** Shadows describe a card lying on a surface: short, soft, downward. No glows, no colored shadows, no hard offset blocks.

## Shapes

Gently squared corners: cards and covers 4px, date stamps 3px, tag tabs 5px on the top corners only (a guide-card tab is flat where it meets the card). The page-edge stack under a cover has 3px bottom corners. Book objects are drawn vectors: the wax seal is an uneven pour, never a perfect circle, with a thin inner ring and a Literata Q; the binder ring is a 3.4px steel arc diving into a punched hole the color of the ground; the paperclip is a 1.7px steel stroke clipped over the card's top edge. The date stamp is tilted -2.2 degrees, as if pressed by hand.

## Components

### Buttons
- **Primary (extended FAB "New page"):** Material extended FAB with an add icon. Daylight: Card-Box Teal with on-box text. Lamplight: Lamplight FAB Cream with card-night text. Label typography, elevation 3.
- **App-bar actions:** Material icon buttons in on-box: lamp toggle (outline bulb in Daylight, filled bulb in Lamplight), Index (search), overflow menu (Basket, Settings). Every action carries a tooltip.

### Cards / Containers
- **Index card (loose page):** card stock, 4px corners, Card rest shadow, padding 14px top, 16px right, 18px left. Title row (with a 26px wax seal at the end when sealed), 10px space, the 1.6px red head rule, then two ruled lines with the date stamp. Ink ripple on tap. One TalkBack label carries title, type, sealed, pinned, edit date and tags.
- **Pinned:** the same index card with a 28px paperclip overhanging the top edge 18px from the right; long titles keep 24px clear of it.

### Signature Component: Ringed Notebook
A 132 x 156px cover in its card stock, 4px corners, padding 30px top, 12px right and bottom, 14px left. A binder ring sits at the top left through a punched hole; a pin's paperclip sits at the top right. The title is at the top, and the page count (typed, uppercase) or, when sealed, a 30px wax seal is at the bottom. Below the cover, the page stack is drawn one 1px edge per page in ruling color on card stock, up to 48 pages; past 48 a break mark (two short slashes) shows that the stack continues. Up to two tag tabs sit side by side on the cover's top edge to the right of the ring; tabs that don't fit drop out whole, and the label still lists every tag.

### Signature Component: Tag Tabs
Guide-card tabs standing on a card's top edge, filled in their guide color with the tag name typed in its paired text color, hugging the name with 8px side padding. Each tag owns a fixed cut position (one of five slots across the card), so the same tag lines up down a stack of cards; a tab that would collide steps right with a 3px gap. Names never clip.

### Signature Component: Date Stamp
A violet rubber stamp: 1.4px stamp-colored border, 3px corners, the date typed uppercase in bold Courier Prime, tilted -2.2 degrees.

### Signature Component: Wax Seal
The logo and the seal mark. Oxblood wax with a seal-letter Q in Literata 640. Labelled "Sealed" for TalkBack (excluded where it serves as the logo).

### Navigation
A Material top app bar in Card-Box Teal with no elevation: wax seal plus "Quire" wordmark at the left (16px title spacing), actions at the right. In Lamplight the bar is the same color as the ground, so the box reads as one continuous surface.

## Do's and Don'ts

### Do:
- **Do** pull every color from the active palette (QuirePalette, CardStock, GuideColor) so both modes stay paired.
- **Do** draw every feature as its book object: wax seal for sealed, paperclip for pinned, guide-card tab for tags, rubber stamp for dates, binder ring for notebooks.
- **Do** separate sections with the 28px headline and space, and keep the cards as the only boxes.
- **Do** draw a notebook's page stack from its real page count at 1px per page, with the break mark past 48. **Except sealed notebooks:** they all show the same plain 10px closed stack with no edge lines, so the drawing never reveals how many pages the seal is hiding.
- **Do** size tabs and covers from the phone's text size; shrink a cover title before breaking a word, and drop a whole tab before clipping a name.
- **Do** give every card and notebook one TalkBack label that says what the objects show.

### Don't:
- **Don't** use grain, paper texture, gradients or glows; every surface is flat color.
- **Don't** use oxblood wax for anything but seals and the logo.
- **Don't** set titles, headings, body text or buttons in Courier Prime.
- **Don't** wrap sections in tinted panels, bordered groups or dividers.
- **Don't** give the app bar elevation or a scroll-under tint.
- **Don't** use hard or offset shadows; a card rests, it doesn't float or stamp.
- **Don't** bring back the superseded "Archive" look (oatmeal paper, brass, a literal bookshelf).
