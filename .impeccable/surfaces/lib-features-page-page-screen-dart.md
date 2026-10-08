---
version: 1
slug: "lib-features-page-page-screen-dart"
primary_target: "lib/features/page/page_screen.dart"
related_targets: []
---

# Page (editor)

**Scope:** reading and writing one page.
**Mode:** Operate.
**Inherits:** the established world (DESIGN.md, Shelf contract).
**Job:** write quickly and comfortably, with a title, rich text (bold, italic, underline, 5 inks) and checklists. Autosaved, no save button.
**Source:** `docs/design/09` W7, `07` §7.3 (56dp margin column, rule at 48, 30px writing rhythm), `08` §8.2.
**Memorable moment:** writing on a ruled sheet whose lines sit exactly under your words. Checking an item strikes it through in ink.
**Open decisions:** none.

## Direction contract

**THESIS:** The page is a single sheet of the desk's ruled paper, enlarged. It refuses the generic notes editor of a blank white field with a heavy formatting toolbar.

**OWN-WORLD:**
- Same world as the Shelf:
  - oatmeal paper and the lit room
  - iron-brown ink and Libre Caslon Text
  - faded-rose margin line and 30px ruling
  - brass hardware, seal red only on seals
- Five named inks: iron black, blue-black, sepia, bottle green, faded violet.
- Tag tabs sit on the sheet's top edge.

**STORY:** The user opens a page and writes immediately. The title comes first and the body flows on the ruled lines. Formatting appears only while writing, then disappears.

**FIRST VIEWPORT:**
- **Top bar:** back and menu over the room, with the stitched thread beneath.
- **Sheet:** fills the width.
  - **Margin column (56dp):** the day as a large numeral over its month in italic, and the edited time.
  - **Faded-rose rule** at 48dp.
  - **Title:** display 30.
  - **Body:** 18/30 on the ruling.
  - **Checklists:** square ink boxes. Checked items are struck in ink and softened.
  - **End:** the ❦ end mark closes the text.
- **Quiet ink strip:** appears above the keyboard only while writing: B · I · U · ink · checklist.

**FORM:** extension of the owner-pinned world. No concept roll; seed key: none (pinned).

**FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
