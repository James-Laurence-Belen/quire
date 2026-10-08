# Stage 8: Component System

## 8.1 Shelf components

### Spine (a notebook)
- **Parts:** cloth cover · stitch marks at top and bottom · gold title down the spine (top to bottom) · **Roman page count** at the foot · tag tabs sticking up · seal or paperclip
- **Width:** 44 to 72 px, growing with page count
- **States:**
  - Resting
  - Pressed: slightly darker
  - Lifted: tilted, bigger shadow
  - Drop target: stitches glow brass
  - Selected: brass frame
  - Sealed: seal across the spine, page count hidden

### Shelf board
- Thin board with a shadow underneath. Spines wrap onto a new board when a row fills.
- The **top shelf** holds pinned items.

### Desk sheet (a loose page)
- **Parts:** raised paper · title · date · tag tabs on top · seal or paperclip
- **Casually offset**, like papers left on a desk.
- **States:**
  - Resting
  - Pressed
  - Lifted
  - Drop target: a dotted thread line appears, hinting "these will be sewn together"
  - Selected
  - Sealed

### Ribbon (new page or notebook)
- Brass-red ribbon at the bottom-right edge with a notched end.
- **States:** resting · pressed (pulls up slightly) · opens the "New" sheet (Page / Notebook).
- **Inside a notebook,** it creates a page directly.

## 8.2 Page components

### Margin column
- **Holds:** folio number ("f. 3") · created date · "edited…" · tag tabs · paperclip
- **Bordered by** the faded rose margin line.

### Writing area
Lined paper (30 px rhythm), title on top, **❦ end mark** after the last line.

### Checklist item
- **Parts:** small square box and its text
- **States:** unchecked · checked, with an ink tick and a hand-drawn ink strike that varies each time

### Format toolbar
- Floats above selected text: **B · I · U · ink drop**.
- The ink drop opens the 5 ink colors.

### Page row (inside a notebook)
- **Table-of-contents style:** folio number · title · dotted leader · date · tag tabs · paperclip.

## 8.3 Navigation and structure

### Top bar
- **Shelf:** ❦ Quire · lamp · Index · menu
- **Inside a notebook or page:** back · title · menu
- **Lamp:** brass, lit amber in Lamplight.

### Stitched divider
Thread line with an optional small-caps label.

## 8.4 Sheets and dialogs
- **Sheet:** paper sliding up, rounded top corners, grab handle, title, content, actions.
- **Item menu sheet:** actions with icons. On sealed items, password-protected actions show a small seal mark.
- **Seal sheet:**
  - large seal illustration
  - warning: *"If you forget this password, no one can open this, not even you."*
  - password and confirm-password fields
  - **Seal** button
  - States: passwords don't match · success (seal presses on)
- **Unseal sheet:**
  - password field and **Unseal** button
  - States: wrong password (gentle shake, *"That isn't it."*) · success (seal lifts)
- **Confirm sheet:** for delete forever, empty basket, and the notebook delete choice. **No red buttons.** The wording carries the weight.

## 8.5 Controls

### Buttons
| Type | Look | Used for |
|---|---|---|
| Primary | Ink-filled, paper text | Main action in a sheet |
| Secondary | Thread-outlined | Cancel, alternatives |
| Quiet | Text only | Undo, minor actions |

### Other controls
- **Text field:** single line with an ink underline, no box.
- **Swatches:**
  - cloth chips for notebook colors
  - ink drops for ink colors
  - tab shapes for tag colors
  - selected: a brass ring
- **Light control:** three-way choice (Automatic · Daylight · Lamplight).
- **Switch:** ink and brass toggle.

## 8.6 Feedback and other
- **Undo slip:** small paper slip at the bottom ("Moved to the basket · Undo"), about 5 seconds.
- **Index entry:** title · dotted leader · location (notebook or "Shelf"). Matched words get a faint ochre highlight.
- **Basket item:** title · "N days left" · Restore · Delete forever. Sealed items show their seal.
- **Empty states:** a ❦ with one plain line (e.g. "Nothing in the basket.").
- **Launch screen:** the wax seal "Q" on paper, "Quire" below, fade into the Shelf.
