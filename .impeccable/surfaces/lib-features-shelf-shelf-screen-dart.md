---
version: 1
slug: "lib-features-shelf-shelf-screen-dart"
primary_target: "lib/features/shelf/shelf_screen.dart"
related_targets: []
---

# Shelf (home)

**Scope:** the Shelf home screen and the visual world every other Quire screen inherits.
**Mode:** Operate.
**Job:** see notebooks and loose pages at a glance, start a page in one tap, and find, pin, group or seal items.
**Constraints:** PRODUCT.md. The owner pinned the original design (`docs/design/05–09`, Direction C + Design DNA); Impeccable is the craft bar.
**Memorable moment:** the Shelf literally is a shelf. Upright cloth spines stand on boards, their thickness is the page count, and loose pages lie casually on the desk below.
**Open decisions:** none.

## Direction contract

**THESIS:** Your notes live on a real bookshelf. Notebooks stand as cloth-bound spines on shelf boards, and loose pages rest on the desk beneath. It refuses the category default of a list or grid of rounded note cards, and the generic AI "cream page with a serif heading".

**OWN-WORLD:**
- **Paper:** oatmeal paper ground (#EADFCB) with raised sheets (#F1E8D6) and iron-brown ink (#2B211A).
- **Spines:** eight saturated bookcloth spines (bottle green, burgundy, tobacco, slate, navy, moss, plum, charcoal) with gold-foil titles and an inner foil frame.
- **Thread:** binding thread (#8C7558) is the only divider, stitched with uneven living-ink dashes.
- **Color discipline:** brass (#A5823F) only on hardware (drawing pin, lamp, ribbon). Wax-seal red (#8A1F24) only on seals.
- **Shelf boards:** solid planks with a cast shadow.
- **Lamplight:** a walnut room (#1C140F) lit by an amber glow from the top.
- **Type:** Libre Caslon Text throughout.

**STORY:** At a glance, the user sees their shelf and desk, knows where to add, find, group and seal, and feels this is their private study.

**FIRST VIEWPORT:**
- **Top bar:** the paper bar carries the wax-seal Q and "Quire", a brass lamp, Index and overflow, with a stitched thread beneath.
- **Pinned:** a top shelf of pinned items standing on a board.
- **Notebooks:** upright spines in their cloth, wrapping onto more boards as needed.
  - Width grows with page count (44–72dp).
  - The title and Roman count run top to bottom.
  - Stitch marks at head and tail.
  - Tag tabs stick up like bookmarks.
  - A sealed spine carries the seal, with fixed width and no count.
- **Loose pages:** casually offset sheets on the desk, each with tag tabs, title, italic date, and a seal or drawing pin.
- **Primary action:** a brass ribbon rising from the bottom-right edge (new page). It plays the FAB's role in position, size and behavior.

**FORM:** owner-pinned direction (the original design). No concept roll; seed key: none (pinned).

**FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
