---
name: Quire
description: A private diary shelf where notebooks stand as cloth-bound spines and loose pages lie on the desk below.
colors:
  paper: "#EADFCB"
  paper-raised: "#F1E8D6"
  ink: "#2B211A"
  ink-soft: "#6A5A4A"
  rule: "rgba(120, 90, 55, 0.22)"
  margin-line: "rgba(176, 96, 96, 0.40)"
  thread: "#8C7558"
  brass: "#8E6E2F"
  on-brass: "#F7F0E2"
  seal: "#8A1F24"
  seal-ink: "#F0D9B8"
  shelf: "#B89A6E"
  shelf-edge: "#8F7550"
  desk: "#D9C8A8"
  desk-lip: "#B59C74"
  shadow: "rgba(40, 26, 12, 0.25)"
  lamplight-paper: "#1C140F"
  lamplight-paper-raised: "#2A1F17"
  lamplight-ink: "#EADBC3"
  lamplight-ink-soft: "#B8A487"
  lamplight-rule: "rgba(234, 219, 195, 0.12)"
  lamplight-margin-line: "rgba(200, 120, 115, 0.30)"
  lamplight-thread: "#9C8566"
  lamplight-brass: "#C9A45C"
  lamplight-brass-lit: "#F0B85A"
  lamplight-on-brass: "#1C140F"
  lamplight-seal: "#A0262C"
  lamplight-shelf: "#4A3524"
  lamplight-shelf-edge: "#33241A"
  lamplight-desk: "#261A12"
  lamplight-desk-lip: "#3A2819"
  lamplight-shadow: "rgba(0, 0, 0, 0.50)"
  lamplight-glow: "rgba(236, 164, 80, 0.22)"
  lamplight-vignette: "rgba(0, 0, 0, 0.35)"
  foil: "#D6B26A"
  foil-night: "#DDBB76"
  cloth-bottle-green: "#2F4A3A"
  cloth-burgundy: "#5E2330"
  cloth-tobacco: "#5E4128"
  cloth-slate: "#3B444D"
  cloth-navy: "#26324A"
  cloth-moss: "#3A4728"
  cloth-plum: "#4A2742"
  cloth-charcoal: "#2E2C2A"
  cloth-bottle-green-night: "#263D30"
  cloth-burgundy-night: "#4E1D28"
  cloth-tobacco-night: "#4F3622"
  cloth-slate-night: "#313941"
  cloth-navy-night: "#1F2A3E"
  cloth-moss-night: "#303B21"
  cloth-plum-night: "#3E2037"
  cloth-charcoal-night: "#262422"
  tab-ochre: "#DDBF8A"
  tab-sage: "#B9C7A8"
  tab-rose: "#DDB1A4"
  tab-slate-blue: "#B6C0CF"
  tab-lavender: "#CBBFDB"
  tab-clay: "#D2A98E"
  tab-ochre-night: "#6E5532"
  tab-sage-night: "#4A5A40"
  tab-rose-night: "#6E4036"
  tab-slate-blue-night: "#43506A"
  tab-lavender-night: "#54476E"
  tab-clay-night: "#6A4530"
  tab-text-night: "#F1E4CC"
  pen-blue-black: "#24324F"
  pen-sepia: "#6B4A2B"
  pen-bottle-green: "#2E5A3F"
  pen-faded-violet: "#5B4A78"
  pen-blue-black-night: "#A9BCE0"
  pen-sepia-night: "#D7AF86"
  pen-bottle-green-night: "#94C9A5"
  pen-faded-violet-night: "#C2AEE3"
typography:
  display:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "30px"
    fontWeight: 500
    lineHeight: 1.2
  headline:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1.1
  app-title:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "24px"
    fontWeight: 600
    lineHeight: 1.1
  title:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "22px"
    fontWeight: 500
    lineHeight: 1.25
  title-sheet:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "18px"
    fontWeight: 500
    lineHeight: 1.6667
  body:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "18px"
    fontWeight: 400
    lineHeight: 1.6667
  body-small:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.45
  label:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "15px"
    fontWeight: 600
    lineHeight: 1.2
  meta:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.4
  spine-title:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "15px"
    fontWeight: 600
    lineHeight: 1
    letterSpacing: "0.5px"
  spine-count:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "12px"
    fontWeight: 600
    lineHeight: 1
    letterSpacing: "0.4px"
  tab:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "12px"
    fontWeight: 600
    lineHeight: 1
  ribbon:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "19px"
    fontWeight: 700
    lineHeight: 1.1
  margin-day:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1
  margin-note:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 2.5
  tool-letter:
    fontFamily: "Libre Caslon Text, Georgia, serif"
    fontSize: "22px"
    fontWeight: 500
    lineHeight: 1
rounded:
  sheet: "2px"
  cover: "3px"
spacing:
  tab-gap: "3px"
  spine-gap: "6px"
  xs: "8px"
  sm: "12px"
  md: "16px"
  gutter: "20px"
  section: "26px"
  rule-line: "30px"
  page-margin-rule: "48px"
  page-margin-column: "56px"
components:
  spine:
    backgroundColor: "{colors.cloth-bottle-green}"
    textColor: "{colors.foil}"
    typography: "{typography.spine-title}"
    rounded: "{rounded.cover}"
    width: "48px to 72px by page count; sealed 56px"
    height: "188px x format (0.86, 0.94, 1.0, 1.08) per book, scaled with text to 1.6x"
  desk-sheet:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.ink}"
    typography: "{typography.title-sheet}"
    rounded: "{rounded.sheet}"
    padding: "5px 16px 3px 30px"
  ribbon-button:
    backgroundColor: "{colors.brass}"
    textColor: "{colors.on-brass}"
    typography: "{typography.ribbon}"
    width: "54px"
    height: "96px plus the bottom system inset"
    padding: "22px 0 0 0"
  ribbon-button-lamplight:
    backgroundColor: "{colors.lamplight-brass}"
    textColor: "{colors.lamplight-on-brass}"
  tag-tab:
    backgroundColor: "{colors.tab-ochre}"
    textColor: "{colors.ink}"
    typography: "{typography.tab}"
    rounded: "{rounded.cover}"
    padding: "0 8px"
  tag-tab-vertical:
    padding: "6px 3px 4px 3px"
  shelf-board:
    backgroundColor: "{colors.shelf}"
    height: "9px"
  desk:
    backgroundColor: "{colors.desk}"
    padding: "26px 16px 0 16px"
  app-bar:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    typography: "{typography.app-title}"
  snackbar:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.paper}"
    typography: "{typography.body-small}"
  page-sheet:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.sheet}"
    padding: "24px 20px 0 0"
  page-title:
    textColor: "{colors.ink}"
    typography: "{typography.display}"
  ink-checkbox:
    textColor: "{colors.ink}"
    rounded: "{rounded.sheet}"
    size: "17px in a 30px slot (0.57 of the rhythm); ~48px target via the blank line above"
  ink-strip:
    backgroundColor: "{colors.paper-raised}"
    height: "52px plus the thread and the bottom inset"
  ink-strip-tool:
    textColor: "{colors.ink-soft}"
    typography: "{typography.tool-letter}"
    size: "48px"
  ink-strip-tool-active:
    textColor: "{colors.ink}"
  ink-drop:
    size: "22px in the strip, 24px in the picker, 48px target"
  new-sheet:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.ink}"
    typography: "{typography.title-sheet}"
    rounded: "{rounded.cover}"
---

# Design System: Quire

## Overview

**Creative North Star: "A Private Archive, Bound by Hand"**

Quire is a study you can hold. Notebooks stand as cloth-bound spines on solid shelf boards, and loose pages lie as a casual, slightly turned stack on the desk below. There are two lights. Daylight is oatmeal paper. Lamplight is a walnut room lit by an amber glow from above, with darker edges. Bookcloth carries the color. Everything else is ink and paper, plus two strictly rationed materials: brass for hardware and wax red for seals.

Density is relaxed, and on a phone the physical feel never gets in the way. Every spine is a full touch target, and every object has a TalkBack label that speaks its plain facts (title, page count, sealed, pinned, tags). Spines and tabs grow with the phone's text size. Hand-made marks follow the living-ink principle: stitches, thread dashes, spine weave and the desk stack's turn and shift are seeded per object. They differ from one another but stay stable from frame to frame.

The world is the owner's pinned original design (Direction C "Archive" with lined paper, plus the Design DNA). The index-card world "Study Cards on a Ring" was tried and rejected because it drifted off the diary theme. Nothing from it carries forward.

**Key Characteristics:**
- Upright cloth spines whose width is the page count, with titles and Roman counts stamped in gold foil down the spine.
- Ruled loose pages with a faded-rose ledger margin, set on 30px lines.
- Binding thread, stitched in uneven dashes, is the only divider.
- Seal red only on wax seals. Brass only on hardware.
- One family: Libre Caslon Text.
- Lamplight is a lit room, not inverted colors.
- A page is one enlarged ruled sheet: unruled head, ruled body, writing exactly on the lines at any text size.

## Colors

The palette is warm paper and iron-brown ink. Eight saturated bookcloths carry the color, and two rationed materials (brass and wax) mark hardware and privacy.

### Primary
- **Bookcloth (eight cloths)** (`cloth-*`, each with a darker `-night` value): the notebook's identity, worn only on spines. They are bottle green, burgundy, tobacco, slate, navy, moss, plum and charcoal. Saturated cloth is where the Shelf's color lives.
- **Gold Foil** (`foil` by day, `foil-night`): spine titles, Roman counts, the inner frame (55% alpha) and the head and tail stitches (60% alpha). The foil passes 4.5:1 on every cloth in both lights (lowest is 4.61:1 on tobacco by day).

### Secondary
- **Hardware Brass** (`brass`; `lamplight-brass`; `lamplight-brass-lit` for the lamp when it's on): the drawing pin, lamp icon and the ribbon. By day the lamp and the brass are the same value, because the lit state only exists at night. Text on brass uses `on-brass` (4.19:1 by day, at 19px bold).
- **Wax Seal Red** (`seal`; `lamplight-seal`), with `seal-ink` for the pressed Q: wax seals and nothing else.

### Tertiary
- **Tag Tabs** (`tab-*`, six fills each with a `-night` value): ochre, sage, rose, slate blue, lavender and clay. By day they are muted fills with ink text. By night they are deep fills with `tab-text-night`. A tab always shows its name, so color is never the only signal.
- **Pen Inks** (five, each with a `-night` value): what the writer chooses for words on a page. Iron black is the default and is simply `ink` (no stored color); then blue-black, sepia, bottle green and faded violet (`pen-*`). The night values are lifted so each ink stays readable on the walnut sheet. Inks color words only, never chrome.

### Neutral
- **Oatmeal Paper** (`paper`) / **Walnut Room** (`lamplight-paper`): the room's ground, shared by the body and the transparent app bar.
- **Raised Sheet** (`paper-raised`): loose pages, popup menus and every Material surface container.
- **Iron-Brown Ink** (`ink`) and **Soft Ink** (`ink-soft`): text, with soft ink for dates and counts. The theme maps `error` to ink, so no red ever appears outside seals.
- **Rule** and **Faded-Rose Margin** (`rule`, `margin-line`): the 30px ruling and the ledger margin on sheets. The margin is pale and pink-leaning so it never reads as seal red.
- **Binding Thread** (`thread`): stitched dividers.
- **Shelf** / **Shelf Edge**, **Desk** / **Desk Lip**: the furniture planes. Boards get a darker front edge, and the desk gets a 5px top lip.
- **Wall**, **Wall Print** and **Grain** (Daylight), **Glow** and **Vignette** (Lamplight): the room. By day the wall (`wall`, a warm paper a step deeper than the sheets) is printed like a book's endpaper (`wall-print`, pale cream): a diamond lattice of 1px rules every 46px on both diagonals, a small dot at each crossing, and a ❦ fleuron in every cell, turned on alternate rows. No gradients by day. The print is lighter than the wall, so soft ink keeps 4.5:1 or better over it; the paper's fibre adds faint specks (`grain`). Sheets stay `paper-raised`, so they lift off the wall. By Lamplight the room is flat walnut with an amber glow centred above the screen top and darker edges from 62% radius outward. Status bar icons are ink by day, paper by night.

### Named Rules
**The Wax Only Rule.** Seal red appears on wax seals and nowhere else. That includes error states, which render in ink. Burgundy cloth and the rose and clay tabs are cloth and paper, not seal red, and they stay muted or dark.

**The Hardware Brass Rule.** Brass is for things made of metal: the drawing pin, the lamp and the ribbon. Spine lettering and frames are gold foil, a separate token. Never use brass for text color or for decoration.

**The No Red Ink Rule.** There are five pen inks and none of them is red. Red belongs to seals.

**The Control Contrast Rule.** Daylight brass is #8E6E2F, not the pinned #A5823F. On paper, #A5823F reaches only 2.71:1, which fails 3:1 for a control. #8E6E2F reaches 3.6:1.

## Typography

**Display Font:** Libre Caslon Text, variable, roman and italic, bundled under the OFL (Georgia, serif as fallback).
**Body Font:** Libre Caslon Text.

**Character:** A sturdy letterpress book serif used alone. Weight is set through the variable `wght` axis (400 to 700), and the italic is reserved for dates and counts.

### Hierarchy
- **Display** (500, 30px, 1.2): page titles.
- **Headline** (600, 28px, 1.1): Shelf section heads ("Pinned", "Notebooks", "Loose pages"), followed by an italic soft-ink count and a stitched thread.
- **App title** (600, 24px, 1.1): "Quire" beside the 30px wax seal in the app bar.
- **Title** (500, 22px, 1.25): screen headers.
- **Sheet title** (500, 18px, 30px line): loose-page titles, at most 2 lines, set on the ruling.
- **Body** (400, 18px, 30px line): writing. The 30px line is the lined-paper rhythm.
- **Body small** (400, 15px, 1.45): menus and snackbars.
- **Label** (600, 15px, 1.2): buttons.
- **Meta** (400 italic, 14px, 1.4; 30px line on sheets): dates and counts, in soft ink.
- **Spine title / count** (600, 15px / 12px, tracked 0.5 / 0.4, line 1): foil stamped, reading top to bottom.
- **Tab** (600, 12px, line 1): tag names.
- **Margin day** (600, 28px, line 1): the day numeral in a page's margin, over its month in Meta italic (three letters).
- **Margin note** (400 italic, 12px scaled, one rule per line): "edited" and the short edited time, set on the margin's first two rules in soft ink and shrunk to fit the column.
- **Tool letter** (22px, line 1): the ink strip's B (700), I (italic) and U (underlined).

On a page, Display sets the title at line height 1.2, and Body sets writing at 18px with the line height equal to the rhythm. The phone's text size is applied once, to both size and rhythm, and the editor is told not to scale again.

### Named Rules
**The One Family Rule.** Libre Caslon Text, and nothing else. Never let a system face stand in for display text.

**The Real Heading Rule.** Section heads are real headlines (28px, 600) with an italic count, never small, widely tracked capital labels.

**The Words-on-the-Line Rule.** On a page, the rhythm is 30px times the phone's text scale (scaled 18px / 18 × 30). Body line height, rules, checkbox slots and margin notes all use that one number, so words sit on the rules at every text size.

**The Down-the-Spine Rule.** Spine text is rotated a quarter turn clockwise so it reads top to bottom. The title ellipsizes on one line, and a long press shows the full name.

## Layout

The Shelf is a single scrolling column. It has a 20px gutter. Each section opens with a heading (26px above, 12px below), followed by items standing on a board. Spines fill each board left to right with a 6px gap and wrap to a new board when the next spine won't fit. Their order is fixed (oldest first), and items sit 24px in from the screen edge. Boards run 6px wider than the gutter on each side, and each board group has 18px below it. The desk is a full-bleed plane with 26px top and 16px side padding. Its sheets overlap by 22px, and each sheet's blank foot ("tuck") lies under the next sheet, so tabs peek over the edge and no title is ever covered. The desk shows up to 8 sheets, and after that an "All loose pages (n)" text button. The list ends with 120px plus the system inset of clear space so the ribbon never covers the last item.

The room background is screen-anchored, and the transparent app bar draws its own top slice of it, so there is no seam under the bar. A stitched thread sits 20px in from each side under the app bar. Sheets are ruled every 30px, with the margin line at x=18 and text starting at x=30.

A page is one sheet, at most 600px wide and centred, inset at least 10px from the screen sides and 14px below the app bar's thread, at least 0.8 of the screen tall, with tag tabs standing on its top edge 42px in. Its left 56px is the margin column, with the faded-rose margin rule at 48px; writing starts at 56px and stops 20px short of the right edge. The head (0.8 of the rhythm of paper, then the day and month in the margin beside the title) is unruled, like a ledger. Below an 18px gap the body is ruled on the rhythm, and the rules run across the margin column to the sheet's edges. After the last line, about 0.75 of a screen of ruled blank paper (rounded to whole rules) holds the end mark two rules tall; tapping it puts the caret after the last word. While writing, the ink strip sits between the sheet and the keyboard.

Until the first pages arrive from the store, the Shelf shows its furniture without counts or empty-state lines, so a slow start never reads as lost notes.

Motion follows the phone's "Remove animations" setting: pages fade instead of sliding, the theme switch is instant, and sheets appear without rising. Otherwise pages use Android's predictive back, so a back swipe previews the Shelf behind the page. See Motion.

## Motion

Handled paper: things move the way the object would in a hand. Paper slides and settles, a book comes off its shelf, wax presses, ink is drawn, thread is sewn. Nothing bounces, and nothing moves only to decorate.

- **Weight.** Arrivals decelerate (ease-out cubic) and settle without overshoot; leaving speeds up (ease-in). Exits take about two-thirds of the entrance.
- **From where it is.** A screen opens out of the thing tapped: a desk sheet or contents row grows into its page, a spine lifts 8px off its board (120ms) and opens into its notebook in its cloth colour, a new page rises from the ribbon. The screen behind stays still. 320ms open, 240ms back; a back swipe keeps Android's predictive back, any other return folds the screen back into its place.
- **Ink is drawn.** Ticking a checklist box draws the tick (about 150ms), then a stroke runs left to right through the item's words, line by line, to where the real strike lands and softens them (420ms in all).
- **Binding is sewn.** A new notebook's spine is stitched down both joints, top to bottom, then the thread sinks into the cloth (680ms). The two `thread` pulses land on the first stitch and the last.
- **Leaving.** An item sent to the Basket lifts 10px and fades (200ms), after any menu has finished closing, then the Undo slip rises from the foot (220ms in, 160ms out).
- **Light is slow, hands are quick.** Only the change of light takes 400ms; everything touched takes 320ms or less.

With "Remove animations": screens cross-fade, ticks and strikes appear complete, the seal and spines stay still, nothing is sewn, and deleting is immediate. Confirmations (the slip, the strike) still show.

The layout responds to text size. Spine height scales with the text scale (clamped 1.0 to 1.6), tab height is the scaled 12px plus 8, and the ribbon drops "New" and keeps only "+" when 19px text would render above 22px.

## Elevation & Depth

Depth here is physical. Things that stand or lie on something cast a soft, short shadow, and paper, text and thread stay flat. Spines take their roundness from a painted gradient, not from a shadow, and they stand on the board's shadow. Shadows are warm brown by day (`shadow`) and deep black by night (`lamplight-shadow`).

### Shadow Vocabulary
- **Board cast** (`0 4px 6px shadow`): under shelf boards, falling onto the wall.
- **Sheet resting** (`0 1px 1.5px shadow`, plus `1px 5px 12px` at 45% of the shadow alpha): loose pages on the desk.
- **Desk lip** (`0 -2px 6px shadow`): the desk plane meeting the room above.
- **Ribbon** (`-1px 2px 7px shadow`): the hanging ribbon.
- **Page sheet** (`0 1px 2px shadow`, plus `0 6px 14px` at 40% of the shadow alpha): the single page lying in the room. Deeper than a desk sheet because it lies alone and larger.
- **Wax** (black at elevation 1.6): seals stand slightly proud of the surface they're poured on.

### Named Rules
**The Resting Object Rule.** Shadows belong to objects resting on surfaces. They are soft, short and offset downward. They never sit under text or plain paper, and they never use a hard offset.

## Shapes

Edges are nearly square. Sheets have 2px corners (a page sheet rounds its top corners only; it runs off the bottom of the screen). Bottom sheets that rise from the screen edge are paper with 3px top corners, never a rounded Material pill. Spines and tag tabs have 3px top corners only, so they meet the board or sheet square. Wax seals are an irregular poured blob with a pressed ring, never a perfect circle. The ribbon is a straight strip with a 14px swallowtail notch cut into its top. Desk sheets each lie turned 0.4 to 1.4 degrees, left or right, and are shifted 0 to 24px sideways, seeded by their position in the stack.

## Components

### Spine (signature)
A notebook standing on the shelf.
- **Size:** width 48 to 72px, growing linearly up to 60 pages. A sealed spine is always 56px wide so its size never leaks. Height is 188px × a format stable per title (0.86 pocket, 0.94 octavo, 1.0 quarto, 1.08 tall), scaled with text size up to 1.6×.
- **Surface:** the cloth fill is overlaid with an uneven weave (threads at random strength, about 2.6 to 3.4px apart), a deep rounded-spine gradient (shade 38%, off-centre highlight 10%, shade 30%), and in Lamplight the lamp's glow falling on the top 45% of the book.
- **Binding:** two raised bands at 13% from head and tail (a 5px dark ridge with a light top edge, ruled in gold foil 5px either side), foil fillets 9px from each end, and a sewn headband of binding thread along the head, seeded per book.
- **Depth:** the book is seen slightly from above and to the left, so it shows three faces.
  - **Top face** (9px deep, in perspective): the front board's edge (cloth lightened 16%), the cream page block (`paper-raised`) with four leaf lines in `rule`, and the back board (cloth darkened 20%). In Lamplight the glow falls on it.
  - **Side face** (5px, receding up-right into the gap): cloth darkened 45%, lit at the top and shaded toward the foot.
  - **Spine:** the front face; its top meets the top face square-on, with no rounded corners.
- **Relief:** the raised bands are embossed (lit above, shaded below, with a 3px shadow beneath), and the foot darkens 28% over its lowest 14% where it meets the board.
- **Shadow:** each book casts onto the case back (3px right, 1px down, 6px blur, `shadow`).
- **Text:** the title (17, 600) between the bands, then the Roman page count (12) 10px after it, running down the spine. On one line the label scales down exactly to fit, never below 12; past that, the title takes two lines at 12, breaking only between words. A name is never cut mid-word. There is no count when the spine is empty or sealed.
- **Leaning:** the last book on a part-filled board leans on its neighbour (−0.09 rad about its foot), with room added so its top rests on the book beside it.
- **Sealed:** the seal (width + 10px) is poured across the spine at 7% height and overlaps both edges. The title area ends clear of the seal at every text scale.
- **Tag:** a vertical tag tab rises out of the page block, in front of the top face, so it is never hidden or clipped. The whole row reserves 46px of room only when some spine on it has a tag.
- **Pinned:** no mark. A pinned notebook stands on the Pinned shelf, which says it.
- **States:** an ink ripple on tap and a long-press tooltip with the full title.

### Bookcase
The notebooks stand in a case drawn in the books' own perspective: seen from slightly above and to the right, so depth runs up 9px and right 5px (the spines' 5 : 9). The case shows its top surface (lit, `shelf` toward white) and its outer right side (`shelfEdge` darkened), with 9px front faces of `shelf` for the uprights and top rail. Inside, the left wall runs back from lit to shaded and the back is solid (`shadow` over `shelfEdge` 42% at the top fading to `shelfEdge` 24%, mixed onto `wall` so the endpaper never shows through); the right wall and board undersides are hidden, as they would be. The top rail casts a 44px shadow down the back; each board below casts 34px onto the row beneath it. The whole case casts a soft shadow, side included. Boards span upright to upright and the bottom board is the case floor. Books start 10px inside the uprights. The Pinned top shelf stays outside the case.

### Desk Sheet
A loose page: raised paper with 30px ruling and the faded-rose margin. It holds the title, the italic date, and, on the right, a 30px wax seal when sealed. When pinned, a 16px brass drawing pin is pressed through its top left corner, on the first rule: a domed head lit from the top left, a pressed ring, a glint, and a small shadow cast down and to the right. Tag tabs stand on its top edge.

Pinned sheets (200px wide) are pinned up on the wall above the Pinned shelf, not stood on it. Each lies over the one before it, and every covered sheet keeps a strip in view just wide enough for its title (up to two lines), date and seal, never narrower than 88px, so every pin and title shows; the newest in a row lies on top in full. A row that would run past the screen starts another 22px below, so nothing slides sideways. Paper tops in a row line up (whether or not a sheet has tag tabs), so the pins make a level row, and each sheet hangs a touch askew from its pin (under a degree, stable per page). Strips grow with the text size. A pinned sheet's seal follows its title rather than the far edge, so it stays in its strip.

Pinned notebooks stand below the wall on free-standing boards, filled left to right in fixed order and wrapping to another board when the next spine won't fit, exactly as the bookcase fills its rows (the last book on a part-filled board leans on its neighbour).

### Tag Tabs
Index tabs along the top edge of a sheet. Each tag owns one of 5 cut positions, so a tag starts in the same column on every sheet. Tabs are sized to their name and never truncated. A tab that would collide steps right, keeping a 3px gap. The vertical variant reads top to bottom on a spine.

### Ribbon Button (primary action)
A grosgrain ribbon hanging from the screen's bottom edge, 20px from the right, in the FAB's place. It is 54px wide and shows 96px above the system inset, running down to the physical bottom edge. It has fine horizontal ribs every 2.2px and a satin sheen. It shows "+" (28px) and "New" in `on-brass`. A tap opens it, and so does an upward fling (velocity above 200). Its spoken label is "New page or notebook".

### Shelf Board and Desk
The board has depth in the same perspective: its top surface is a parallelogram rising 9px and shifting 5px right as it runs back, darker at the back (`shelf` toward `shelfEdge`) with a lit arris at the front lip; a free-standing board (the Pinned shelf) also shows its right end. Below that is a 9px front edge with a 3px darker bottom and the board cast shadow. Books stand on the top surface, about 4px back from the front lip. Inside the bookcase, rows stack with no gap: each row starts right under the board above, whose 34px shadow (`shadow` fading out) falls straight down the case back. The desk is its own plane with a 5px lip and an overlapping stack of sheets, newest first.

### Section Heading
A headline, an optional italic count 8px after it, then a stitched thread filling the rest of the row 14px after that. It is marked as a header for TalkBack.

### Stitched Thread
The only divider: 1.3px rounded dashes, each 7 to 10px long with 4 to 5.5px gaps, and a small random lift on each end. Each thread is seeded, so it looks different from other threads but stays stable.

### Wax Seal
The logo and the mark of every sealed item: an irregular wax blob with a darker die ring, a light catch on its lower edge, and a 700-weight Q in `seal-ink`.

### Page Sheet (signature)
One loose page, enlarged to the screen: raised paper with the page-sheet shadow, the faded-rose margin rule at 48px, and the rhythm ruling under the body. The margin column holds the day numeral over its italic month beside the title, then "edited" and the short time on the first two body rules. TalkBack hears one label for the margin ("Written Thursday, 8 October, edited now"). The title is a borderless field in Display; when empty it shows the date title in soft ink. The body is the rich-text editor with "Start writing…" as its soft-ink placeholder. Writing autosaves half a second after the last change and again on leaving, and a page left blank is discarded. The page menu is an ink overflow icon in the transparent app bar, with the stitched thread beneath.

### Checklist
A checklist line opens with an ink box: a 1.5px ink stroke with 2px corners, 0.57 of the rhythm square, centered in a rhythm-square slot. Checked shows a 1.9px ink tick, and the item's words are struck through in a 1.6px ink line while the words themselves soften to `ink-soft`. Unchecking lifts the strike.

Each checklist item has a blank ruled line above it, so items stay on the ruling and lists breathe. Taps in the checkbox column belong to the nearest box: on its line, up to 9px below it, or in the blank line above it. That gives every box a target of about 48px tall without overlapping its neighbours. The box is announced as the item's own words with its checked state (for example "Sourdough loaf, checked").

### End Mark
A fleuron (❦) in `thread`, 22px, centered two rules tall just after the writing. It is decorative and hidden from TalkBack.

### Ink Strip
A quiet strip that exists only while the body has focus, sitting on top of the keyboard: raised paper with a stitched thread along its top edge, then five 48px tools spaced evenly across 52px. B, I and U are Caslon letters showing their own effect; then the current ink as a 22px drop; then the checklist icon. At rest a tool is soft ink. When on, it turns full ink with a short stitched underline (20px) beneath it, the world's own mark for "chosen". Each tool speaks its name and toggled state.

### Ink Picker
Tapping the drop swaps the strip's tools for the five inks as 24px drops, each a 48px target speaking the ink's name. The current ink carries a 2.5px ring. Choosing one inks the selection and returns to the tools.

### New Sheet
The ribbon's sheet: raised paper rising from the bottom with 3px top corners and a stitched thread where a drag handle would be (20px in, 14px above, 10px below). Its rows are an ink outline icon (a ruled sheet, a book) and a Sheet-title label: "New page", "New notebook".

### Account Screens
Sign-in, passphrase and offline share one cover: the room background, an 84px wax seal, "Quire" in Caslon 44, and a stitched thread, with the form below on a narrow column. The primary action is an ink-filled button (3px corners, 52px tall, paper text); secondary actions are soft-ink text buttons. Fields are underlined only, with italic soft-ink labels. The passphrase screen states plainly, in italic ink, that a forgotten passphrase cannot be recovered. A wrong passphrase reads "That isn't it." in ink, never red.

### Paper Sheets (Item menu, Seal, Unseal, Notebook, Tags, Move to…, Delete notebook, Confirm)
Every sheet is the New sheet's paper: 3px top corners, the stitched thread for a handle, the room dimmed behind. A sheet with a decision ends in two buttons, quiet soft-ink Cancel on the left and the ink-filled action on the right, both 52px. The item menu is headed by the item's full name (and its seal), then 56px rows with ink icons, the drawing pin for Pin and the wax seal for Seal, and a stitched thread above Delete and its small basket. Seal and Unseal centre a 56px wax seal: sealing presses it (scale and back, 600ms, `press` vibration); unsealing lifts and fades it; a wrong password shakes the field twice and says "That isn't it." in italic ink. Colour choices are drawn as what they colour: cloths as little spines with two gilt bands (four to a row), tag colours as index tabs (six to a row), in even columns across the sheet; the chosen one wears a 2px ink outline.

### Dragging and Selecting
Hold a desk sheet still: its menu. Hold and move: it lifts with a larger shadow and a slight tilt, its place fades to 30%, and a light vibration marks the lift. A sheet underneath gets a stitched outline and an ink slip at the foot of the screen says "Release to make a notebook"; a spine underneath glows with a 2.5px brass frame. In Select mode the bar reads "n selected" with Move to…, Delete and Make notebook, and chosen sheets wear a brass frame with a small brass check.

### Notebook Screen
A strip of the notebook's cloth beside its name in Headline, then "XII · 12 pages" in italic soft ink, its tags, and a stitched thread. Contents rows are 56px: the folio ("f.12", italic soft ink, a 13px drawing pin before it when pinned), the title, dot leaders in thread colour from the end of the title's last line to the date. Pinned rows come first, closed by a stitched thread. The ribbon writes a new page straight into the notebook.

### Lists (Index, Basket, All loose pages)
Rows of title over an italic soft-ink detail line, a seal at the end when sealed. Section labels are Title Large with the binding thread running out. Index marks each match with a brass highlight at 30%. The Basket's row ends with an ink Restore and a menu for Delete forever; "Empty basket" sits under a stitched thread.

### Settings
Section labels with threads; the light is an ink segmented control (Automatic, Daylight, Lamplight, 3px corners); switches are ink tracks with paper thumbs.

### Launch Screen and Icon
The launch cover is the account cover without the form: the seal presses on (scale 1.25 to 1 and fade in), holds, then the cover lifts away in 1.3s, still when animations are removed; Settings can turn it off. The launcher icon is the same wax seal on Quire's paper, rendered from the app's own painter (tool/make_icon*).

### Navigation
The app bar is transparent over the room, so there is no fill and no elevation. It holds the 30px seal and "Quire", followed by the lamp (brass, or lit brass when Lamplight is on), Index (search), and an overflow menu with Basket, Settings and Sign out. A stitched thread runs beneath it. Icons are ink, except the lamp.

### Snackbar
A floating snackbar with an ink fill and paper text.

## Do's and Don'ts

### Do:
- **Do** give each notebook one of the eight cloths, and stamp its title and Roman count in foil, reading top to bottom.
- **Do** make spine width follow the page count (48 to 72px), and hold sealed spines at 56px.
- **Do** use the stitched thread for every divider, seeded so each one differs.
- **Do** set sheet text on the 30px ruling, with the faded-rose margin at 18px.
- **Do** give resting objects soft, short, downward shadows, using the shadow token for the current light.
- **Do** render Lamplight as a lit room: walnut ground, amber glow from the top, darker edges.
- **Do** keep every spine at least 48px wide and let spines, tabs and the ribbon respond to text size.
- **Do** set page writing on one rhythm (30px × text scale) and apply the text scale once, so words, rules, checkboxes and margin notes stay on the lines.
- **Do** keep a page's head unruled and rule its body, with the rules running across the margin column.
- **Do** show formatting only while writing, in the ink strip above the keyboard, and mark a chosen tool with full ink and a stitched underline.
- **Do** strike checked items in ink and soften their words.
- **Do** open a screen out of the object that was tapped, and draw ink and thread rather than switching them on.

### Don't:
- **Don't** use seal red anywhere except wax seals, including errors.
- **Don't** use brass for anything but hardware (drawing pin, lamp, ribbon). Foil is for lettering.
- **Don't** lay notebooks out as a list or grid of rounded note cards. They stand as spines on boards.
- **Don't** use small, widely tracked capital labels for section heads.
- **Don't** add a second typeface or fall back to a system display face.
- **Don't** draw a perfectly circular seal or perfectly regular stitches.
- **Don't** offer red ink, or let pen inks color anything but words.
- **Don't** give bottom sheets rounded Material corners or a drag-handle pill. They are paper with a stitched thread.
- **Don't** use bounce, elastic or overshoot curves, page curls, parallax, or staggered list entrances.
- **Don't** bring back anything from the rejected "Study Cards on a Ring" world (index cards, binder rings, teal box).
