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
**Constraints:** PRODUCT.md (vocabulary, seal privacy, accessibility, Material 3 structure on Android).
**Memorable moment:** binding. Dropping a loose page onto another threads a binder ring through both, and they become a notebook.
**Open decisions:** none for this surface.

## Direction contract

**THESIS:** Every page is an index card, and binding cards on a ring makes a notebook. It refuses the category default of a tonal grid of rounded note cards under a search bar.

**OWN-WORLD:**
- A deep teal card-box shell (#1E5B57) for the app bar and the Lamplight ground.
- Bright white card stock with a red head rule and pale blue ruling.
- Eight flat colored card stocks for notebook covers.
- Guide-card tag tabs stepped across card tops, a violet rubber date stamp, steel binder rings, and an oxblood wax-seal Q.
- Flat color only: no grain, no gradients, no glows.
- States are printed marks: checked is struck, selected is stamped, disabled is run through.

**STORY:** At a glance, the user sees their notebooks and loose pages, knows where to add, find, group and seal, and feels this box of cards is privately theirs.

**FIRST VIEWPORT:**
- **Top app bar:** Material, teal, with the "Quire" wordmark, lamp toggle, Index (search) and overflow.
- **Pinned:** a short strip.
- **Notebooks:** a horizontally scrolling row of ringed card stacks in their stock colors. Each shows its title and page count, and its **thickness is drawn exactly from the page count**.
- **Loose pages:** a vertical stack of index cards, each with a red head rule, title, violet date stamp and stepped tag tabs. Edited cards slide to the top; they never pop.
- **Hierarchy:** by type scale, not boxes.
- **Primary action:** an extended FAB, "New page", bottom right.

**FORM:** Index cards and catalog guide cards, candidate 5 of 7 on the ordered list. Seed key 6e761c89.

**FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
