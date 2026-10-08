# Idea Brief: Diary-Themed Notes App

## Vision
A **phone notes app** that looks and feels like a **cozy, intimate, minimal notebook**: soft paper, clean serif type, quiet. It behaves like a normal notes app; the diary part is the look and feel. The book feel is subtle and suits a phone. **Design comes first, and the feature set stays small.**

## Who and where
- **For you and your friends.** Personal use only, with no sharing between people.
- Built in **Flutter**, so it can run on Android and iPhone. Tested on **Android only**.
- **Not on an app store.** Shared directly with friends.

## Core features, each shown as a book object
| Feature | How it appears |
|---|---|
| Rich text | Bold, italic, underline, and a small set of **ink colors** |
| Checklists | Finished items get a **hand-drawn ink strike** |
| Notebooks (folders) | **Slim notebooks on a shelf**, colored from a curated palette |
| Tags | **Colored page tabs or ribbon bookmarks**, usable across notebooks and loose pages |
| Pinning | A **paperclip or ribbon**, and the item rests at the top |
| Sealing (lock) | A **wax seal or clasp** on a loose page or a whole notebook |
| Search | Looks like a **book's index** |

## How notes are organized
- **Home is the shelf.** It holds notebooks and **loose pages**.
- **Making a notebook:**
  - Drag one page onto another, or select several and choose "make notebook."
  - You can also create an empty notebook directly.
- **Notebooks stay** even after they're emptied.
- **Deleting a notebook** shows a prompt: delete its pages too, or return them to the shelf as loose pages.

## Sealing rules
- You can seal **loose pages** and **whole notebooks**, but not individual pages inside a notebook.
- **Each sealed item has its own password.**
- **A forgotten password can't be recovered.** The content is gone for good.
- Moving a sealed loose page **into** a notebook, or a page **out of** a sealed notebook, **requires the password**.
- **Search** finds sealed items by **title and tags only**, never by their contents.

## Atmosphere
- **Time-of-day light:** the paper looks like daylight during the day and warm lamplight at night.
- **Paper-like touch:** soft vibration feedback, for example when checking items or sealing.
- **Launch screen:** the app's logo and name appear on opening. It can be turned off.

## Personalization
- **One book theme for everyone.**
- Users can change **notebook colors** (curated palette) and **ink colors** (small set).
- **No font changes,** so the theme stays intact.

## Signature
The whole app is **one consistent notebook world**: every standard feature has its own book-object form.

## Left out on purpose
Images, sync, export, reminders, sharing, app store release, font choice.

**Accepted trade-offs:**
- No sync or export means a lost or reset phone loses its notes.
- Titles of sealed items stay visible in search.

## Small details still open
- When a sealed loose page moves into a notebook (with the password), does it **lose its seal**, since pages inside notebooks can't be sealed?
- Does a page moved out of a sealed notebook arrive on the shelf **unsealed**?
