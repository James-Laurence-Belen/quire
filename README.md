# Quire

A quiet, private notebook for your phone. Notes look and feel like a well-loved paper notebook: a real bookcase of cloth-bound notebooks, loose pages on a desk, wax seals for private things, and lamplight in the evening.

## What it does
- **Pages:** a title and rich text (bold, italic, underline, five inks) with checklists, written on ruled paper. Autosaves as you type.
- **Notebooks:** drag one loose page onto another (or onto a spine) to bind them. Pages keep their folio number for life.
- **Organizing:** pin, tag, move, select several; hold anything for its menu.
- **Index:** search titles, words and tags.
- **Seals:** a password on a loose page or a whole notebook. Opening, changing or moving a sealed item asks for it; deleting doesn't. Items reseal when you leave them, turn the screen off or switch apps. There is no recovery.
- **Basket:** deleted things stay 30 days, with Undo, Restore and Delete forever.
- **Light:** Daylight and Lamplight, automatic (6 PM to 6 AM) or fixed in Settings, with a lamp on the Shelf to switch until the next change.

## Your notes, online and private
- Sign in with Google; your notes sync to Firebase (Cloud Firestore) and work offline, syncing when you're back online.
- **Everything is end-to-end encrypted** on the phone before it leaves (AES-256-GCM), sealed or not. Each stored item is only a version number and one sealed blob: titles, words, tags, notebooks, even whether an item is a page or a notebook and when it changed are inside it. Neither Google nor the project owner can read them.
- The encryption key is protected by your **Quire passphrase** (chosen on first use, at least 8 characters). A new phone asks for it once. **If you forget it, no one can open your notes, not even you.**
- Seals add a second, per-item password on top.

## Documentation
- [Product](PRODUCT.md) and [design system](DESIGN.md)
- [Idea brief](docs/idea-brief.md)
- [Design stages 01–15](docs/design/) ([developer handoff](docs/design/15-developer-handoff.md) is the summary)
- [Technical blueprint](docs/technical/01-technical-blueprint.md) (the revision note at the top describes sync, encryption, seals and signing as built)
- [Code guide](docs/technical/02-code-guide.md): how the code fits together, and what every class and function in `lib/` does

## Development
- Flutter (stable), Android 7.0+ (tested on Android), portrait only. Firebase project `quire-6e7eb`; rules in `firestore.rules`.
- Before every commit: `flutter analyze` and `flutter test`.
- Release build: `flutter build apk --release --obfuscate --split-debug-info=build/symbols`. A friend's phone can only sign in with a build signed by the release key, whose SHA-1 is registered in Firebase.
- The release signing key and `android/key.properties` must **never** be committed. Keep two backups of the key folder: if it is lost, friends cannot update without uninstalling.
- `flutter clean` frees the ~3 GB `build/` folder; the next build recreates it.
