# Stage 1: Product Design Foundation

**App name:** Quire. A *quire* is a set of loose sheets gathered together to form part of a book, which mirrors how loose pages are grouped into notebooks.
**Logo:** a round wax seal with a serif **Q** pressed into it (final shape and colors are set in the theme stages).

## 1.1 Product statement
> **A quiet, private notebook for your phone.** It does what a normal notes app does, but every part of it looks and feels like a well-loved paper notebook.

## 1.2 Design principles
When two goals conflict, the higher one wins.

1. **Phone first, book second.** The book feel never makes the app slower or harder to use. If a book idea fights the phone, the phone wins.
2. **Quiet over clever.** Animations and effects are soft and short and never get in the way. Nothing flashes, bounces or demands attention.
3. **Every feature is an object.** Each feature has one physical form (seal, tab, paperclip, ink strike), and it keeps that same form on every screen.
4. **Private by default.** Sealed content never leaks: no previews, no contents in search, no peeking in the app switcher.
5. **Few choices, all good ones.** There's one theme and curated palettes. Users can't make it ugly.

## 1.3 Users and moments of use
- **Who:** the creator and their friends, each with a private copy.
- **Moments (confirmed):**
  - quick capture during the day, like a thought, list or reminder-to-self
  - longer, quieter writing in the evening (lamplight)
  - finding something later by notebook, tag or search

## 1.4 Emotional goals
| The user should feel | The user should never feel |
|---|---|
| Cozy, calm, unhurried | Rushed or overloaded |
| That this book is *theirs* and private | Watched or exposed |
| Small pleasures in simple actions | Pushed through gimmicks |
| Confident they won't lose things by accident | Anxious about mistakes |

## 1.5 Constraints
- **Built with Flutter**, phone only, and tested on Android.
- **Stored only on the phone.** No accounts, sync, export or internet.
- **A small, fixed feature set.**
- **One font and fixed palettes.** Users can change notebook colors and ink colors only.
- **Seal passwords can't be recovered.**

## 1.6 Anti-goals
- Page-turn animations or leather textures everywhere
- Gamification: streaks, badges, nagging
- Notifications of any kind
- Dense toolbars or screens full of settings

## 1.7 Design risks to solve in later stages
| Risk | Why it matters |
|---|---|
| Drag-to-group is hard to discover | It needs a visible alternative and a hint. |
| Passwords are gone for good | Sealing needs a very clear warning and a "confirm password" step. |
| Deleting is permanent | Handled by the waste basket (see decisions). |
| Paper texture vs. readability | Textures and warm tones can lower text contrast, especially in lamplight. |
| Book metaphor vs. speed | Every "book" moment has to be fast enough for quick capture. |

## Decisions
- **Light modes:** Daylight and Lamplight. The user chooses **automatic** (follows the time of day) or **manual**.
- **Waste basket:** deleted items go to a waste basket and are **removed automatically after a period** (length to be set in Stage 2).
- **Titles:** every page must have a title.
- **Name and logo:** Quire, with the wax seal monogram (logo B).
