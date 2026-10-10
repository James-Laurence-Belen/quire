# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users
The creator and their friends. Each person uses their own copy privately; nothing is shared between people. Situations: quick capture during the day (a thought, a list, a reminder to self), longer quieter writing in the evening, and finding something later by notebook, tag or search.

## Product Purpose
Quire is a notes app with every essential notes feature, wrapped in the cozy, intimate feel of a personal diary. Success: it feels like *your* private notebook, calm and unhurried, while staying as fast and dependable as an ordinary notes app.

## Positioning
The diary is in the look and feel, not the behavior: there are no forced daily entries and no date-first structure. Every standard feature has a physical book-object form (a wax seal for a lock, page tabs for tags, a brass drawing pin for pin), and loose pages are gathered into notebooks the way a *quire* of sheets is sewn into a book.

## Operating Context
- Phone only, portrait only, Android-tested (Flutter; iOS possible but untested).
- Saved online, encrypted end to end: sign in with Google, choose a Quire passphrase, and every page, title and tag is encrypted on the phone (AES-256-GCM) before it reaches Firebase. Neither Google nor the project owner can read notes. A forgotten passphrase cannot be recovered. Works offline and syncs when back online. Android Auto Backup is off (sync replaces it).
- Distributed to friends as a sideloaded APK, not through app stores.
- Daylight and Lamplight modes: automatic (Lamplight 6 PM–6 AM) or manual, with a temporary toggle on the Shelf.

## Capabilities and Constraints
- **Pages:** required title (falls back to date and time), rich text limited to bold, italic, underline and 5 curated ink colors, and checklists.
- **Organizing:** a Shelf home with Notebooks and Loose pages. Dragging one page onto another, or Select → Make notebook, creates a notebook. Empty notebooks are allowed and persist when emptied. Tags (on pages and notebooks) and folders together. Pinning.
- **Seals:** per-item passwords on loose pages and whole notebooks (not on pages inside notebooks). There is no recovery. Anything that changes, moves or reveals a sealed item needs its password; deleting one does not (it stays sealed in the Basket). Sealed items reseal when left, when the screen turns off or when switching apps. Search sees only their titles and tags. Encryption is real.
- **Basket:** 30-day automatic removal. Restoring a sealed item needs its password; deleting forever does not.
- **Index:** searches titles and contents, plus tags.
- **Personalization:** one theme for everyone. Users can change notebook colors (curated palette of 8) and ink colors (curated set of 5). **No font choice.**
- **Out of scope:** images, export, reminders, sharing, notifications, landscape, gamification.
- **Vocabulary (user-facing):** Shelf, Page, loose page, Notebook, Seal / Unseal, Pin, Tag, Basket, Index, Daylight / Lamplight.
- **Full specifications:** `docs/design/15-developer-handoff.md` (behavior rules) and `docs/technical/01-technical-blueprint.md`.

## Brand Commitments
- **Name:** Quire.
- **Logo:** a wax seal with a serif "Q" pressed into it.
- **Feel:** a minimal notebook, cozy and intimate, with a physical book feel that never feels forced on a phone.
- **Book objects:** features appear as book objects (wax seal, page tabs, drawing pin, ink strike on checked items, notebooks as books) and stay consistent everywhere.
- **Voice:** plain, short and warm. Archive or pseudo-literary wording was rejected as too cheesy.
- **Pinned visual direction (owner's decision, binding):** the original design in `docs/design/05–09`. That is Direction C "Archive" with lined paper plus the Design DNA:
  - a real shelf of upright cloth spines on shelf boards, with loose pages on a desk
  - binding thread as the signature line
  - a ledger margin with a faded-rose line
  - strict color discipline: red only on seals, brass only for hardware
  - Roman-numeral page counts and the ❦ end mark
  - living ink
  - Lamplight as a lit room
  - the ribbon as the new-page control
  - Libre Caslon Text
- **Impeccable is the craft guideline, not a new direction.** Execute the pinned world at full material range so it never reads as generic AI design.
- The "Study Cards on a Ring" index-card world was tried and **rejected** (it drifted off the diary theme).

## Evidence on Hand
No real user content, testimonials or metrics exist. Sample content in designs is illustrative only.

## Product Principles
1. **Phone first, book second.** A book idea never makes the app slower or harder to use.
2. **Quiet over clever.** Motion and effects are soft, short and never in the way.
3. **Every feature is an object,** with one consistent physical form.
4. **Private by default.** Sealed content never leaks into previews, search or the app switcher.
5. **Few choices, all good ones.** A curated theme and palettes; users can't make it ugly.

## Accessibility & Inclusion
- Text meets 4.5:1 contrast in both light modes.
- 44 px minimum touch targets.
- Full TalkBack labels.
- Follows the phone's text size setting.
- Honors "Remove animations."
- Never relies on color alone (tags show names, seals have a shape).
- Every drag action has a menu alternative.
- Vibration can be turned off.
