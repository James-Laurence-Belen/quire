# Quire: Technical Blueprint

> **Revision, 9 October 2026: online sync.** The owner reversed the offline,
> no-account decisions. Where this blueprint says otherwise, this note wins.
>
> - **Accounts:** Google sign-in (Firebase Auth, the phone's own account picker).
> - **Storage:** Cloud Firestore (`asia-southeast1`, project `quire-6e7eb`) with its
>   offline cache, replacing on-device SQLite. Layout: `users/{uid}` holds the key
>   record; `users/{uid}/items/{id}` holds `{v, blob}` (see below).
> - **End-to-end encryption:** a random 256-bit data key encrypts every item
>   (AES-256-GCM) on the phone. The key is wrapped by a key derived from the
>   person's passphrase (PBKDF2-HMAC-SHA256, 310,000 rounds) and stored only
>   wrapped. The unwrapped key is cached in Android Keystore-backed secure storage
>   until sign-out. Minimum passphrase: 8 characters. No recovery.
> - **Server rules** (`firestore.rules`): each person reads and writes only their own
>   folder, and items must have the sealed shape.
> - **INTERNET permission:** required. **Android Auto Backup:** off (U2 superseded).
> - **Release:** the release signing key's SHA-1 must be added to the Firebase app
>   before friends can sign in.
> - **Everything is encrypted**, sealed or not: each Firestore document is only
>   `{v, blob}` (v = 2); the item's kind and last-change time are sealed in the
>   blob with its data. Version-1 documents (kind and time in the clear) still
>   open and are rewritten as v2 on first read, inside a transaction that only
>   writes if the document is still v1.
> - **Deleting needs no password**, even sealed: only an item's place
>   (`deleted`, `from`, `with`) changes, and that sits outside its seal's box.
>   Restoring, and returning a sealed notebook's pages to the Shelf, still ask.
> - **Seals** sit inside the account encryption: each sealed item has its own
>   random key (AES-256-GCM), wrapped by its password (PBKDF2, 310,000 rounds),
>   not Argon2id/XChaCha20 as §32 planned. A sealed page keeps its title and
>   tags readable to the owner and locks its words; a sealed notebook locks its
>   pages whole. Unlocked keys live in memory only and are forgotten on leave,
>   screen off and app switch; FLAG_SECURE is set while one is open.
> - **Settings** (light mode, lamp override, launch screen, vibration) stay on
>   the phone (shared_preferences); they are not synced.
> - **Release signing:** the keystore and `key.properties` live in
>   `%USERPROFILE%\quire-signing\` (a copy of `key.properties` is in
>   `android/`, gitignored). Back the folder up; losing it means friends
>   must uninstall to update.
> - **Code:** `lib/data/vault.dart` (crypto), `store.dart` (NoteStore, Firestore and
>   in-memory), `session.dart` (auth and vault state), `features/account/`.

Status: **All decisions resolved, awaiting approval.** No code until approved.
Sources: `idea-brief.md`, `design/01–15` (Stage 15 handoff is the requirement baseline).
Format of decisions: **Requirement → Technical need → Decision.**

---

## 3. Requirements analysis

### Functional
| Requirement | Technical implication | Priority |
|---|---|---|
| Pages with title + rich text (B/I/U, 5 inks) + checklists | Rich-text editor with a restricted, storable document format | Must |
| Notebooks, loose pages, grouping, moving | Relational data (page → optional notebook), transactional multi-row updates | Must |
| Tags on pages and notebooks | Many-to-many relations | Must |
| Pinning, fixed spine order, recent-first desk | Sort fields + indexes | Must |
| Index: search titles + contents; sealed items by title/tags only | Full-text index that **excludes** sealed content | Must |
| Seals with per-item password, no recovery | Password-based encryption of content; password never stored | Must |
| Reseal on leave / screen off / app switch; hide recents preview | App lifecycle hooks; Android secure-window flag | Must |
| Basket with 30-day auto-removal, restore to original place | Soft delete + purge on app start/resume | Must |
| Undo slip (~5 s) | Reversible operations held in memory | Must |
| Daylight / Lamplight, automatic 6 PM–6 AM, temporary manual override | Two themes, clock-based scheduler | Must |
| Launch screen toggle, vibration toggle, Welcome page | Persistent settings; first-run seeding | Must |
| Notebook cloth color (8), ink (5), tag color (6) | Enumerated values, not free colors | Must |

### Non-functional
| Requirement | Technical implication | Priority |
|---|---|---|
| Offline, data only on device, no accounts | No backend, no network code; release build has **no INTERNET permission** | Must |
| Privacy of sealed content | Real encryption at rest (not UI hiding) | Must |
| Smooth, quiet motion (≤600 ms, never blocking) | Heavy work (key derivation) off the UI thread | Must |
| Accessibility (contrast, TalkBack, text scale, reduce motion) | Semantics labels, scalable type, motion flag | Must |
| Portrait only, phone only, Android-tested | Orientation lock; single form factor | Must |
| Reliability: no accidental loss | Transactions, soft delete, pre-migration DB snapshot | Must |
| Maintainability for a solo developer | Few dependencies, layered structure, tests on rules + crypto | High |
| Distribution to friends outside stores | Signed release APK sideloaded; stable signing key | Must |
| Data loss on phone loss accepted | No sync/backup feature (see Unknown U2) | — |

No requirements were added. Items marked UNKNOWN are in section 33.

## 4. System boundaries
**Inside:** one Flutter app containing UI, state, business rules, encryption, and an embedded local database. All on one device.
**External systems:** **none at runtime.** (No payment, email, auth, analytics, cloud, AI.)
**Build-time only:** Flutter SDK, package registry (pub.dev), Android SDK. Fonts are **bundled**, not fetched (the Libre Caslon Text license is OFL, which allows bundling).

## 5. Architecture options
| | A. Single local-first app (recommended) | B. App + cloud backend | C. App storing notes as files |
|---|---|---|---|
| Shape | Flutter app → local SQLite | Flutter app → API → server DB | Flutter app → JSON/Markdown files |
| Fits requirements | Exactly (offline, private, no accounts) | Adds accounts, sync and hosting, none of which were requested | Offline, yes |
| Complexity | Low | High | Low at first, high later (search, relations, atomic moves) |
| Cost | Free | Hosting + maintenance | Free |
| Security | Data never leaves the device | Server attack surface, auth, breach risk | Same as A |
| Weakness | No backup (accepted) | Over-engineering | Hard to do tags, search and transactional grouping correctly |

**Decision: A.** B contradicts "no sync / no accounts". C makes search, tags and multi-item moves error-prone.

## 6. Final architecture
```
User
 │  touch, gestures
 ▼
UI layer (screens, sheets, components, themes)       features/*, widgets/, theme/
 │  reads state, calls actions
 ▼
State layer (Riverpod providers / controllers)       features/*/state
 │
 ▼
Domain services (business rules)                     domain/
 ├── LibraryService   – pages, notebooks, grouping, moving, pinning, folios
 ├── SealService      – seal / unseal / change / remove, sealed-rule checks
 ├── SearchService    – Index queries
 ├── BasketService    – soft delete, restore, purge, empty
 ├── UndoService      – reversible ops for the Undo slip
 └── AppearanceService– light schedule & override, settings
 │
 ▼
Infrastructure                                       data/, platform/
 ├── Database (SQLite via Drift) + FTS5 index
 ├── CryptoEngine (Argon2id + XChaCha20-Poly1305 via libsodium)
 ├── SessionKeyVault (in-memory keys of currently open seals)
 ├── Lifecycle watcher (pause/hidden → reseal)
 ├── SecureWindow (Android FLAG_SECURE via small platform channel)
 └── Haptics (built-in HapticFeedback, gated by setting)
```
| Component | Responsibility | Failure behavior |
|---|---|---|
| UI | Render approved design; no business rules | Shows plain error copy |
| State | Expose reactive data to UI; hold transient UI state | Rebuilds from DB streams |
| LibraryService | All organizing rules, in DB transactions | Transaction rolls back, nothing half-moved |
| SealService | Enforces "anything that changes/moves/reveals needs password"; encrypt/decrypt | Wrong password → `WrongPassword`; corrupted blob → `SealDataCorrupted`, item kept untouched |
| SearchService | Query FTS for unsealed content, LIKE on names/titles/tags | Empty result, never crashes |
| BasketService | Soft delete, restore (to original or Shelf), purge >30 days | Purge retried next start |
| CryptoEngine | KDF + authenticated encryption; runs in a background isolate | Errors bubble as typed failures |
| SessionKeyVault | Holds decrypted keys only while an item is open; wipes on leave/lifecycle | Wipe always runs (fail-closed) |
| SecureWindow | Hides recents preview & blocks screenshots while a sealed item is open | If unavailable, item still reseals on pause |

## 7. Technology stack
| Technology | Purpose | Why needed | Alternatives | Decision |
|---|---|---|---|---|
| Flutter + Dart (stable) | App framework | Chosen by owner; one codebase, custom painting for shelf/ink | Native Kotlin | **Use** |
| SQLite (bundled, with FTS5) | Local DB + full-text search | Relations, transactions, fast search | Isar, Hive, ObjectBox (weaker or no FTS; Isar/Hive maintenance uncertain), files | **Use** |
| Drift | Typed queries, reactive streams, migrations | Shelf updates live; safe schema evolution; migration tests | sqflite (manual SQL, no streams/typing) | **Use** |
| libsodium (via `sodium_libs`) | Argon2id + XChaCha20-Poly1305 | Strong, native-speed password hashing & AEAD | `cryptography` pkg (Argon2 pure-Dart = slow), pointycastle | **Use, pending spike S2** |
| Riverpod | State management / DI | Reactive DB streams, testable services, low boilerplate | Bloc (more boilerplate), Provider, setState | **Use** |
| Rich-text editor: `flutter_quill` | Page editing | B/I/U, colors, checklists out of the box; custom builders for ink strike & lined paper | super_editor (more control, more work), custom TextField spans (high risk) | **Use, pending spike S1** |
| Plain Navigator + custom page routes | Navigation | 3 levels + side screens + sheets; no deep links needed | go_router | **Use** (simplest) |
| Built-in `HapticFeedback` | Vibration | Light/medium/selection cover tokens; double pulse = two calls | `vibration` plugin | **Use** |
| `flutter_test`, `integration_test` | Testing | Unit/widget/device journeys | Patrol, Maestro | **Use** |
| `flutter_lints` (strict) | Static analysis | Maintainability | very_good_analysis | **Use** |
| Bundled font asset | Typography | Offline + privacy | google_fonts runtime fetch | **Use** |
| Backend / hosting / CDN / DNS / SSL / monitoring SaaS | — | No requirement | — | **N/A** |

Exact package versions are pinned at project setup.

## 8. Project structure
```
quire/
├── lib/
│   ├── main.dart              entry: bootstrap DB, settings, run app
│   ├── app/                   App widget, navigator, route transitions, lifecycle wiring
│   ├── theme/                 tokens (Stage 7), Daylight/Lamplight themes, text styles
│   ├── widgets/               shared components (Stage 8): Spine, ShelfBoard, DeskSheet,
│   │                          Ribbon, WaxSeal, TagTab, Paperclip, StitchedDivider, Sheet…
│   ├── features/
│   │   ├── shelf/             screen + state
│   │   ├── notebook/
│   │   ├── page/              editor, margin column, toolbar, document codec glue
│   │   ├── index/             search
│   │   ├── basket/
│   │   ├── settings/
│   │   ├── seal/              seal/unseal sheets & flows
│   │   └── launch/
│   ├── domain/                models (pure Dart), services & rules, failures
│   ├── data/                  Drift database, tables, DAOs, migrations, FTS sync,
│   │                          document codec (editor format ↔ stored JSON ↔ plain text)
│   └── platform/              crypto engine, key vault, secure window, haptics, clock
├── assets/                    fonts, small paper/cloth texture tiles
├── test/                      unit + widget tests (mirrors lib/)
├── integration_test/          on-device journeys
├── android/  ios/             platform shells (iOS untested, out of scope)
└── docs/                      → link to idea-brief, design/, technical/
```
Rules: **UI never talks to the DB directly** (only through services). **domain/** has no Flutter imports. **widgets/** holds only reusable visuals, no data access. **platform/** wraps every plugin so it can be swapped or faked in tests.

## 9. Database design (SQLite via Drift)
```
notebooks 1 ──── * pages            (pages.notebook_id NULL = loose page)
seals     1 ──── 0..1 notebooks     (notebooks.seal_id)
seals     1 ──── 0..1 pages         (pages.seal_id, loose pages only)
tags      * ──── * pages            (page_tags)
tags      * ──── * notebooks        (notebook_tags)
pages_fts (FTS5, unsealed text only)   app_settings (single row)
```
| Table | Fields (null = nullable) | Constraints / notes |
|---|---|---|
| **notebooks** | id INT PK · name TEXT · cloth TEXT (enum key) · pinned BOOL=0 · shelf_position INT · next_folio INT=1 · seal_id INT null FK→seals · created_at · edited_at · deleted_at null | `shelf_position` unique, set at creation (fixed order). Name stays plaintext even if sealed (visible by design). |
| **pages** | id INT PK · notebook_id null FK→notebooks · folio INT null · title TEXT null · title_enc BLOB null · body TEXT null · body_enc BLOB null · pinned BOOL=0 · seal_id null FK→seals · created_at · edited_at · deleted_at null | CHECK: `seal_id` requires `notebook_id IS NULL` (only loose pages sealable). CHECK: exactly one of `body`/`body_enc`. Exactly one of `title`/`title_enc`; `title_enc` used **only** for pages inside a sealed notebook. `folio` set from `notebooks.next_folio` when a page enters a notebook; never reused. |
| **seals** | id INT PK · kdf TEXT · kdf_params TEXT (JSON) · salt BLOB · wrapped_key BLOB · created_at | One row per sealed item. Password never stored. |
| **tags** | id INT PK · name TEXT · color TEXT (enum key) | `name` UNIQUE, case-insensitive. |
| **page_tags** / **notebook_tags** | (page_id, tag_id) / (notebook_id, tag_id) composite PK | FK ON DELETE CASCADE. |
| **pages_fts** | FTS5(title, body_text), rowid = page id | Maintained by app code, **only for unsealed pages not inside sealed notebooks**. |
| **app_settings** | light_mode (auto/day/lamp) · override_mode null · override_until null · launch_screen BOOL=1 · vibration BOOL=1 · welcome_created BOOL=0 | Single row. |

**Indexes:** pages(notebook_id, deleted_at, pinned, edited_at) · pages(deleted_at) · notebooks(deleted_at, shelf_position) · tags(name).
**Deleting a notebook:** "Return pages" → pages get `notebook_id=NULL, folio=NULL`, then notebook `deleted_at=now`. "Delete pages too" → only the notebook gets `deleted_at` (its pages are hidden with it, restore brings them back, purge cascades).
**Restore of a page** whose notebook is gone/deleted → becomes loose.
**Body format:** the editor's JSON, **sanitized** to allowed attributes only (bold, italic, underline, ink ∈ 5 names, checklist checked/unchecked). Wrapped by a *document codec* so the editor library can be swapped later.
**Migrations:** Drift schema versions + generated migration tests. **Copy the DB file before any migration** (local snapshot for rollback).

## 10. Key data flows
**Create / edit page:** typing → editor (local state) → debounced autosave (~500 ms + on leave) → LibraryService (validate, sanitize, set edited_at) → transaction: write page + update FTS → DB stream → Shelf/Notebook refresh.
**Drag page onto page:** gesture → LibraryService.makeNotebook(a, b) → *if either is sealed: require its password, decrypt, drop seal* → transaction: create notebook (next shelf_position) → assign both pages + folios → Undo record → UI animates thread → stream refresh.
**Seal a loose page:** Seal sheet (password + confirm, validate) → SealService → background isolate: random content key K, Argon2id(password, salt) → KEK, wrap K → encrypt body with K → transaction: insert seal, set body_enc, clear body, remove from FTS → press animation (KDF time hides under the 600 ms ritual).
**Seal a notebook:** same, plus every page's title & body encrypted with the notebook's K, and removed from FTS, in one transaction.
**Open sealed item:** Unseal sheet → derive KEK (isolate) → unwrap K (auth fails = wrong password → "That isn't it.") → K into SessionKeyVault → decrypt for display → edits re-encrypt with K on autosave → on leave / app `paused`/`hidden` → vault wiped, UI returns to sealed state.
**Change password:** item open → new password → re-wrap the same K (content not re-encrypted).
**Remove seal:** item open → decrypt to plaintext → delete seal row → re-add to FTS.
**Search:** query → SearchService → FTS5 match (unsealed) ∪ title/tag match on sealed loose pages & sealed notebooks (names/titles/tags only) → grouped results with highlights.
**Delete → Basket → purge:** delete sets deleted_at + Undo record; on app start/resume purge rows with deleted_at < now − 30 days (cascade).
**Light:** on start/resume and at the next 6:00/18:00 boundary → AppearanceService computes theme (setting, then override if before `override_until`) → theme animates (400 ms).

## 11. API design
**N/A: no network API.** Components communicate through in-app service methods. Contract summary (all return typed results; failures listed in §13):

| Service | Operations |
|---|---|
| LibraryService | createPage(notebook?) · updatePage · createNotebook(name, cloth) · editNotebook · makeNotebook(pageIds) · movePage(to notebook/Shelf) · pin/unpin · setTags · watchShelf · watchNotebook · watchPage |
| SealService | seal(item, pw) · open(item, pw) · close(item) · changePassword(item, new) · removeSeal(item) · requireAccess(item, action) |
| SearchService | search(query) · byTag(tag) · listTags |
| BasketService | delete(item, notebookOption?) · restore(item, pw?) · deleteForever(item) · empty() · purgeExpired() |
| UndoService | record(op) · undo(lastOp) |
| AppearanceService | currentLight · toggleLampTemporarily · setLightMode · setLaunchScreen · setVibration |

## 12. Authentication & authorization
**No accounts or login (N/A).** Access control = **seals**. Device-level protection is the phone's own lock screen.

**Password handling (seals):** Argon2id (libsodium "moderate"-class parameters, tuned in spike S2 to roughly 0.5–1 s on a mid-range phone), 16-byte random salt → 256-bit KEK → wraps a random 256-bit content key (XChaCha20-Poly1305). No password hash is stored; a failed unwrap proves a wrong password. No recovery, by design. No attempt limit (by decision); the cost of the key derivation itself slows guessing.

**Access matrix:**
| Action | Unsealed item | Sealed, closed | Sealed, open (password given) |
|---|---|---|---|
| See title, tags, seal mark | ✓ | ✓ | ✓ |
| Read / edit contents | ✓ | ✗ | ✓ |
| Rename, tag, pin, move, delete | ✓ | ✗ (asks password) | ✓ |
| Restore from Basket | ✓ | ✗ (asks password) | — |
| Delete forever / Empty basket | ✓ | ✓ (no password; resolved C1) | — |
| Change password / Remove seal | — | ✗ | ✓ |

## 13. Error handling
No HTTP codes; typed app failures with plain user copy. Never show stack traces or internal details.
| Failure | Cause | User sees |
|---|---|---|
| `ValidationFailure` | Mismatched / empty password, empty notebook name | "Passwords don't match." / field hint |
| `WrongPassword` | AEAD unwrap failed | "That isn't it." + shake |
| `SealDataCorrupted` | Ciphertext damaged | "This sealed item can't be opened." Item is never deleted automatically |
| `NotFound` | Item purged or removed during an action | Return to previous screen quietly |
| `StorageFailure` | Disk full, DB error | "Couldn't save. Your last changes are kept on screen." Retry on next autosave |
| `MigrationFailure` | Schema upgrade failed | Restore pre-migration snapshot; show a recovery message |

## 14. State management
| State | Where | Owner | Notes |
|---|---|---|---|
| Library data (shelf, notebook, page lists, tags) | SQLite → Drift streams → Riverpod | Services | Single source of truth; no caching layer, streams keep UI fresh |
| Editor document while typing | Editor controller (local) | Page screen | Autosaved; DB is truth after save |
| Open-seal keys | SessionKeyVault (memory only) | SealService | Wiped on leave/lifecycle |
| Light/theme | AppearanceService provider | Global | Derived from settings + clock |
| Settings | app_settings row → provider | Global | — |
| Drag/selection mode, sheet open, form inputs | Widget-local | Screen | Never global |
| Undo stack (last op, ~5 s) | UndoService (memory) | Global | Lost on app close (fine) |

## 15. Security architecture
**Threat model:** someone holding your **unlocked phone**, or the device's app data (backup, root, ADB). Not in scope: a compromised OS or malware with root access while the item is open.
| Threat | Risk | Prevention | Mitigation |
|---|---|---|---|
| Snooping sealed content in the app | High | Encryption + password gate + reseal on leave/pause | Rituals never show content before unwrap |
| Reading the DB file directly (root/backup) | Medium | Sealed text only stored as ciphertext; FTS never contains it | Non-sealed notes are plaintext (see U3) |
| Offline password guessing on stolen DB or backup | Medium | Argon2id cost + random salt | No minimum length (U1, accepted); password must be non-empty. Short passwords are the user's choice |
| Recents screenshot / screenshots while open | Medium | FLAG_SECURE while a sealed item is open | — |
| Content leaking via logs / crash output | Medium | No content or passwords in logs; release logging off | Lint rule / review |
| Keys lingering in memory | Low | Vault wipes references on leave; keys never persisted | Dart can't guarantee memory zeroing: **documented limit** |
| Metadata leakage (titles, tags, dates, page count rows) | Low | Accepted by design (titles visible); sealed notebook page titles encrypted | Shown in seal sheet copy |
| Malicious input (XSS/SQLi-like) | Low | Parameterized queries only (Drift); editor JSON sanitized on load & save | — |
| Dependency vulnerabilities | Low | Few deps, pinned versions, review on upgrade | — |
| Tampered APK sent to friends | Low | Signed with a private release key | Friends install only from you |
| Network exfiltration | — | **No INTERNET permission** in release | — |
N/A: CSRF, CORS, sessions/tokens, rate limiting, account enumeration, file uploads.

## 16. Performance plan
| Problem | Optimization | Benefit |
|---|---|---|
| Argon2id takes ~0.5–1 s | Run in a background isolate; overlap with the 600 ms seal ritual | No UI freeze |
| Sealing a big notebook | Encrypt pages in one background batch, single transaction | Smooth, atomic |
| Search over many pages | FTS5 index | Instant results at thousands of pages |
| Long lists | Desk capped at 8; "All loose pages" & notebook rows lazily built | Constant memory |
| Paper/cloth textures | Small tiled assets, cached; no full-screen images | Low memory, smooth scroll |
| Autosave on every keystroke | Debounce ~500 ms + save on leave | Fewer writes, battery |
Not needed: caching layers, pagination APIs, code splitting.

## 17. Scalability
"Users" don't scale anything (each phone is independent). Data scale: comfortable to tens of thousands of pages with SQLite + FTS5. Later bottlenecks (unlikely): very large sealed notebooks (re-encryption time), so encrypt per page, as planned. Nothing to change for 10 or 10,000 friends.

## 18. Files & media
**N/A.** No images or attachments (out of scope). Only bundled assets.

## 19. Third-party integrations
**N/A at runtime.** Build-time packages only (§7).

## 20. Environments & configuration
| Env | Use | Config |
|---|---|---|
| Debug | Development on emulator/phone | Debug logging, debug banner off for screenshots |
| Release | APK for you & friends | No logging, no INTERNET permission, obfuscation + split debug info |
**Public config:** app id, version, theme tokens. **Secret config:** only the **release signing keystore + its passwords** (kept out of the repo, backed up in two safe places). No API keys exist.

## 21. Testing strategy
| Priority | Tests |
|---|---|
| **Critical** | Crypto round-trip; wrong password fails; change password keeps content; sealed text never in DB plaintext or FTS (unit + DB inspection) · Seal access rules matrix · Reseal on lifecycle pause · Migration tests with snapshot restore |
| **High** | Grouping/moving/folio rules · notebook delete (both options) + restore + purge at 30 days · search exclusions · undo of each reversible op · light schedule & override boundary times (fake clock) |
| **Medium** | Widget tests: Spine (width by count, sealed state, Roman numerals), DeskSheet, TagTab, sheets; text scale 130%+; reduce motion |
| **Low** | Golden screenshots of key screens in both lights |
| **E2E (on device)** | First launch → write page → make notebook by drag → seal → leave → reopen with wrong/right password → delete → restore |

## 22–23. Deployment & CI/CD
```
Developer → Git repo → (optional CI: analyze + tests) → flutter build apk --release (signed)
          → share APK file with friends → they install (allow "unknown apps")
          → updates: same signing key, install over old version (data kept)
```
- **Mandatory before each release:** `flutter analyze`, all tests, manual E2E on your phone, bump version.
- **Optional CI:** GitHub Actions (analyze + test on push), only if the repo is on GitHub (U5).
- **Rollback:** keep previous APKs. Downgrade isn't supported over a newer DB schema, so migrations are tested and snapshotted.
- **Critical:** losing the signing key means friends must uninstall to update, **which deletes their notes**. Back up the key.

## 24. Backup & recovery
No user backup (accepted). Technical safeguards only:
- **SQLite WAL + transactions** for every multi-row operation.
- **Pre-migration DB copy**, kept until the next successful start.
- **Corrupted DB on open:** try the snapshot, else show a recovery screen. Never auto-wipe.
- **Android Auto Backup: ON** (decision U2). Android backs up the app's data to the user's Google account when idle and restores it when the app is reinstalled or moved to a new phone with the same account. Sealed parts stay encrypted inside the backup. Limits: about 25 MB per app, and it only works if the user has Google backup enabled. **Restore of a sideloaded app must be verified on a real device in Phase 12.**

## 25. Observability
No telemetry (offline, private). Debug-only local logs of **events** (e.g., "seal created", "purge removed 3"), never content, titles or passwords. Errors surface through the plain error copy. Bugs are reported by friends manually.

## 26. Risk register
| Risk | Prob. | Impact | Mitigation |
|---|---|---|---|
| Rich-text editor can't do lined paper / ink strike / checklist style cleanly | Medium | High | **Spike S1** first; fallback super_editor |
| Argon2id too slow/fast on friends' phones | Medium | Medium | **Spike S2** benchmark; params stored per seal so they can change later |
| Hold-then-move vs. hold-then-release gesture feels fiddly | Medium | Medium | Custom gesture recognizer, tuned on device |
| Losing the signing key | Low | High | Two backups |
| Schema migration bug wipes data | Low | High | Migration tests + snapshot |
| Users forget seal passwords | Medium | High (by design) | Clear warning + confirm field |
| Solo-developer scope creep | Medium | Medium | Phases below; out-of-scope list |

## 27. Technical debt strategy
- **Build correctly now:** encryption design, DB schema + migrations, seal access rules, transactions, document codec boundary.
- **Can improve later:** texture fidelity, animation polish, golden tests, CI.
- **Do NOT build:** sync, backup/export, images, iOS distribution, analytics, accounts, notifications, landscape.

## 28–29. Dependencies & phases
Order: **Setup → Spikes → Theme → Data → Editor → Shelf → Organizing → Index → Basket → Seals → Light/Settings → Polish → Release.**

| # | Phase | Key tasks | Done when |
|---|---|---|---|
| 0 | Setup | Flutter project, lints, portrait lock, bundled font, folder structure, git | App launches to an empty themed screen; analyze clean |
| 1 | Spikes | **S1** editor prototype: lined paper 30 px, B/I/U, 5 inks, checklist + ink strike, sanitized JSON save/load · **S2** libsodium Argon2id benchmark on your phone + encrypt/decrypt round-trip | Written result + chosen params; go/no-go on editor |
| 2 | Theme | Stage 7 tokens for both lights, text styles, theme switching | Token test screen in Daylight/Lamplight passes contrast checks |
| 3 | Data | Drift schema (§9), DAOs, FTS sync, settings row, migration test harness, welcome page seeding | Unit tests for CRUD, constraints, FTS exclusion pass |
| 4 | Page editor | Page screen, margin column, title fallback (date+time), autosave, toolbar, end mark | Write → leave → reopen keeps formatting; tests pass |
| 5 | Shelf & Notebook | Spine (width by count, Roman numeral down spine), boards, desk (cap 8 + "All loose pages"), ribbon + New sheet, Notebook TOC rows | Matches wireframes W1, W2, W5, W6 |
| 6 | Organizing | Hold gesture (menu vs drag), drag-to-group, drop on spine, Select mode, Move to…, pin, tags sheet, Undo slip | Rule tests + manual gesture check pass |
| 7 | Index | Search screen, tag list, grouped results, highlights | Search tests incl. sealed exclusions pass |
| 8 | Basket | Delete (+ notebook choice), restore, delete forever, empty, purge on start/resume | Basket rule tests pass |
| 9 | Seals | Crypto engine, vault, seal/unseal/change/remove sheets, sealed-notebook encryption, access checks, lifecycle reseal, FLAG_SECURE | All Critical tests pass; DB inspection shows no plaintext |
| 10 | Light & Settings | Schedule + temporary override, Settings screen, launch screen, vibration toggle | Fake-clock tests pass |
| 11 | Polish & a11y | Signature animations, haptics, reduce motion, TalkBack labels, text scaling, narrow screens | Accessibility checklist (Stage 13) passes |
| 12 | Release | Signing key, release build, E2E on device, share with one friend first | Friend installs, uses, updates over it without data loss |

## 30. Checklist (status)
Architecture ✓ · Components ✓ · External systems (none) ✓ · Stack ✓ (2 spikes pending) · Entities/relations/constraints/indexes ✓ · Migrations ✓ · Service contracts ✓ · Errors ✓ · Access control (seals) ✓ · Secrets (signing key) ✓ · Threats ✓ · Environments ✓ · Deployment ✓ · Recovery ✓ · Observability ✓ · Tests ✓ · Structure ✓ · Phases + DoD ✓ · Contradictions and unknowns resolved ✓

## 31. Final blueprint (summary)
- **Product:** private, offline, diary-styled notes app (Quire).
- **Architecture:** a single Flutter app in layers (UI → state → domain services → SQLite + crypto). No server.
- **Stack:** Flutter/Dart, Drift + SQLite/FTS5, Riverpod, flutter_quill (pending S1), libsodium (pending S2).
- **Data:** on-device SQLite. Sealed content is encrypted with per-item keys.
- **Communication:** in-app service calls.
- **Auth:** none. Seals are the only access control.
- **Security:** real encryption, reseal on lifecycle, FLAG_SECURE, no INTERNET permission, no sensitive logs.
- **Deployment:** a signed APK sideloaded to friends.
- **Testing:** critical crypto/seal/migration tests, rule tests, one on-device journey.
- **Monitoring:** none remote; manual reports.
- **Order:** see §28–29.

## 32. Decision log
| Decision | Reason | Alternatives | Consequence |
|---|---|---|---|
| Local-only single app | Offline, private, no accounts | Cloud backend | No backup/sync (accepted) |
| SQLite + Drift + FTS5 | Relations, transactions, search, migrations | Isar/Hive/files | Codegen step in build |
| Encrypt sealed content (Argon2id + XChaCha20-Poly1305, wrapped content key) | Seals must be real | UI-only hiding; PBKDF2 | Forgotten password = permanent loss (intended) |
| Exclude sealed content from FTS | "Sealed items searchable by title/tags only" | Encrypted search | Simple, leak-free |
| Riverpod | Reactive DB streams, testable | Bloc/Provider | One state pattern app-wide |
| flutter_quill behind a codec | Fastest path to required formatting | super_editor/custom | Spike S1 decides |
| Plain Navigator | Shallow navigation | go_router | Fewer deps |
| No INTERNET permission | Privacy guarantee | — | Any future online feature needs a deliberate change |
| Sideloaded signed APK | Friends, no stores | Play internal testing ($25 account) | Manual updates; key must be safeguarded |

## 33. Former unknowns (all resolved)
| # | Question | Decision |
|---|---|---|
| U1 | Minimum seal password length | **No minimum.** Must be non-empty. |
| U2 | Android Auto Backup | **On** (see §24). Unsealed notes are included in the Google backup; sealed content stays encrypted. |
| U3 | Encrypt the whole database | **No.** Only sealed content is encrypted. |
| U4 | Minimum Android version | **Android 7.0 (API 24)**, the oldest version that supports everything planned without design or feature compromises. It covers nearly all phones in use. Confirm against package requirements at Phase 0. |
| U5 | Where the code lives | **Both:** local and a **private GitHub repo**. This enables optional CI (analyze + tests on push). The signing key and its passwords are **never** committed. |
| U6 | Max lengths | **Titles 120** characters, **notebook names 40**, **tag names 24** (tag limit proposed to fit the tabs; change if needed). |

## 34. Final review: contradictions found
- **C1. Basket vs. seal rule. RESOLVED:** restoring a sealed item needs its password; **Delete forever, Empty basket and the 30-day auto-removal do not**, because an item can only reach the Basket after its password was entered to delete it.
- **C2. "Change sealed item" includes tags/pin of pages inside a sealed notebook**: covered, since the notebook must be open (password given) to see its pages at all. No change needed.
- **C3. Tag list in Index** may show a tag that's only used inside sealed notebooks; its results exclude those pages. *Resolution:* acceptable (tag names are labels, not contents). No change unless you object.
- Requirements check: every Stage 15 rule maps to a component above. Nothing extra was added. Architecture is the simplest option that meets the rules.
