# Stage 2: User Experience Architecture

## 2.1 Objects

| Object | What it has | Possible states |
|---|---|---|
| **Shelf** | The home. Holds notebooks and loose pages. There's only one. | — |
| **Loose page** | Title (required), body (rich text and checklists), tags, dates | Normal · Pinned · Sealed · In basket |
| **Notebook** | Name, cover color, tags, 0 or more pages | Empty or filled · Pinned · Sealed · In basket |
| **Page in a notebook** | Same as a loose page | Normal · Pinned (within the notebook) · In basket. **Can't be sealed.** |
| **Tag** | Name, tab color. Can be put on pages and notebooks. | — |
| **Seal** | Its own password, attached to one loose page or one notebook | Sealed · Temporarily open |
| **Waste basket** | Deleted pages and notebooks | Removed 30 days after deletion |
| **Settings** | Light mode, launch screen on/off | — |

## 2.2 Relationships
```
Shelf
 ├── Notebook (cover color, tags, optional seal)
 │     └── Page ── tags
 ├── Loose page (optional seal) ── tags
 └── (pinned items rest at the top)

Waste basket ── holds deleted pages and notebooks
Tags ── shared across all pages and notebooks
```

## 2.3 Navigation shape
- **Shallow, with at most 3 levels:** Shelf → Notebook → Page.
- **The Shelf is the center.** Everything starts and returns there.
- **Search, Waste basket and Settings** open from the Shelf as side places.
- **Small tasks happen in sheets that slide up** over the current screen.
- **Android back gesture** always goes one step back. It never exits the app from inside a notebook or page.

## 2.4 Screen inventory
| # | Screen | Purpose |
|---|---|---|
| 1 | Launch | Wax seal logo and "Quire". Can be turned off. |
| 2 | Shelf | Home: notebooks and loose pages |
| 3 | Notebook | The pages inside one notebook |
| 4 | Page | Read and write in one place, with no separate edit mode |
| 5 | Search (Index) | Find items by text, title or tag. Tapping a tag shows everything with that tag. |
| 6 | Waste basket | Restore or permanently delete |
| 7 | Settings | Light mode, launch screen, about |
| — | Sheets | Seal or unseal, tags, notebook color, make notebook, delete choices, ink color |

## 2.5 System behaviors
- **Always saved automatically.** There's no save button.
- **Undo:** after deleting, moving or grouping, a small "Undo" note appears for a few seconds.
- **Deleting moves things to the basket.** Items are removed after **30 days**. Users can also delete items forever themselves, or empty the whole basket (with confirmation).
- **Sealed items:**
  - The contents never show in previews or search results.
  - The app's preview in the recent-apps screen is hidden while a sealed item is open.
- **Re-sealing:** a sealed item seals itself again **as soon as you leave it**.
- **Titles:** if a page is left without a title, **the date becomes its title** (e.g. "8 October"). It can be renamed anytime.
- **Shelf order:** sorted by **most recently edited**, with pinned items first. Dragging is **only for grouping**; there's no manual rearranging.
- **Light mode:**
  - **Automatic** uses fixed times: Lamplight from **6 PM to 6 AM**, Daylight otherwise.
  - **Manual** lets the user pick Daylight or Lamplight.
