# Quire: Code Guide

How the code works, file by file, written so you can open any file in `lib/` and know what each class and function is for. It describes the code as it is now (October 2026). When code and this guide disagree, the code wins — and the guide should be fixed.

Start with **Part 1** for the big picture, use **Part 2** to follow a whole action through the code, and **Part 3** as the reference while reading a file.

---

## Part 1 — The big picture

### What lives where

```
lib/
  main.dart                 starts Firebase, loads saved settings, runs the app
  app/                      the app shell
    quire_app.dart            root widget: theme, light schedule, reseal on leave, launch cover
    settings.dart             phone settings (light, launch screen, vibration) + haptics
    launch.dart               the launch screen animation
  data/                     everything about notes, with no UI
    vault.dart                encryption: keys, passphrases, sealing/opening data
    store.dart                where items are saved: Firestore (real) or memory (tests)
    session.dart              who is signed in and whether their notebook is unlocked
    models.dart               Notebook, NotePage, BasketEntry, date helpers
    library.dart              the live library: all rules for pages, notebooks, seals, basket
  features/                 screens and the actions behind them
    account/                  sign in, passphrase, offline screens
    shelf/                    home (bookcase + desk), "All loose pages"
    notebook/                 one notebook's contents
    page/                     the page editor and its formatting strip
    organize/                 actions (open, move, pin, seal, delete…) and their sheets
    index/                    search
    basket/                   deleted items
    settings/                 settings screen
  theme/                    colours (palette), fonts and Material theme
  widgets/                  drawn objects reused everywhere (spines, seals, desk, room…),
                            plus the motion pieces (paper_route.dart, cues.dart)
test/                       automated tests (see Part 4)
tool/                       one-off tools (app icon)
android/                    Android project; MainActivity adds the "secure window" channel
firestore.rules             server rules: each person reaches only their own data
```

### The layers

```mermaid
flowchart TD
  UI["Screens & sheets<br/>features/*"] -->|"read state (ref.watch)"| LIB["Library<br/>data/library.dart"]
  UI -->|"call actions"| ACT["Actions<br/>features/organize/actions.dart"]
  ACT -->|"rules"| LIB
  LIB -->|"put / remove / watch"| STORE["NoteStore<br/>data/store.dart"]
  STORE -->|"seal / open"| VAULT["Vault (AES-256-GCM)<br/>data/vault.dart"]
  STORE --> FS[("Firestore<br/>users/{uid}/items")]
  SESSION["Session<br/>data/session.dart"] -->|"unlocked vault + uid"| STORE
  SESSION -->|"which screen"| GATE["AppGate<br/>features/account"]
```

- **Screens never talk to Firestore.** They read `LibraryState` and call functions in `actions.dart`, which call methods on `Library`.
- **`Library` holds all the rules** (folios, seals, basket, undo). It writes through a `NoteStore`.
- **`NoteStore`** encrypts each item with the account's `Vault` and saves it. In tests a `MemoryNoteStore` stands in, so rules can be tested without Firebase.
- **State management is Riverpod 3.** A *provider* is a shared value screens can watch. `Notifier` classes (`Library`, `VaultController`, `SettingsController`) own a piece of state and replace it (`state = …`) when something changes; every widget watching it rebuilds.

### Key ideas you'll meet everywhere

**Two layers of encryption.**
1. *The account's vault.* On first use you choose a passphrase. A random 256-bit **data key** encrypts every item (AES-256-GCM). The data key is stored online only *wrapped* (encrypted) by a key derived from the passphrase (PBKDF2, 310,000 rounds). Each Firestore document is just `{v: 2, blob}`; everything — the item's kind, change time and contents — is inside the blob.
2. *Seals.* A sealed loose page or notebook has its **own** random key, wrapped by its own password. Inside the account's encryption, a sealed page's words (or a sealed notebook's pages, whole) sit in a **box** encrypted with that key. Title, tags and seal mark stay readable to the owner without the password.

**Overlay and echo (how saving feels instant).** When you change something, `Library` puts the new version in an *overlay* map right away so the screen updates, then queues the encrypted save. Firestore immediately "echoes" every write back through its snapshot stream (even offline). When the echo carrying the same revision number arrives, the overlay entry is dropped and the stored copy takes over.

**Drafts.** A new page is a *draft*: shown on screen but never saved until it has a title or words. Leaving a blank page discards it.

**Open, closing and locked seals.** Entering a seal's password puts its key in memory ("open"). Leaving the item, turning the screen off or switching apps *locks* it: it shows as closed at once, but the key is kept until any queued saves have been encrypted, then forgotten. A page whose seal is closed is shown as a **locked placeholder** (no words, or for pages of a sealed notebook, nothing but its place).

**Folios.** Pages in a notebook are numbered (f.1, f.2 …) from the notebook's `nextFolio` counter. Numbers are never reused.

**Motion ("handled paper").** Screens open out of the object tapped (`PaperRoute`), ink is drawn (checklist ticks and strikes), new notebooks are sewn, and deleted items lift away. Cross-screen moments go through two small providers in `widgets/cues.dart`. Everything honours "Remove animations". DESIGN.md → Motion has the timings.

**The Basket.** Deleting sets `deleted` (and `from`, the notebook it came from, and `with`, if it went with its notebook). Items purge 30 days later. These place fields live *outside* a seal's box, which is why deleting needs no password.

---

## Part 2 — Following an action through the code

### Starting the app
1. `main()` initialises Firebase, loads `SharedPreferences`, and runs `QuireApp` with the preferences injected (`prefsProvider`).
2. `QuireApp` builds the theme from `settingsProvider` + the clock, shows `LaunchCover` if enabled, and sets `AppGate` as home.
3. `AppGate` watches `vaultProvider`. `VaultController.build` watches `authUserProvider` (Firebase sign-in state): signed out → `_SignIn`; signed in → `_load` looks for the cached data key (phone's secure storage) → unlocked, or fetches the wrapped key online → passphrase screen (`needsUnlock`) or first-use setup (`needsSetup`); no connection → `_Offline`.
4. Once unlocked, `noteStoreProvider` creates a `FirestoreNoteStore`, `libraryProvider` rebuilds and subscribes to it, and `AppGate` shows `ShelfScreen`.

### Writing a page
1. Ribbon → `_ShelfScreenState._showNew` → `newPage()` (actions) → `Library.createPage()` makes a **draft** and returns its id → `PageScreen` opens in a `PaperRoute` that rises from the ribbon.
2. Typing changes the Quill document → `_PageScreenState` normalises formatting and calls `_scheduleSave()` (0.5 s debounce) → `_save()` → `Library.savePage()`.
3. `savePage` ignores no-change saves (opening isn't editing). A draft stays a draft while blank; the first real content gives it a folio (if in a notebook) and calls `_writePage` → overlay + `_write` → queued `_encodePage` → `NoteStore.put` → `sealDocument` encrypts → Firestore.
4. Leaving: `PopScope` → `_leave()` saves once more and calls `discardIfBlank`.

### Sealing and opening
1. Menu → *Seal* → `showSealSheet` → `Library.seal(id, password)`: `Vault.create` makes a key + record; the item is rewritten with its seal (a notebook rewrites all its pages into boxes); after the queued writes flush, `lock(id)`.
2. Tapping a sealed item → `openPage`/`openNotebook` → `_open` → `showUnsealSheet` → `Library.unlock`: `Vault.unlock` checks the password (`WrongPassphrase` → "That isn't it."), then `_openBoxes` decrypts its boxes.
3. While any seal is open, `QuireApp` asks Android for `FLAG_SECURE` (no screenshots or recents preview). Leaving the screen → `dispose` → `lock` (deferred one microtask). App to background → `lockAll`.

### Deleting and the Basket
1. Menu → *Delete* → `deletePages` / `deleteNotebook` (actions). No password is asked. `farewell` first waits for the menu to finish closing, then lifts the item away (200 ms). `Library.deletePage` writes `deleted`/`from`; for a locked page `_writeLocked` changes only those outer fields of the stored data. An Undo slip calls `putBack` with the snapshot.
2. Basket → *Restore* → asks the password if the entry is sealed → `Library.restore`. *Delete forever* → `deleteForever` → `_remove` (store delete, queued after any pending write).
3. On start and resume, `Library.purge` removes entries older than 30 days.

### Sync and encryption on the wire
`FirestoreNoteStore.put` → `sealDocument` → `{v: 2, blob: vault.seal({kind, updatedAt, data})}`. `watch` → `openDocument` for each document; old version-1 documents (kind and time in the clear) still open and are rewritten in the new shape by `_upgrade`, inside a transaction that only writes if the document is still old.

---

## Part 3 — File-by-file reference

Conventions: `_name` is private to its file. "Widget" means a Flutter widget; `build` methods are omitted unless they do something unusual. A class `_FooState` holds the changing state of widget `Foo` (text fields, animations, timers), so it's described under `Foo`. A *painter* (`CustomPainter`) draws with a `Canvas`.

### `lib/main.dart`
- **`main()`** — Locks portrait, initialises Firebase with `DefaultFirebaseOptions` (generated `firebase_options.dart`), loads `SharedPreferences`, and runs `QuireApp` inside a `ProviderScope` that injects the preferences into `prefsProvider`.

### `lib/app/quire_app.dart`
- **`QuireApp`** — the root widget.
- **`_QuireAppState`**
  - `_window` — platform channel `quire/window`; `setSecure(true/false)` toggles Android's `FLAG_SECURE` (handled in `MainActivity.kt`).
  - `_launching` — whether the launch cover is still showing (starts from the *Show launch screen* setting).
  - `_still` — the phone's "Remove animations" setting.
  - `didChangeAccessibilityFeatures()` — rebuilds when that setting changes.
  - `didChangeAppLifecycleState()` — app hidden/paused → `Library.lockAll()` (reseal everything); resumed → `Library.purge()` and rebuild (the light may have changed).
  - `_scheduleLight(settings, now)` — sets a timer for the next 6 AM/6 PM (or the end of a lamp override, if sooner) so the light switches on time.
  - `build` — picks Daylight or Lamplight from `Settings.lamplightAt`, listens to `libraryProvider.open` to toggle the secure window, and stacks `LaunchCover` over the app while launching.

### `lib/app/settings.dart`
- **`LightMode`** — `automatic`, `daylight`, `lamplight`.
- **`Settings`** (immutable) — `light`, `overrideLamp` + `overrideUntil` (the Shelf lamp's temporary choice), `launchScreen`, `vibration`.
  - `lamplightAt(now)` — the light to show: a live lamp override wins; otherwise the fixed mode, or 6 PM–6 AM when automatic.
  - `isEvening(now)` — true from 18:00 to 06:00.
  - `nextSwitch(now)` — the next 6 AM or 6 PM.
  - `copyWith(...)` — copy with changes; nullable fields take a function (`() => null`) so you can set them *to* null.
- **`prefsProvider`** — the phone's `SharedPreferences` (null in tests, meaning defaults, nothing saved).
- **`clockProvider`** — returns `DateTime.now`; tests override it to fake the time.
- **`SettingsController`** (Notifier) — loads settings from preferences in `build()`; each setter updates state and saves:
  - `setLight(mode)` — fixes the light and clears any lamp override.
  - `toggleLamp()` — the Shelf lamp: the opposite light until the next 6 AM/6 PM.
  - `setLaunchScreen(on)`, `setVibration(on)`.
- **`settingsProvider`** — the controller's provider.
- **`Haptics`** — vibrations for the signature moments, all silent when `on` is false:
  - `tick()` checklist tick; `press()` seal pressing on; `thread()` pages sewn (two soft pulses, 440 ms apart: the first and last stitch of the spine's sewing); `light()` lift/unseal/add to spine; `wrong()` wrong password (soft double).
  - `_play(feedback)` plays once if on; `_twice(feedback, gapMs)` plays, waits, plays again.
- **`hapticsProvider`** — a `Haptics` that follows the Vibration switch.

### `lib/app/launch.dart`
- **`LaunchCover`** — the launch screen. One 1.3 s animation: 0–35% the wax seal presses on (scales from 1.25 to 1 and fades in), hold, 80–100% the whole cover fades out; then `onDone`. With animations removed, the seal is still. Ignores touches once it starts lifting.

### `lib/data/vault.dart` — encryption
- **`WrongPassphrase`** — thrown when a passphrase/password doesn't open a key.
- **`KeyRecord`** — what's stored so a password can unlock a key later: `salt`, `iterations`, `wrapped` (the key encrypted by the password-derived key). `fromJson`/`toJson` for storage (also records the algorithms used).
- **`Vault`** — one secret key that seals and opens data.
  - `iterations` — PBKDF2 rounds for new records (310,000; tests lower it). Old records keep their own count.
  - `exportKey()` / `fromKeyBytes(bytes)` — raw key out/in (used to cache the account key in secure storage).
  - `create(passphrase)` → `(Vault, KeyRecord)` — makes a new random key and wraps it.
  - `wrapWith(passphrase)` — wraps this vault's key with a password (used by create and *Change password*; the key itself never changes).
  - `unlock(record, passphrase)` — derives the password key and unwraps; a wrong password fails authentication → `WrongPassphrase`.
  - `seal(json)` → base64 string — AES-256-GCM encrypts a JSON map (nonce + ciphertext + MAC).
  - `open(sealed)` → JSON map — the reverse; throws if damaged or the wrong key.
  - `_derive(passphrase, salt, iterations)` — PBKDF2-HMAC-SHA256, run in a background isolate because it's slow on purpose.

### `lib/data/store.dart` — saving items
- **`StoredItem`** — one saved thing as plain data on the phone: `id`, `kind` (`'page'`/`'notebook'`), `updatedAt`, `data` (the JSON map).
- **`NoteStore`** (interface) — `watch()` (every item, re-emitted on any change, including this phone's own writes), `put(item)`, `remove(id)`, `newId()`.
- **`FirestoreNoteStore`** — the real store at `users/{uid}/items/{id}`.
  - `watch()` — listens to Firestore snapshots and opens each document with `openDocument`; documents that won't open are skipped (never deleted). Old-shape documents are queued for `_upgrade`.
  - `put(item)` — writes `sealDocument(vault, item)`.
  - `remove(id)` — deletes the document.
  - `_upgrade(item)` — rewrites an old document in the sealed shape inside a transaction that only writes if it is still old (so a newer save is never overwritten); offline it fails quietly and retries on a later snapshot.
- **`documentVersion`** — `2`: kind and time sealed inside the blob.
- **`sealDocument(vault, item)`** — `{v: 2, blob: seal({kind, updatedAt, data})}`.
- **`openDocument(vault, id, doc)`** — reads either shape (v1 kept kind and time beside the blob); returns null if it won't open.
- **`MemoryNoteStore`** — an in-memory store for tests: a map plus a broadcast stream; ids are `m0`, `m1`, …

### `lib/data/session.dart` — sign-in and unlocking
- **`authUserProvider`** — Firebase's signed-in user (or null), as a stream.
- **`VaultStatus`** — `signedOut`, `checking`, `needsSetup` (first use: choose a passphrase), `needsUnlock` (new phone: enter it), `unlocked`, `offline` (key record unreachable on first use).
- **`VaultState`** — `status`, `uid`, `vault` (when unlocked), `record` (when unlock is needed).
- **`VaultController`** (Notifier)
  - `_storage` / `_cacheKey(uid)` — the phone's secure storage (Android Keystore) and the slot `quire.datakey.<uid>` holding the cached data key.
  - `_userDoc(uid)` — `users/{uid}`, which holds the wrapped key record under `key`.
  - `build()` — follows the signed-in user; starts `_load`.
  - `_load(uid)` — cached key → unlocked; otherwise fetch the record → `needsUnlock` or `needsSetup`; Firebase error → `offline`. An unreadable cache is deleted (you'll be asked for the passphrase).
  - `_set(next)` — applies a result only if it's still for the same user (ignores late results after sign-out).
  - `retry()` — after offline.
  - `setUp(passphrase)` — creates the vault, saves the wrapped record online, caches the key, writes the Welcome page, unlocks.
  - `unlock(passphrase)` — opens the record (throws `WrongPassphrase`), caches the key, unlocks.
  - `_cache(uid, vault)` — saves the raw key to secure storage.
  - `signOut()` — forgets the cached key, signs out of Firebase and Google.
- **`vaultProvider`** — the controller's provider.
- **`noteStoreProvider`** — a `FirestoreNoteStore` while unlocked; null otherwise (the library is then empty).
- **`signInWithGoogle()`** — the phone's Google account picker (`google_sign_in`), then Firebase sign-in with the returned ID token. Backing out of the picker returns quietly. `_webClientId` is the project's web OAuth client.

### `lib/data/models.dart` — the data types
- **`Notebook`** — `id`, `title`, `cloth`, `created`, `edited`, `pages` (counted by the library, never stored), `tags`, `pinned`, `seal` (a `KeyRecord` when sealed), `deleted`, `nextFolio`.
  - `fromJson(id, data)` / `toJson()` — storage form (also reads the old single-`tag` field from early builds).
  - `sealed`, `tag` (the one tab a spine shows), `copyWith(...)`.
  - `maxTitle` — 40 characters.
- **`NotePage`** — `id`, `title` (empty = untitled), `body` (Quill Delta operations), `created`, `edited`, `tags`, `pinned`, `notebookId` (null = loose), `folio`, `seal` (loose pages only), `locked` (contents unavailable: sealed and closed), `deleted`, `from`, `withNotebook`.
  - `fromJson` / `toJson`, `copyWith`, `sealed`.
  - `displayTitle` — the title, or the creation date and time ("8 October, 14:05").
  - `isBlank` — no title and no words (what makes a draft discardable).
  - `plainText` — the words without formatting (what search reads).
  - `maxTitle` — 120 characters.
- **`BasketEntry`** — what the Basket lists: `id`, `isNotebook`, `title`, `deleted`, `sealed`, `keyId` (whose password restores it: the item itself, or the sealed notebook a page was in), `pages` (for a notebook: pages that went with it).
  - `keepDays` — 30; `daysLeft(now)` — whole days until it's purged.
- **Tag JSON** — `tagToJson`, `_tagsFromJson`; **seal JSON** — `_sealFromJson`; **`_date(ms)`** — milliseconds to `DateTime`.
- **Date helpers** — `monthName`, `weekdayName` (looked up in the `_months` / `_weekdays` lists); `dayLabel` ("Today", "Yesterday", "6 October"); `dateTitle` (untitled page title); `editedLabel` ("edited 2 hours ago"); `editedShort` (page margin: "now", "12 min", "2 h", "yesterday", "17 Sep").

### `lib/data/library.dart` — the rules
**`LibraryState`** — what screens see (immutable):
- `notebooks` (in use, oldest first), `pages` (in use; locked pages appear as placeholders), `basket` (newest first), `open` (seal ids currently open), `ready` (false until the first snapshot — screens hide counts and empty messages until then).
- `notebook(id)`, `page(id)`, `isOpen(id)`.
- `pinned` (pinned loose pages), `pinnedNotebooks`, `shelved` (unpinned notebooks for the bookcase), `loose` (desk: unpinned loose pages, newest edit first), `pagesIn(notebookId)` (pinned first, then newest edit; locked excluded), `tags` (every tag in use, by name).

**`SearchResults`** + **`searchLibrary(state, query, {tag})`** — the Index. Matches titles, tags and words; with `tag`, only that tag. Sealed loose pages match by title and tags only; nothing inside a sealed notebook matches (its page titles count as contents).

**`Library`** (Notifier) — fields:
- `_store` (current `NoteStore`), `_items` (latest stored snapshot), `_drafts`, `_pageOverlay`/`_bookOverlay` (changes shown before the echo), `_revs` (the revision each overlay waits for), `_gone` (removed here, not yet gone from the echo), `_keys` (open seals' vaults), `_closing` (seals shown closed, keys kept until saves flush), `_plain`/`_boxOwner` (decrypted boxes and which seal owns each), `_chains` (one ordered write queue per item), `_patched` (latest stored data of locked pages changed here), `_pagesById`/`_booksById` (everything incl. deleted, for internal lookups).

Reading:
- `build()` — resets everything, watches `noteStoreProvider`, subscribes to `store.watch()`. On each snapshot: retire overlays whose revision came back, forget `_gone` ids that disappeared, mark `ready`, recompose, open any boxes whose seals are open, and purge the Basket once.
- `_compose()` — builds `LibraryState`: decodes stored items, applies overlays and drafts, replaces anything under a closed seal with a locked view, counts pages per notebook, builds the Basket list.
- `_decodePage(item)` — turns stored data into a `NotePage`: plain; a sealed loose page (outer fields + its box's words if open); or a page of a sealed notebook (only its place outside the box, everything else inside).
- `_openBoxes()` — decrypts every box whose seal is open; damaged boxes stay locked.
- `_isOpen(id)` — key held and not closing.

Writing:
- `_nextRev()` — a unique revision string for each write.
- `_writePage(page)` — clears draft/patch state, overlays the page, `_write`s it via `_encodePage`.
- `_writeNotebook(notebook)` — overlays and writes its JSON.
- `_write(id, kind, encode)` — shared write path: overlay is live, revision recorded, state recomposed; encoding + `store.put` queued on the item's chain.
- `_chain(id, step)` — runs writes for one item strictly in order. `_flush()` waits for all queued writes.
- `_encodePage(page)` — the stored form: a page of a sealed notebook becomes `{notebook, box, place fields}` with everything in the notebook's box; a sealed loose page keeps its outer fields and puts its words in its own box; otherwise plain JSON. Throws if the needed seal isn't open.
- `_shut(page)` — true if a page's contents can't be written now (locked, or its seal closed since it was read).
- `_writeLocked(page, deleted:, from:, withNotebook:)` — moves a locked page in or out of the Basket without its password by changing only those outer fields of its stored data.
- `_remove(id)` — removes now (`_gone`) and deletes from the store after any queued write for it.

Pages:
- `createPage({notebookId})` — a blank draft; returns its id.
- `savePage(id, {title, body})` — saves real changes only; a draft stays a draft while blank; first content in a notebook gets a folio.
- `discardIfBlank(id)` — removes a blank page.
- `_bindFolio(page, notebookId)` — gives the page the notebook's `nextFolio` and bumps the counter.
- `moveTo(pageIds, notebookId)` — into a notebook (new folio; a sealed loose page loses its seal) or to the Shelf (`null`; a page leaving a sealed notebook arrives unsealed). Needs the seals open.

Notebooks:
- `createNotebook(title, cloth)`, `makeNotebook(title, cloth, pageIds)` (create + move pages in), `editNotebook(id, {title, cloth})`.

Pins and tags:
- `setPinned(id, pinned)`, `setTags(id, tags)`, `newTag(name, color)` (assigns the next of 5 tab positions so neighbouring tags start in different columns).

Basket:
- `deletePage(id)` — to the Basket (a draft is just removed; a locked page via `_writeLocked`).
- `deleteNotebook(id, {withPages})` — with pages: all go to the Basket with it, sealed or not; returning pages to the Shelf needs any seal open (throws otherwise).
- `restore(id)` — a notebook with the pages that went with it; a page back to its notebook, or to the Shelf if that's gone. Locked pages need their seal open first.
- `deleteForever(id)` — removes the item (and a notebook's pages that went with it).
- `emptyBasket()`, `purge({now})` (removes entries with 0 days left).
- `putBack({notebook, pages})` — Undo: writes earlier snapshots back exactly (folios included); locked ones via `_writeLocked`.

Seals:
- `seal(id, password)` — creates the key, rewrites the item (and a notebook's pages) sealed, waits for the writes, then locks.
- `hasSeal(id)` — a password record exists (false for pages whose sealed notebook was deleted forever).
- `unlock(id, password)` — false if wrong; opens its boxes.
- `lock(id)` — shows closed at once; after queued saves flush, forgets the key and its decrypted boxes.
- `lockAll()`.
- `changePassword(id, password)` — rewraps the same key (only while open).
- `removeSeal(id)` — rewrites the item (and a notebook's pages) unsealed (only while open).

Also: **`libraryProvider`**, and **`welcomePage(id, now)`** — the first page every new account finds.

### `lib/features/organize/actions.dart` — what people do
Top-level functions that screens call. Anything that changes, moves or reveals a sealed item asks for its password first and reseals afterwards — except deleting.
- `_lib(ref)` — shortcut to the `Library`.
- `_access(context, ref, id, title)` — asks for a sealed, closed item's password. Returns `false` (no need), `true` (opened here — reseal later), or `null` (cancelled).
- `_withAccess(context, ref, ids, action, {until})` — opens every sealed item in `ids`, runs `action`, optionally waits for `until` (e.g. an Undo slip), then reseals what it opened.
- `_idle(context)` — false while another screen is opening over this one (stops double taps opening twice).
- `openPage(..., {from})`, `openNotebook(..., {from, lift})` → `_open(...)` — asks for the password if needed, runs `lift` (the spine rising), then pushes the screen in a `PaperRoute` opening out of `from` (a notebook in its cloth colour). The navigator is captured before the sheet, because the tapped widget may rebuild meanwhile.
- `newPage(context, ref, {notebookId, from})` — creates a draft and opens it, rising from `from` (the ribbon).
- `newNotebook(context, ref)` — the New notebook sheet, then creates it, marks it to be sewn (`sew`) and plays the "thread" vibration.
- `pageMenu(context, ref, page, {onSelect, inside})` — the hold menu (W10) for a page: Pin, Tags, Move to…, Seal (loose pages), Change password / Remove seal (only when open on screen), Select, Delete.
- `notebookMenu(context, ref, book, {inside})` — the same for a notebook: Pin, Edit notebook, Tags, Seal / Change password / Remove seal, Delete.
- `movePages(context, ref, pages)` — the Move to… sheet, then `_moveInto`.
- `dropOnSpine(context, ref, page, book)` — a page dropped on a spine → `_moveInto`.
- `_moveInto(context, ref, pages, into)` — opens the seals involved (sealed pages; a sealed destination), moves, vibrates.
- `makeNotebook(context, ref, pages)` — drag page onto page, or Select → Make notebook: opens sealed pages, asks name and cloth, binds them, and sews the new spine.
- `deletePages(context, ref, pages)` — lifts them away (`farewell`), then to the Basket with an Undo slip; no password.
- `deleteNotebook(context, ref, book)` — the delete sheet (hides a closed sealed notebook's count); *Delete pages too* needs no password, *Return pages to Shelf* asks for it if sealed; Undo slip.
- `_undoSlip(messenger, onUndo)` — shows "Moved to the basket · Undo" for 5 s (rising 220 ms, leaving 160 ms) and waits for it to close.
- `_MenuHeading` — the menu's title (full name) and seal mark. `_MenuThread` — the stitched divider above Delete.

### `lib/features/organize/sheets.dart` — the sheets
- **`_Buttons`** — Cancel (left) and the sheet's own action (right).
- **`showSealSheet(context, title:, onSeal:, change:)`** / `_SealSheet` — W8: password + confirm; mismatch → "Passwords don't match." with a shake; seals inside the sheet (shows "Sealing…"), then the seal-press animation and vibration. With `change: true` it's *Change password*.
- **`showUnsealSheet(context, id:, title:)`** / `_UnsealSheet` — W9: one password field; calls `Library.unlock`; wrong → "That isn't it." + shake + vibration; right → the seal lifts and fades, returns true.
- **`showNotebookSheet(context, {editing})`** / `_NotebookSheet` — W14: name (40 max) and cloth; returns `(name, cloth)` or null.
- **`_Swatch`** — a colour choice drawn as what it colours: a little cloth spine with gilt bands, or (`tab: true`) an index tab; ink outline when chosen. **`_SwatchRows`** — lays swatches out in even columns.
- **`NotebookDeletion`** + **`showDeleteNotebookSheet(context, notebook, {showCount})`** — W15: *Return pages to Shelf* / *Delete pages too* / Cancel; with `showCount: false` (sealed and closed) the page count is replaced by an explanation.
- **`tabColorNames`** — spoken names of the six tag colours.
- **`showTagsSheet(context, current:)`** / `_TagsSheet` — W16: tap tags on/off; add a new tag (24 max) with a colour; returns the chosen list. `_isOn`, `_toggle`, `_add` do what they say.
- **`shelf`** (empty string) + **`showMoveToSheet(context, ref, {from})`** — the Move to… list (Shelf + notebooks, excluding the current one); returns a notebook id or `shelf`. **`_ClothMark`** — the tiny spine beside each notebook name.
- **`confirm(context, title:, message:, action:)`** — a yes/no sheet for permanent actions; returns true only on the action button.

### `lib/features/account/account_screens.dart`
- **`AppGate`** — picks the screen from `VaultStatus`: sign in, cover while checking, passphrase (set up or unlock), offline, or the Shelf.
- **`_Cover`** — the shared look: room background, 84 px wax seal, "Quire", a stitched thread, then the screen's content.
- **`_InkButton`**, **`_Note`** — the account screens' own button and centred note (they predate the shared versions in `paper_ui.dart` and render slightly differently).
- **`_SignIn`** — "Sign in with Google"; `_go()` calls `signInWithGoogle` and shows a plain error on failure.
- **`_Passphrase(setUp:)`** — choose (8+ characters, typed twice) or enter the passphrase; warns that forgetting it means no one can open the notes; "That isn't it." on a wrong one; "Use another account" signs out. `_submit()` validates and calls `setUp`/`unlock`; `_field()` builds an underlined field.
- **`_Offline`** — "Try again" when the key record can't be reached on first use.

### `lib/features/shelf/shelf_screen.dart` — home
- **`ShelfScreen`** — constants `gutter` (20), `spineGap` (6), `deskCap` (8 sheets).
- **`_ShelfScreenState`**
  - `_selected` / `_selecting` — Select mode (W4); `_overPage` — show "Release to make a notebook" while a page is held over another; `_lifted` — the notebook raised off its board while it opens; `_ribbon` — the ribbon's key, so a new page can rise from it.
  - `_toggle(id)` — select/deselect (leaving Select mode when none remain).
  - `_actOnChosen(action)` — leaves Select mode and runs Move to… / Delete / Make notebook on the chosen pages.
  - `_showNew()` — the New sheet: New page (rising from the ribbon) / New notebook.
  - `_push(screen)` — open Index, Basket, Settings, All loose pages.
  - `build` — Pinned (if any: pinned pages on the wall, then pinned notebooks on boards), *Notebooks* heading + bookcase, *Loose pages* heading + desk (8 sheets, then "All loose pages (n)"), the drag hint, and the ribbon. Counts and empty messages wait for `library.ready`.
  - `_shelfBar(...)` — seal + "Quire", lamp (toggles the light until the next change), Index, More (Basket, Settings, Sign out).
  - `_selectBar(...)` — "✕ n selected", Move to…, Delete, Make notebook.
  - `_bookcase(library)` — fills boards with spines (wrapping rows) or shows an empty note.
  - `_pinnedShelves(books)` — pinned notebooks on free-standing boards, wrapping like the bookcase.
  - `_spine(nb, tabRoom, {lean})` — a spine as a drop target (glows while a page is held over it), sewn while new, lifting away when deleted; tap opens, hold opens the menu.
  - `_openBook(spine, nb)` — lifts the spine, opens the notebook out of its cloth front, and lets the book settle back when the notebook closes.
  - `_sheet(page, tuck, {pinned})` — a desk sheet: tap opens it out of the sheet (or selects); wrapped in `_DragSheet` outside Select mode and in `Leaving`.
  - `_rowFree(row, width)` — space left on a board (to decide whether the last book leans).
  - `_shelfRows(notebooks, width)` — splits notebooks into boards in fixed order.
- **`_DragSheet`** — hold still → menu; hold and move → drag (lifted copy with a bigger shadow and slight tilt, light vibration). Also a drop target for another page (stitched outline). Movement under 12 px counts as "didn't move".
- **`_ThreadOutline`** — the dashed stitched outline drawn around a drop target.
- **`_ThreadUnderBar`** — the stitched thread under the app bar.
- **`_PinnedWall`** — pinned pages pinned up on the wall above the Pinned shelf: each lies over the one before it and leaves that sheet's strip (`DeskSheet.stripWidth`) in view; a row that would run off the screen starts another; paper tops level; `_tilt(id)` hangs each a touch askew.
- **`_Shelf`** — one board of items: the board behind the feet, a shadow from the board above (inside the case, except the first row), one row of items. `freeSide` is where items start on a free-standing board.
- **`_Bookcase`** — the case, drawn in the books' perspective (depth runs up 9 and right 5). `side` (front face width), `inset` (where books start).
- **`_CaseInside`** — painter behind the shelves: cast shadow, solid back, the top rail's shadow, the inner left wall.
- **`_CaseFrame`** — painter in front: lit top surface, outer right side, front faces of the uprights and top rail, edge highlights.
- **`_EmptyNote`** — a quiet italic line. **`_Heading`** — a section title, optional count, stitched thread.

### `lib/features/shelf/all_loose_screen.dart`
- **`AllLooseScreen`** — every loose page as a list (tap opens the page out of its row, hold for the menu), for when the desk has more than 8.

### `lib/features/notebook/notebook_screen.dart`
- **`NotebookScreen(notebookId)`** — W6.
- **`_NotebookScreenState`** — reads the library in `initState` (Riverpod forbids `ref` in `dispose`); `dispose` reseals the notebook one microtask later. `_leave()` returns to the Shelf if the notebook disappears or its seal closes. `build` shows the cloth strip, name, "XII · 12 pages", tags, then contents rows (pinned first, a stitched thread after them) and the ribbon (new page straight into this notebook).
- Each contents row opens its page out of the row and lifts away when deleted (`Leaving`).
- **`_ContentsRow`** — one contents line: drawing pin if pinned, folio, title with leaders, date; tap opens, hold opens the page menu.
- **`_TitleAndLeader`** — measures the title's last line and draws dot leaders from its end to the date, like a printed table of contents. **`_Leader`** — the dots.

### `lib/features/page/page_screen.dart` — the editor
- **`PageScreen(pageId)`**.
- **`_PageScreenState`**
  - `_rhythm` — the line spacing (30 px, growing with text size); `_margin` (56) — the margin column; `_sheetMax` (600) — widest sheet.
  - `initState` — builds the Quill controller from the page body, normalises formatting, listens for edits (→ `_scheduleSave`), focuses the title on a new page.
  - `didChangeAppLifecycleState` — saves immediately when the app leaves the foreground.
  - `_close()` — goes back if the page disappears or locks (screen off).
  - `dispose` — reseals the page one microtask later (a sealed page reseals when left).
  - `_scheduleSave()` (0.5 s debounce) → `_save()` → `Library.savePage` (title newlines become spaces).
  - `_inking` / `_inked` / `_inkLine(line)` — a box just ticked: its line's real strike is held back (in `_syncStrikes`) until the drawn strike reaches the end of the words, then applied and saved.
  - `_normalize()` → `_sanitize()` (keeps only bold, italic, underline, strike, the 5 inks and checklists; removes pasted headings, links, sizes, other colours) + `_syncStrikes()` (checked items are struck through; unchecking removes the strike).
  - `_writeAtEnd()` — tapping the blank paper puts the caret after the last word.
  - `_leave()` — save + discard if blank.
  - `build` — app bar with the page menu, tag tabs, the sheet: margin (folio, day, month, "edited …"), title field (one line of text that wraps; Enter moves to the body), the ruled editor, the ❦ end mark, then the ink strip while writing.
  - `_editor(...)` — the Quill editor: text sized exactly to the ruling, custom checkbox builder, ink colours, strike style, a blank ruled line above checklist items.
- **`_DateMargin`** — folio, day numeral and month in the margin (spoken as one sentence).
- **`_Sheet`** — the raised paper with its shadow. **`_Ruling`** — draws the faded-rose margin line.
- **`_InkCheckbox`** / `_InkCheckboxState` — a drawn ink box (ticked when checked) that speaks its item's words. Just ticked (`inking`), its `_pen` animation draws the tick and then a strike through the words. `_words()` finds the item's text (the line's `RenderParagraph`) and returns one rectangle per line of words, in the box's coordinates. `strikeLands` is when the drawn strike ends.
- **`_BoxPainter`** — draws the box and as much of the tick as `tick` says. **`_partOf(path, share)`** — the first part of a path, as a pen would have drawn it. **`_StrikePainter`** — the strike drawn left to right across each line, fading as the real one lands.
- **`_Ruled`** / **`_Lines`** — the ruled lines under each line of writing, running across the margin.
- **`_GenerousHit`** / **`_RenderGenerousHit`** — accepts taps a little outside the checkbox (a ~48 px target) without changing layout.
- **`_EditedMargin`** — "edited" and the short time on the margin's ruling; `_sideRoom` keeps it clear of the margin line.
- **`_ChecklistTaps`** / **`_RenderChecklistTaps`** — catches taps in the checkbox column (including the blank line above an item) and toggles the nearest box, so the editor never moves the caret there instead.

### `lib/features/page/ink_strip.dart`
- **`InkStrip(controller)`** — the formatting strip above the keyboard.
- **`_InkStripState`** — rebuilds on every selection change (`_refresh`). `_has(attr)` — is it on for the selection; `_toggle(attr)`; `_isChecklist`; `_ink` — the selection's ink. `_tools()` — B, I, U, ink drop, checklist; `_inks()` — the five inks (tapping one applies it and returns to the tools).
- **`_Glyph`**, **`_Letter`** (B/I/U drawn as the letter in its own style), **`_Icon`** — what a tool shows. **`_Tool`** — a 48 px tool: soft ink at rest, full ink with a short stitched underline when on. **`_Drop`** — an ink drop.

### `lib/features/index/index_screen.dart`
- **`IndexScreen`** — W11: a search field in the app bar; before typing, the tag list (tap a tag to filter); while typing, Notebooks and Pages sections from `searchLibrary`, with "None" when a section is empty.
- **`_IndexScreenState._marked(text, p)`** — the title with each match highlighted (brass, 30%).

### `lib/features/basket/basket_screen.dart`
- **`BasketScreen`** — W12: rows with "n days left", Restore and a menu (Delete forever); "Empty basket" at the end; "Nothing in the basket." when empty.
  - `_restore(context, ref, entry)` — asks the right password if the entry is sealed (its own, or its notebook's); explains if that notebook is gone forever.
  - `_forever(context, ref, entry)` — confirms, then deletes for good.

### `lib/features/settings/settings_screen.dart`
- **`SettingsScreen`** — W13: Light (Automatic / Daylight / Lamplight), Launch (show launch screen), Vibration (gentle vibrations), Account (signed-in email, Sign out), About (welcome page, version).
  - `_welcome(context, ref)` — opens the Welcome page, or writes a new one if it was deleted.

### `lib/theme/quire_palette.dart`
- **`QuirePalette`** — every colour token for one light, as a theme extension: paper, raised paper, ink, soft ink, rule, margin line, thread, brass, lit brass, seal red and its ink, shelf wood and edge, shadow, glow, vignette, desk and lip, ink-on-brass, wall and wall print (the Daylight endpaper), grain, and `night`. `daylight` and `lamplight` are the two sets.
  - `of(context)` — the palette in use. `lerp` — blends two palettes (the 400 ms light change). `copyWith` returns itself (required by Flutter, unused).
- **`Cloth`** — the 8 bookcloths with day/night colours; `of(palette)`, `foilOf(palette)` (gold title colour).
- **`PenInk`** — the 5 inks: stored `key` (null for the default iron black), day/night colours; `of`, `fromKey`.
- **`TabColor`** — the 6 tag colours; `fill(palette)`, `text(palette)`.

### `lib/theme/quire_theme.dart`
- **`QuireTheme.daylight({still})`** / **`lamplight({still})`** — the Material theme for each light (`still` = animations removed).
- **`QuireTheme.caslon(size, {weight, italic, height, tracking})`** — a Libre Caslon Text style (bundled variable font).
- **`_build(palette, brightness, still)`** — colour scheme, type scale, app bar (transparent, status bar icons ink by day), menus, snackbars, selection colours, and page transitions: Android predictive back, or plain fades when animations are removed.
- **`_FadeTransitions`** — the fade-only page transition.

### `lib/widgets/book_objects.dart` — small drawn objects
- **`roman(n)`** — Roman numerals for page counts ("" for 0).
- **`WaxSeal({size, semanticLabel})`** / `_WaxSealPainter` — the irregular red wax blob with a pressed Q; the logo and the sealed mark.
- **`Pin({size, semanticLabel})`** / `_PinPainter` — the brass drawing pin that marks a pinned page (desk sheet, contents row) and the Pin menu row: domed head, pressed ring, glint and a small cast shadow; `semanticLabel: null` where it's only an icon.
- **`StitchedThread({seed, color})`** / `_ThreadPainter` — the only divider: hand-sewn dashes, stable per `seed`.
- **`TagTabData(name, color, cut)`** — a tag: name, colour, and its tab position (0–4).
- **`TagTabs(tags)`** — tabs along a sheet's top edge; `heightOf(context)`. **`_CutLayout`** places each tab at its cut position, stepping right on collision and setting aside (never cutting) one that doesn't fit.
- **`TagTab(tag, {vertical})`** — one tab (vertical for spines).

### `lib/widgets/paper_ui.dart` — shared UI pieces
- **`InkButton`** (ink-filled primary), **`InkOutlineButton`** (outlined choice), **`QuietButton`** (soft-ink text action).
- **`InkField`** — underlined field with an italic label; `obscure` for passwords; `last` picks Done vs Next.
- **`SheetNote`** (quiet copy; `strong` = italic ink for warnings and errors, never red), **`SheetTitle`**.
- **`showPaperSheet(context, builder:, padded:)`** — every sheet's frame: paper, 3 px corners, stitched thread handle, keyboard-aware, 250 ms in and `sheetExit` (200 ms) out, or no animation. Records when it closed.
- **`untilSheetsClear()`** — waits for a sheet that just closed to finish leaving, so what happens next on the screen beneath is seen.
- **`SheetAction`** — one 56 px menu row (icon or drawn object + label).
- **`Shake`** — shakes its child twice when `trigger` changes (wrong password); still when animations are removed.
- **`say(context, message)`** — a short snackbar.
- **`PaperScaffold`** — a plain screen in the room with a titled transparent bar and thread.
- **`SectionHeading`** — a section label with the thread running out.
- **`ItemRow`** — one list row (Index, Basket, All loose pages): leading mark, title (optionally highlighted), detail line, seal, and trailing controls kept separate for TalkBack.

### `lib/widgets/room.dart`
- **`Room({child})`** — the background behind every screen, anchored to the screen top so an app bar's slice (`Room()` without a child) lines up. Daylight: the wall with its endpaper print and grain. Lamplight: walnut with an amber glow and dark edges.
- **`_Endpaper`** — the diamond lattice, crossing dots and alternating ❦ fleurons. **`_Grain`** — faint paper specks (cached per screen size).

### `lib/widgets/shelf_parts.dart`
- **`ShelfBoard({endCap})`** / `_BoardPainter` — a board in perspective: slanted top surface, front edge, cast shadow; `endCap` shows the right end (free-standing Pinned shelf). Constants `depth` (9), `slant` (5), `front` (9).
- **`DeskSheet`** — a loose page on the desk: tag tabs, ruled paper with margin, title, date, seal or drawing pin (through the top left corner); `tuck` = blank foot for the next sheet to lie over; `selected` = brass frame. Speaks one summary label, with explicit tap and hold (`onHold`) actions so TalkBack never relies on touching its middle, which may be under another sheet.
  - `stripWidth(context, {title, date, sealed, width})` — how much of a pinned sheet must show for its title, date and seal to be read when the next sheet lies over the rest (88 px at least). `_titleStyle` / `_dateStyle` / `_rhythm` are shared by the sheet and this measurement.
- **`_SheetRules`** — its ruling and margin line.
- **`Desk({sheets, footer})`** — the desk plane: sheets newest first, each slightly turned and shifted, overlapping by 22 px.
- **`_OverlapColumn`**, **`_RenderOverlapColumn`**, **`_StackSlot`**, **`_OverlapParentData`** — a custom layout that stacks children top to bottom with each overlapping the one above, painting and hit-testing so the newest lies on top.
- **`RibbonButton({onPressed, label})`** — the grosgrain ribbon "New" control at the screen's foot; tap or fling up. Drops the word "New" at large text sizes. **`_Grosgrain`** (ribs and sheen), **`_RibbonShape`** (swallowtail notch).

### `lib/widgets/spine.dart`
- **`Spine`** — a notebook standing on the shelf.
  - Sizes: `widthFor(pages, {sealed})` (48–72 px by page count, fixed 56 when sealed so size never leaks), `heightOf(context, title)` (one of four book formats per title, growing with text size), `leanAngle`/`leanRoom` (the last book on a part-filled shelf leans on its neighbour), `tabRise`, `topDepth`/`sideDepth` (the visible top and side).
  - `lifted` — raised 8 px off the board (120 ms up, 240 ms back down); `sewing` — just bound, stitched by `_Sewing`.
  - Draws the side face, top face (page block), tag tab, cloth front with title, seal, and a brass glow (no pin mark: the Pinned shelf says it) when it's a drop target. Speaks "Title, notebook, 12 pages / sealed, pinned, tagged …".
- **`_SpineLabel`** — the gold title and Roman count down the spine: one line scaled to fit (never below 12), otherwise two lines broken between words.
- **`_Lean`** — tilts a book so its top rests on its neighbour.
- **`_Cloth`** — the tappable cloth front. **`_SpinePainter`** — cloth weave, rounded-spine light, raised gold bands, sewn headband.
- **`_SideFace`**, **`_TopFace`** — the book's visible right side and top (cloth edge and page block with leaf lines).
- **`_Sewing`** — binding: stitches run down both joints, top to bottom (65% of the time), then the thread sinks into the cloth.

### `lib/widgets/paper_route.dart` — screens that open out of things
- **`rectOf(context)`** — where a widget sits on the screen (null if not laid out).
- **`PaperRoute({builder, from, fill})`** — a `MaterialPageRoute` that opens out of `from` in `fill` (paper, or a notebook's cloth): 320 ms open, 240 ms back. The screen behind stays still (`canTransitionFrom` is false). While a back swipe drives it (`_bySwipe`), the theme's predictive back plays alone; any other return folds the screen back into its place. With no `from`, or "Remove animations", it is a plain route.
- **`_OpenFrom`** — the transition: a box moves from `from` to the full screen, carrying a shadow that peaks mid-way; the screen is scaled to cover the box (top edges aligned), clipped to it, and fades in over the object's colour.
- **`_RectClip`** — clips to the moving box.

### `lib/widgets/cues.dart` — motion that crosses screens
- **`IdSet`** — a set of ids as a Riverpod notifier (`add`, `remove`).
- **`leavingProvider`** — items lifting away to the Basket. **`sewingProvider`** — notebooks just bound.
- **`leaveTime`** (200 ms), **`sewTime`** (680 ms).
- **`farewell(context, ref, ids)`** — waits for any closing sheet, marks the ids leaving, waits `leaveTime`, clears them. Returns at once with "Remove animations".
- **`sew(ref, id)`** — marks a new notebook to be sewn for `sewTime`.
- **`Leaving({id, child})`** — wraps an item that lifts 10 px and fades while its id is leaving.

All motion timers multiply by Flutter's `timeDilation` (always 1 except when animations are slowed for debugging), so the drawn strike, the farewell and the sewing stay in step with their animations.

### Outside `lib/`
- **`android/.../MainActivity.kt`** — handles `quire/window` → `setSecure` (adds or clears `FLAG_SECURE`).
- **`firestore.rules`** — only the signed-in owner can read or write `users/{uid}` and its items; items may only contain `v`, `blob` (and the legacy `kind`, `updatedAt`), with `blob` a string under ~900 KB.
- **`lib/firebase_options.dart`** — generated by `flutterfire configure`; don't edit by hand.
- **`tool/make_icon_test.dart`** + **`tool/make_icon.py`** — render the launcher icon from the real `WaxSeal` and size it into Android's icon folders.

---

## Part 4 — Tests

Run `flutter test` (all) or `flutter test test/<file>`. All use `MemoryNoteStore`, never Firebase.

| File | What it covers |
|---|---|
| `support.dart` | Helpers: `UnlockedVault` (a signed-in, unlocked session), `testOverrides(store)`, `testApp()`, `sampleItems()` (two notebooks, five pages), `pageItem()`. |
| `library_test.dart` | The rules: notebooks and folios, pinning, Basket (restore, purge, empty), seals (locked contents, change/remove, moving), deleting without the password, the Index. |
| `vault_test.dart` | Seal/open round trip, unlock from a record, cached key, wrong passphrase. |
| `store_test.dart` | Stored shape is only `{v, blob}` with nothing readable; round trip; old documents still open; wrong key skipped. |
| `widget_test.dart` | Shelf, lamp, Roman numerals, spine widths, page open/close isn't an edit, formatting sanitiser, width cap, Remove animations. |
| `characterization_test.dart` | Notebook screen, Index, Settings, seal and notebook sheets, hold-menu Pin. |
| `qa_regressions_test.dart` | Bugs found by QA: title Enter, Pin row label, Basket row controls. |

---

## Glossary

| Term | Meaning |
|---|---|
| Box | Data encrypted with a seal's own key, inside the account encryption. |
| Draft | A new page not yet saved (blank). |
| Echo | Firestore sending this phone's own write back through the snapshot stream. |
| Folio | A page's permanent number in its notebook (f.3). |
| Locked | A page whose seal is closed: shown without its contents. |
| Overlay | A change shown before its echo arrives. |
| Place fields | `deleted`, `from`, `with` (and `notebook`): where an item is, stored outside its box. |
| Seal | A per-item password on a loose page or a notebook. |
| Vault | One encryption key that seals and opens data (the account's, or a seal's). |
| W1–W16 | Wireframe numbers in `docs/design/09-wireframes.md`. |
