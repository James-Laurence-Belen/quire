# Stage 15: Developer Handoff: Quire

This is the **single source of truth** for building Quire. It pulls together every decision from `idea-brief.md` and design stages 01–14.
**Precedence:** when files disagree, the higher-numbered stage wins (Stage 14 overrides earlier sorting and layout rules).

---

## 1. Product
**Quire** is a quiet, private, phone-only notes app that looks and feels like a well-loved paper notebook (Direction C "Archive", lined paper). It's built with Flutter, tested on Android, portrait only, and shared with friends outside app stores. All data stays on the device.

## 2. Scope
**In:**
- Rich text (bold, italic, underline, 5 ink colors) and checklists
- Notebooks and loose pages, plus tags
- Search (Index) and pinning
- Seals (passwords) on loose pages and notebooks
- Basket (30 days)
- Daylight / Lamplight, with Automatic or manual switching
- Launch screen, vibration and a Welcome page

**Out:** images, sync, export, reminders, sharing, accounts, font choice, landscape, notifications.

## 3. Data (conceptual)
| Object | Fields | Rules |
|---|---|---|
| **Page** | title, body, tags, pinned, notebook (or none = loose), seal (loose only), created, edited, deleted-at, folio number | Title is required. If left empty, it becomes the date and time ("8 October, 14:05"). |
| **Body** | ordered blocks: paragraph or checklist item. Text runs carry bold / italic / underline / ink color. Checklist items carry a checked state. | Ink is one of 5 named inks, never a raw color. |
| **Notebook** | name, cloth color (1 of 8), tags, pinned, seal, created, edited, deleted-at, shelf position | Shelf position is **fixed by creation order**. Can be empty. Stays a notebook even when emptied. |
| **Tag** | name, color (1 of 6) | Shared across pages and notebooks. |
| **Seal** | belongs to one loose page or one notebook, with its own password | **Sealed content must be truly unreadable without the password.** It must be encrypted with it, and the password is never stored in readable form. No recovery. |
| **Settings** | light mode (Automatic / Daylight / Lamplight), temporary manual override, launch screen on/off, vibration on/off | — |
| **Basket entry** | deleted item, deleted-at, original location | Removed automatically 30 days after deletion. |

## 4. Rules

### Organizing
- **Making a notebook:**
  - drag a loose page onto another loose page
  - or Select → Make notebook
  - or create an empty one with the ribbon → New notebook
- **Adding to a notebook:** drag a loose page onto a spine, or Move to….
- **Moving out of a notebook:** Move to Shelf or Move to… another notebook.
- **Shelf order:**
  - Pinned items go on the top shelf.
  - Notebooks keep a **fixed order** (oldest first).
  - Loose pages are sorted **most recently edited first**. The desk shows 8, then "All loose pages (N)".
- **Inside a notebook:** pinned pages first, then the rest by most recently edited, shown as table-of-contents rows with folio numbers.

### Seals
- Only **loose pages and notebooks** can be sealed. Pages inside notebooks can't be.
- **Anything that changes, moves or reveals a sealed item needs its password:** opening it, moving, renaming, tagging, pinning, restoring from the Basket, and returning a sealed notebook's pages to the Shelf.
- **Deleting does not** (revised 9 October 2026): a sealed page or notebook, with its pages, goes to the Basket still sealed, with Undo. A closed sealed notebook's delete sheet doesn't show its page count.
- A sealed loose page can move into a notebook only with its password. A page can leave a sealed notebook only with that notebook's password.
- **Re-sealing:** an item reseals when you leave it, when the screen turns off, or when you switch apps.
- **What shows without the password:** title, tags and the seal mark. Search matches sealed items by **title and tags only**.
- **Wrong passwords:** unlimited attempts, with the message "That isn't it."
- **Change password** and **Remove seal** are available only while the item is open.

### Deleting
- **Delete** moves the item to the Basket and shows an Undo slip.
- **Deleting a notebook** asks: "Return pages to Shelf" or "Delete pages too."
- **In the Basket:** Restore (back to the original place, or to the Shelf if that notebook is gone), Delete forever, or Empty basket. Each permanent action is confirmed. Sealed items need their password to restore.

### Light
- **Automatic:** Lamplight from 6 PM to 6 AM.
- **The Shelf lamp button** sets a manual choice that lasts until the next 6 AM or 6 PM switch.
- **Settings** can fix the light to Daylight or Lamplight permanently.

### Other
- **Autosave** is always on and silent.
- **First launch** creates the Welcome page.
- **The launch screen** can be turned off in Settings.

## 5. Screens and sheets
**Screens:**
- Launch
- Shelf (W1, W2)
- Notebook (W6)
- Page (W7)
- Index (W11)
- Basket (W12)
- Settings (W13)
- All loose pages (a simple list)

**Sheets:**
- New (W5)
- Item menu (W10)
- Seal (W8)
- Unseal (W9)
- Make / edit notebook (W14)
- Delete notebook (W15)
- Tags (W16)
- Confirm
- Move to… (a list of notebooks, plus Shelf)

**Modes:** dragging (W3) and selecting (W4).
Wireframes: `09-wireframes.md`.

## 6. Look and behavior references
| Topic | File |
|---|---|
| Visual direction and DNA (real shelf, thread, margin, color discipline) | `05`, `06` |
| Tokens: colors, type, spacing, depth, motion, haptics | `07` |
| Components and their states | `08` |
| Gestures, signature moments, transitions | `11` |
| Responsive and accessibility | `12`, `13` |

**Stage 14 changes to apply on top of those files:**
- The spine page count runs down the spine.
- Fixed spine order.
- The desk is capped at 8 sheets.
- Bottom space under the ribbon.

## 7. Copy (all user-facing text)
| Where | Text |
|---|---|
| Empty shelf | An empty shelf, for now. |
| Empty basket | Nothing in the basket. |
| Drag hint | Release to make a notebook |
| Seal warning | If you forget this password, no one can open this, not even you. The title stays visible. |
| Wrong password | That isn't it. |
| Passwords differ | Passwords don't match. |
| Undo slip | Moved to the basket · Undo |
| Delete notebook | Delete "{name}"? It has {n} pages. · Return pages to Shelf · Delete pages too · Cancel. Sealed and closed: "Deleted with it, its pages stay sealed. Returning them to the Shelf asks for the password." |
| Basket item | {n} days left |
| Desk overflow | All loose pages ({n}) |
| Buttons | Create · Seal · Unseal · Restore · Delete forever · Empty basket · Cancel · Done |
| Welcome page | What Quire is · drag one page onto another to start a notebook · hold anything for more options · seal what's private, but remember the password · Lamplight comes on in the evening · you can delete this page whenever you like |

**Tone:** plain, short and warm. No archive-style wording.

## 8. Acceptance checklist
- [ ] Every rule in section 4 behaves as written.
- [ ] Sealed content can't be read anywhere without the password: not in previews, search, the recent-apps screen or the Basket.
- [ ] All text passes 4.5:1 contrast in both lights.
- [ ] Every drag action also has a menu alternative.
- [ ] TalkBack reads every item meaningfully.
- [ ] "Remove animations" turns signature moments into simple fades.
- [ ] The Vibration switch silences all vibrations.
- [ ] Nothing is lost without an Undo or a confirmation first.
- [ ] Works on narrow (under 360 dp) and large phones, with large text.

## 9. Suggested build order
1. **Foundations:** tokens (both lights), typography and lined paper.
2. **Core:** loose pages and the page editor (text, formatting, inks, checklists), with autosave.
3. **Shelf:** spines, shelf boards, desk, ribbon, notebooks and the Notebook screen.
4. **Organizing:** tags, pinning, Move to…, Select, drag to group.
5. **Index** (search).
6. **Basket** and deletion.
7. **Seals.**
8. **Light modes,** Settings and the launch screen.
9. **Polish:** signature moments, vibration, Welcome page, accessibility pass.

## 10. Confirmed rules (formerly open items)
1. A sealed loose page moved into a notebook **loses its seal** (pages in notebooks can't be sealed).
2. A page leaving a sealed notebook arrives **unsealed**.
3. Page titles **inside a sealed notebook** aren't searchable, since they count as its contents.
4. **Folio numbers:** a page keeps its number for life, and gaps remain if pages leave.
