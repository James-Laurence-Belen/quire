# Stage 11: Interaction Design

## 11.1 Gestures
| Gesture | Where | Result |
|---|---|---|
| Tap | Spine / sheet / row | Open (sealed items ask for the password first) |
| Hold, then let go without moving | Spine / sheet / row | **Item menu** |
| Hold, then move | Desk sheet (and pages) | **Drag** to group or move |
| Tap the ribbon | Shelf / Notebook | New (sheet on the Shelf, direct page in a notebook) |
| Swipe up on the ribbon | Shelf | Same as tap |
| Back gesture | Anywhere | One step back |
| Tap a checkbox | Page | Check it, with an ink strike |

**Hold behavior:** when an item is held, it lifts slightly with a light vibration ("ready"). Moving the finger drags it. Letting go without moving opens the menu. Multi-select starts from **"Select"** in the menu.

## 11.2 Signature moments
| Moment | What happens | Time | Vibration |
|---|---|---|---|
| Sealing | Seal drops in, presses onto the item, spreads slightly | 600 ms | `press` |
| Unsealing | Seal lifts and fades, then the item opens | 600 ms | light |
| Making a notebook | Pages gather, a thread stitches through them, they become a spine that slides onto the shelf | 600 ms | `thread` |
| Adding a page to a spine | Page slides into the spine, which gets slightly thicker | 400 ms | light |
| Ink strike | Line drawn left to right like a pen stroke | 250 ms | `tick` |
| Lamp switch | Warm glow fades in from the top while colors shift | 400 ms | — |
| Ribbon | Pulls up slightly, then the sheet rises | 250 ms | light |
| Wrong password | Field gently shakes twice | 300 ms | soft double |

## 11.3 Moving between screens
- **Shelf → Notebook:** the spine pulls slightly forward, then the notebook opens (250 ms total).
- **Notebook → Page / Shelf → Page:** the page rises softly from its position.
- **Back:** the reverse, slightly faster.
- **Sheets:** slide up in 250 ms. Swipe down or tap the dimmed area to close.
- **No transition makes you wait.** You can tap during an animation.

## 11.4 Feedback rules
- Every change can be undone (Undo slip) or is confirmed (sheet) before it's permanent.
- Autosave is silent.
- Errors are short and plain ("That isn't it.", "Passwords don't match.").
- Vibration only on the moments in 11.2.

## 11.5 Reduce motion
When the phone's "Remove animations" setting is on:
- Signature moments become simple 150 ms fades.
- No tilting, sliding or stitching.
- Vibrations still play.
